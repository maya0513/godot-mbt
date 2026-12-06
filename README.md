# godot-mbt

Godot 4.7.2 を MoonBit で使うためのバインディング。mooncakes へは
`maya0513/godot-mbt` として公開する予定。

## 前提ツール

- **Godot 本体はシステム側の 4.7.2 を使う** (dotfiles が
  `/opt/godot` で管理し、`/usr/local/bin/godot` から呼ぶ)。
  mise では固定しない
- mise で固定するのは **moon** (MoonBit ツールチェーン)、
  **pkl**、**pkf** (pkfire) のみ (`mise.toml`)
- タスクランナーは pkfire (`pkf` / `Taskfile.pkl`)。
  開発コマンドはすべて Taskfile のタスク経由で実行する

## 設計

- 対象は Godot **4.7.2** に固定 (当面)。プラットフォームは
  Linux x86_64 のみ
- MoonBit は **native ターゲット**。GDExtension は C ABI の共有
  ライブラリを要求するため、他のターゲットでは成立しない
- 共有ライブラリは薄い C ホスト (`host/`) が担い、MoonBit の
  `foreign_library` 静的アーカイブ (bridge パッケージ) をリンクする。
  初期化時に `moonbit_init()` を呼び、インターフェース関数
  ポインタを raw 層へ渡す
- 通常のメソッド呼び出しは **ptrcall を既定** とし、Variant 経由の
  `call` は汎用フォールバックに留める
- 参考実装は活発にメンテされている他言語実装:
  godot-cpp (公式 C++)、godot-rust / gdext、Godot 公式の
  GDExtension C example、graphics.gd (Go)、godot-zig、odin-godot

## 層構成

依存は一方向 (api → core → raw)。FFI と unsafe は raw 層と
C ホストだけに閉じ、公開 API は core / api のみ。

| パッケージ | 役割 |
|---|---|
| `raw/` | GDExtension インターフェースへの 1 対 1 低レイヤ (手書きスタブ + 生成フォワーダ) |
| `core/` | Variant・String・各種 builtin 型・Object の寿命管理など安全な土台 (手書き) |
| `api/` | 生成クラスラッパーと、利用者クラスの登録 (トレイト + 登録ビルダ) |
| `bindgen/` | `extension_api.json` からバインディングを生成する生成器 |
| `bridge/` | C ホストと api レジストリを繋ぐ foreign_library |
| `host/` | GDExtension エントリを持つ C ホスト。`gdextension_interface.h` は Godot 4.7.2 本体から生成して vendoring |
| `demo/` | Phase 2 検証用プロジェクト (カスタム Node クラス MoonPlayer) |
| `demo_game/` | demo 用の MoonBit クラス実装 |
| `sample/` | ゲーム風サンプル (Node2D を実際に動かす MoonMover) |
| `sample_game/` | sample 用の MoonBit クラス実装 |

## クラス定義の書き味

利用者クラスは、契約 (トレイト) を先に置き、登録は宣言データで
行う。詳しくは [docs/api-guide.md](docs/api-guide.md)。

- 基底クラスごとに仮想メソッドの契約をトレイトで定義する
  (例: `NodeBehaviour` は `ready` / `process` / `physics_process` /
  `input` / `notification` / `to_string`)
- 利用者は自分の状態型にトレイトを実装し、`ClassBuilder` へ
  メソッド・プロパティ・シグナルを宣言データとして積む
- バインディング側は汎用トランポリンを 1 組だけ持ち、生成・破棄・
  仮想呼び出し・メソッド呼び出しをレジストリ経由で振り分ける。
  マクロ的な生成ツールは使わない

## ビルドと検証

```sh
mise install    # moon / pkl / pkf のみ (Godot は入れない)
pkf run ci      # check / fmt-check / test / build / demo / sample
```

個別タスク: `pkf run check`, `pkf run test`, `pkf run build`
(.so を作って demo/bin と sample/bin へ配置), `pkf run demo`,
`pkf run sample`, `pkf run integration` (demo + sample の
ヘッドレス実行と期待出力照合), `pkf run gen` (bindgen 再生成)。

## カバレッジ (Godot 4.7.2 extension_api.json に対して)

生成器の集計は `bindgen/report.json` にある。要約:

- interface 関数: 179 / 179
- クラス: 1036 / 1036、メソッド: 16762 / 16822
  (ptrcall 13946 + Variant 経路 2816。未対応 60 件はポインタ型の
  引数・戻り値で、変換手段がないため。内訳は report.json 参照)
- builtin: 38 種のうち原始型 4 種 (Nil / bool / int / float) を除く
  34 種を core で手書き対応
- utility 関数: 114 / 114、singleton: 41 / 41、シグナル: 503
- enum: 786 件中 726 件を MoonBit の enum 型として生成、
  19 件を定数フォールバック、41 件の bitfield を定数化。
  クラス定数・enum 値などの定数 737 件はすべて `pub const`

## 既知の制限

- Linux x86_64 のみ。他プラットフォーム・他 Godot バージョンは未対応
- 生成シグネチャで enum 型の引数・戻り値は Int64 として扱う
  (enum 型そのものは生成されるが、メソッド境界では数値で受け渡す)
- 型付き配列 (Typed Array) は要素型情報を保持しない
- クラスのプロパティは専用アクセサを生成せず、getter/setter
  メソッド経由で読み書きする
- 利用者クラスのメソッドは、Godot からの呼び出し時に C 側
  トランポリンで Variant へ変換してから MoonBit ハンドラへ渡る
  (Godot へ呼び出す方向は ptrcall が既定)
- Variant の indexed/keyed アクセスは Array / Dictionary のみ対応
  (Packed 系は要素ポインタ経由の専用実装を使う)
- `api/gen_enums.mbt` は生成 enum の未使用コンストラクタ警告が
  多数出る (生成コードの性質によるもの)
