# bindgen

Godot 4.7.2 の GDExtension API 定義から MoonBit バインディングを生成する
コード生成器です。生成器本体は `bindgen.py`（Python 3 標準ライブラリのみ、
決定的：同じ入力からは同じ出力）です。

## 使い方

```sh
python3 bindgen/bindgen.py
```

入力（いずれもリポジトリ内の固定データ）:

- `bindgen/data/extension_api.json`（クラス・builtin・utility・enum 等）
- `bindgen/data/gdextension_interface.json`（C インターフェース関数と型）

出力:

| ファイル | 内容 |
| --- | --- |
| `raw/gen_interface.mbt` | interface 関数全件の `extern "C"` 宣言 |
| `raw/gen_interface_stub.c` | interface 関数フォワーダと一括ロード `gmb_gen_load` |
| `api/gen_classes_*.mbt` | クラスラッパー（先頭文字で分割、大きい文字は2文字目でも分割） |
| `api/gen_utility.mbt` | utility 関数 114 件のラッパー |
| `api/gen_enums.mbt` | global / class enum（bitfield でないもの） |
| `api/gen_constants.mbt` | クラス定数・global 定数・bitfield 値・enum 化できなかった値 |
| `core/gen_builtins.mbt` | core 手書き対象外の builtin ラッパー（下記参照） |
| `bindgen/report.json` | カバレッジ集計と未対応（skipped）一覧 |

生成ファイルは手で編集しないでください。再生成で上書きされます。
生成を2回続けて実行しても差分は増えません（冪等）。

## raw インターフェースフォワーダ

`gdextension_interface.json` の全 interface 関数について、C 側に
`gmb_<name>` フォワーダを、MoonBit 側に
`pub fn gen_<name>(...) -> ... = "gmb_<name>"` の宣言を生成します。

- 関数ポインタは `void gmb_gen_load(void *get_proc_address)` が
  名前文字列で一括ロードします（MoonBit 側は `gen_load`）。
  未ロード時は安全なデフォルト値（0 / 0.0 / NULL）を返します。
- C フォワーダの引数・戻り値は MoonBit FFI の ABI に合わせた型で受け、
  本来の C 型へキャストしてから実関数を呼びます。
- `gen_interface_stub.c` は `gdextension_interface.h` を
  `#include "gdextension_interface.h"` で参照します。ビルド時は
  `host/` をインクルードパスに含めてください（`Taskfile.pkl` の
  ホストビルドと同じ規約）。

### 型マッピング（C → MoonBit）

| C | MoonBit | 備考 |
| --- | --- | --- |
| `void` | `Unit` | |
| `GDExtensionBool` | `Bool` | C 側 ABI は `int32_t` で受けて変換 |
| `int64_t` / `GDExtensionInt` | `Int64` | |
| `uint64_t` / `size_t` / `GDObjectInstanceID` | `UInt64` | |
| `int32_t` / `int` | `Int32` | |
| `uint32_t` / `char32_t` | `UInt32` | |
| `double` | `Double` | |
| `float` | `Float` | |
| `const char*` / `char*` | `Bytes` | `#borrow` 必須 |
| enum 型 | `Int32` | |
| 上記以外のポインタ・ハンドル・関数ポインタ | `RawPtr` | `#borrow` を付ける |

値渡しの構造体引数など MoonBit FFI で表現できない関数は生成せず、
`report.json` の `interface.skipped` に理由付きで記録します
（今回の入力では該当なし）。

注意: `Bytes` は MoonBit 側のバイト列をそのまま C の文字列ポインタとして
渡す前提です。NUL 終端が必要な API では呼び出し側（raw 層）の
責任で終端を保証してください。

## api クラスラッパー

各クラスについて次を生成します。

- `pub struct <ClassName> { obj : @core.Gd }`
- `<ClassName>::from_gd(gd)` / `<ClassName>::gd()`
- 継承元への変換 `as_<parent_snake>()`（`inherits` がある場合）
- singleton クラスには `<ClassName>::singleton()`
  （`@raw.global_get_singleton` 使用）
- メソッド（下記の経路選択に従う）
- シグナル: `<ClassName>::signal_<name>() -> @core.Signal`。
  Signal の `(Object, StringName)` コンストラクタを
  `@raw.builtin_construct` で呼んで構築します。コンストラクタの
  index は `extension_api.json` の Signal コンストラクタ定義から
  引いています。
- クラス定数は `api/gen_constants.mbt` に
  `pub const <CLASS>_<NAME> : Int64` として生成します
  （MoonBit の `let` は大文字名を使えないため `const` で生成）。

プロパティは getter/setter が `methods` に含まれるため、
個別には生成しません。

### メソッドの経路選択

- 既定は **ptrcall 経路**（`@raw.get_method_bind` +
  `@raw.method_bind_ptrcall`）。引数は各型の storage
  （プリミティブは `@core.encode_*_storage`、値型は `.storage()`、
  オブジェクトは `@core.encode_object_storage`）を渡し、戻り値は
  storage から decode します。Godot `String` は Variant 経由で
  storage 化します（`@raw.variant_to_storage` /
  `@raw.variant_from_storage`）。
- 引数・戻り値に Variant、enum、型付き配列が含まれる場合と、
  vararg メソッドは **Variant 経路**（`@raw.method_bind_call`）に
  フォールバックします。vararg は追加引数
  `rest : Array[@core.Variant]` を取ります。
- 静的メソッドは `self` を取らず、オブジェクトポインタに
  `RawPtr::null()` を渡します。
