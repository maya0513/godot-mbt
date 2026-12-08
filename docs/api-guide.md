# API ガイド

godot-mbt の利用者向け API の使い方。対象は Godot 4.7.2、
プラットフォームは Linux x86_64 / Windows x86_64 / macOS arm64。

## 1. 生成クラスを使う

`api` パッケージには Godot の全クラスのラッパーが生成されている。
ラッパーは `@core.Gd` ハンドルを包む構造体で、`from_gd` で包み、
`gd()` で取り出す。メソッドは既定で ptrcall、Variant や enum が
絡むものは Variant 経由で呼ぶ。

```moonbit
let node2d = @api.Node2D::from_gd(obj)
node2d.set_position(@core.Vector2::new(120.0, 40.0))
let pos = node2d.get_position()
```

- singleton は各クラスの `singleton()` から得る
- enum は `@api` の enum 型、または Int64 定数として生成される。
  生成 enum 型がある引数・戻り値はその enum 型で受け渡し、境界で
  Int64 へ変換する (`<Enum>::to_int64` / `from_int64`)。型として
  表現できない enum (負値・別名など) と bitfield は Int64 + 定数
- クラス定数は `@api` の `pub const` (例: `<クラス名>_<定数名>`)
- utility 関数は `@api.utility_<名前>` (例: `utility_print`)
- プロパティには getter を呼ぶフィールド風アクセサも生成される
  (例: `node2d.position()`)。使えない場合は getter/setter メソッド
  (例: `get_position` / `set_position`) を使う。生成規則と対象外は
  `bindgen/report.json` の `property_accessors` に記録されている

## 2. 値型 (core)

`core` パッケージは Godot の値型を安全に扱う土台。

- `Variant`: 生成・変換・破棄 (`from_int`, `to_string` など)。
  所有する Variant は `dispose()` で破棄する
- 文字列系: `GString`, `StringName`, `NodePath`。いずれも
  Godot 側ストレージを所有し、`to_moonbit()` で MoonBit の
  `String` へ変換する
- 数学型: `Vector2/2i/3/3i/4/4i`, `Rect2/2i`, `Transform2D`,
  `Transform3D`, `Plane`, `Quaternion`, `AABB`, `Basis`,
  `Projection`, `Color`。フィールドは Double (実数系) で保持し、
  `storage()` / `from_storage()` で Godot のストレージ形式と
  相互変換する
- コレクション: `GArray`, `Dictionary` (要素アクセスは Variant 経由)
- Packed 系: `PackedByteArray` など 10 種。要素アクセスは
  GDExtension の operator_index 経由で直接読み書きする
- `Callable` / `Signal`: オブジェクトのメソッドから作るほか、
  `Callable::from_function` で MoonBit の関数を Callable 化できる
- `Gd`: オブジェクトへのハンドル。`call` (Variant 経由の汎用
  呼び出し)、`get_property` / `set_property`、`connect_signal`、
  `emit_signal`、RefCounted 用の `ref_inc` / `ref_dec` など

## 3. 自分のクラスを定義する

契約 (トレイト) を先に置き、登録は宣言データで行う。

### 3.1 契約トレイト

基底クラスごとに仮想メソッドの契約がトレイトで定義されている。

| トレイト | 契約メソッド |
|---|---|
| `NodeBehaviour` | `ready`, `process`, `physics_process`, `input`, `notification`, `to_string` |
| `ControlBehaviour` | `NodeBehaviour` + `draw`, `gui_input` |
| `RefCountedBehaviour` | `notification`, `to_string` |

### 3.2 実装と登録

状態を表す構造体にトレイトを実装し、`register_node_behaviour`
(または `register_ref_counted`) で登録する。メソッド・プロパティ・
シグナルは `ClassBuilder` への宣言で追加する。

```moonbit
pub struct Spinner {
  mut angle : Double
  mut obj : @core.Gd
}

pub impl @api.NodeBehaviour for Spinner with ready(self, _obj) {
  @core.godot_print("ready")
}

pub impl @api.NodeBehaviour for Spinner with process(self, obj, delta) {
  self.angle = self.angle + delta
  // ...
}
// 他の契約メソッドも同様に実装する (physics_process, input,
// notification, to_string)

pub fn register_spinner() -> Unit {
  let _b = @api.register_node_behaviour(
    "Spinner",
    parent="Node2D",
    create=fn() { Spinner::{ angle: 0.0, obj: @core.Gd::null() } },
    build=fn(b) {
      // 生成直後にオブジェクトハンドルを受け取る
      b.on_bind(fn(inst, obj) { inst.obj = obj })
      // GDScript から呼べるメソッド
      b.method_on(
        "get_angle",
        return_type=@core.VARIANT_TYPE_FLOAT,
        arg_types=[],
        arg_names=[],
        f=fn(inst, _obj, _args) {
          @core.Variant::from_double(inst.angle)
        },
      )
      // プロパティ (getter/setter はメソッドとして登録する)
      b.property(
        "angle",
        @core.VARIANT_TYPE_FLOAT,
        getter="get_angle",
        setter="set_angle",
      )
      // シグナル
      b.signal(
        "rotated",
        arg_types=[@core.VARIANT_TYPE_FLOAT],
        arg_names=["angle"],
      )
      b
    },
  )
  ()
}
```

登録したクラスは、拡張の初期化 (SCENE レベル) で `register_all`
のような関数からまとめて登録する。`bridge` パッケージの
`on_initialize` がその入口になっているので、自作クラスを
使う場合は bridge の登録関数へ自分の登録関数を加える。

### 3.3 仕組み

- バインディング側は汎用トランポリンを 1 組だけ持つ。Godot が
  インスタンスを生成すると MoonBit 側の生成関数がトークンを返し、
  以後の仮想呼び出し・メソッド呼び出し・破棄はトークンで
  レジストリを引いて振り分ける
- 仮想メソッドの引数はストレージ形式で届く。戻り値のない
  _ready / _process / _physics_process は typed 経路でストレージ
  から直接読み取り、それ以外は bridge が登録時に宣言された
  シグネチャに沿って Variant へ変換する (フォールバック)。
  独自の仮想メソッドにも `ClassBuilder::virtual_ptr_method` と
  `arg_ptr_double` / `arg_ptr_int` で typed 経路を登録できる
- メソッドは Variant 規約で振り分ける (ptrcall で呼ばれた場合も
  C 側トランポリンが Variant へ変換する)
- マクロ的な生成ツールは使わない。登録内容はすべて通常の
  MoonBit コードとして書く

## 4. ログ出力

`@core.godot_print("...")` が Godot の `print` (utility function)
経由でログへ出す。複数引数は `@core.godot_print_many` を使う。

## 5. 注意点

- Godot のオブジェクトは `Gd` ハンドル越しに操作する。ハンドルを
  破棄してもオブジェクトは解放されない。RefCounted 系は参照
  カウント、非 RefCounted 系は `free()` で解放する
- 所有する `Variant` や値型ラッパーは `dispose()` で破棄する。
  借り物の Variant (ディスパッチ引数など) は破棄しない
- Godot 本体を必要とする処理は `moon test` では検証できない。
  単体テストはストレージ変換やレジストリなど純粋な部分に限り、
  残りは demo / sample のヘッドレス統合テストで検証する