- ポインタ型（末尾 `*`）を含むメソッドは、core/raw の契約に
  storage 化・Variant 化の手段がないため生成しません。
  `report.json` の `class_methods.skipped` に理由付きで記録します。
- デフォルト引数は MoonBit にないため、全引数を必須として生成します。

### 型マッピング（Godot → MoonBit）

| Godot | MoonBit |
| --- | --- |
| `bool` | `Bool` |
| `int` | `Int64` |
| `float` | `Double` |
| `String` | `String`（Variant / storage 経由で変換） |
| `StringName` | `@core.StringName` |
| `NodePath` | `@core.NodePath` |
| `Variant` | `@core.Variant` |
| `Array` / 型付き配列 `Array[...]` | `@core.GArray`（要素型は落とす） |
| `Dictionary` | `@core.Dictionary` |
| `Callable` | `@core.Callable` |
| `Signal` | `@core.Signal` |
| `RID` | `@core.RID` |
| builtin 値型（`Vector2` 等）・`Packed*` | `@core` の同名型 |
| `enum::...` / `bitfield::...` | `Int64`（専用 enum 型は `gen_enums` に別途生成） |
| クラス型 | api の同名ラッパー |
| ポインタ型（末尾 `*`） | 生成対象外（上記参照） |

引数名が MoonBit のキーワード（`type`、`loop` 等）と衝突する場合は
末尾に `_` を付けます（例: `type_`）。

## enums

- bitfield でない global enum / class enum は MoonBit の constant enum
  として生成します。型名は global はそのまま、class enum は
  `<ClassName><EnumName>` です。各値に明示値を付けます。
  生成コード側のメソッド引数・戻り値では enum は `Int64` として
  扱い、enum 型は利用者が読やすさのために使う想定です。
- bitfield enum は `Int64` 定数として `gen_constants.mbt` に生成します。
- 負値・Int32 範囲超過・重複値（alias）を含む enum は MoonBit の
  constant enum で表現できないため定数側に回し、
  `report.json` の `enums.fallback` に理由付きで記録します。
  MoonBit で予約されている型名（`Error`）も同様に定数側に回します。
- 名前にドットを含む global enum（`Variant.Type` 等）は、
  型名ではドットを落として `VariantType` のように生成します。
- 定数名が衝突した場合は `_2`、`_3`… を付けて一意化し、
  `report.json` の `constants.renamed_collisions` に記録します。

## utility

utility 関数 114 件を `pub fn utility_<snake_name>(...)` として
生成します（`@raw.call_utility` 使用）。クラスメソッドと同じ
型マッピングを使い、基本は ptrcall 形式（storage 受け渡し）です。

- Variant を含む関数は、Variant 引数を `raw_ptr()` のまま渡し、
  Variant 戻り値は 24 バイト（Godot の Variant のサイズ）の
  バッファで受けて `@raw.variant_new_copy` で取り出します。
  utility には method_bind に相当する Variant 呼び出し口が
  契約にないため、この形が Variant フォールバックになります。
- vararg utility は `rest : Array[@core.Variant]` を取り、
  全引数を Variant として渡します。

## builtin（core/gen_builtins）

builtin クラスのうち core に手書きされる型（String, StringName,
NodePath, Vector2/2i/3/3i/4/4i, Rect2/2i, Transform2D, Color, Plane,
Quaternion, AABB, Basis, Transform3D, Projection, Array, Dictionary,
Callable, Signal, RID, Packed* 全種）は生成対象外です。
残りは Nil / bool / int / float の原始型のみで、これらは MoonBit の
原始型に対応するため StorageValue ラッパーは生成しません。
したがって `core/gen_builtins.mbt` は説明コメントのみのファイルに
なります。この内訳は `report.json` の `builtins` に記録します。

## Variant.Type 番号

生成コードは型番号を直接埋め込まず、必ず
`@core.VARIANT_TYPE_<NAME>` 定数を参照します。その定数値は
`host/gdextension_interface.h` の `GDExtensionVariantType` が正本で、
次の表と一致させます（生成器内の表もこれと同一で、
`report.json` の `variant_type_ids` に出力します）。

Nil=0, Bool=1, Int=2, Float=3, String=4, Vector2=5, Vector2i=6,
Rect2=7, Rect2i=8, Vector3=9, Vector3i=10, Transform2D=11, Vector4=12,
Vector4i=13, Plane=14, Quaternion=15, AABB=16, Basis=17,
Transform3D=18, Projection=19, Color=20, StringName=21, NodePath=22,
RID=23, Object=24, Callable=25, Signal=26, Dictionary=27, Array=28,
PackedByteArray=29, PackedInt32Array=30, PackedInt64Array=31,
PackedFloat32Array=32, PackedFloat64Array=33, PackedStringArray=34,
PackedVector2Array=35, PackedVector3Array=36, PackedColorArray=37,
PackedVector4Array=38

## 前提・既知の制限

- 生成コードは `@raw` / `@core` の契約 API のみを使います。
  各パッケージの `moon.pkg` に `maya0513/godot-mbt/raw` を `@raw`、
  `maya0513/godot-mbt/core` を `@core` として import する宣言が
  必要です（`moon.pkg` は生成器の担当範囲外）。
- core/raw の手書き実装が未着地の間は `moon check` が
  「未実装の関数・型がない」という理由で失敗します。生成コード
  自体の構文は `moon fmt` で検証できます。
- Variant 経路で作った一時 Variant は、変換後に `dispose()` します。
  戻り値の Variant 自体を返す場合は所有権を呼び出し側へ移します。
