# godot-mbt

[![CI](https://github.com/maya0513/godot-mbt/actions/workflows/ci.yml/badge.svg)](https://github.com/maya0513/godot-mbt/actions/workflows/ci.yml)

Godot 4.8 を MoonBit で使うためのバインディング。mooncakes に
`maya0513/godot-mbt` として公開済み (0.2.0 で Godot 4.8 対応)。

- リポジトリ: https://github.com/maya0513/godot-mbt
- パッケージページ: https://mooncakes.io/docs/maya0513/godot-mbt

## バージョンと対象 Godot

バージョン付けは semver に従う。対象 Godot の変更は破壊的変更と
みなし、0.x の間はマイナーバージョンの更新として扱う。

| godot-mbt | 対象 Godot |
|---|---|
| 0.2.0 | 4.8 |
| 0.1.0 | 4.7.2 |

## 前提ツール

- **Godot 本体は 4.8 を別途用意する**。このリポジトリの開発では
  システム側の 4.8 を使う (dotfiles が `/opt/godot` で管理し、
  `/usr/local/bin/godot` から呼ぶ)。mise では固定しない。
  CI では公式リリースから 4.8 を取得している
- mise で固定するのは **moon** (MoonBit ツールチェーン)、
  **pkl**、**pkf** (pkfire) のみ (`mise.toml`)
- タスクランナーは pkfire (`pkf` / `Taskfile.pkl`)。
  開発コマンドはすべて Taskfile のタスク経由で実行する

## 設計

- 対象は Godot **4.8** に固定 (当面)。プラットフォームは
  Linux x86_64 / Windows x86_64 / macOS arm64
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
| `host/` | GDExtension エントリを持つ C ホスト。`gdextension_interface.h` は Godot 4.8 本体から生成して vendoring |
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

## 使い始め

ライブラリとして使う場合:

```sh
moon add maya0513/godot-mbt
```

ただし実際にゲームで使うには、自作クラスを登録する bridge
パッケージと C ホストを自分のプロジェクト側に用意し、共有
ライブラリをビルドする必要がある。このリポジトリの構成
(`host/`, `bridge/`, `scripts/build_ext.py`, `demo/`, `sample/`)
がそのまま雛形になる。最短の動作確認は:

```sh
git clone https://github.com/maya0513/godot-mbt
cd godot-mbt
mise install     # moon / pkl / pkf (Godot 4.8 本体は別途用意)
pkf run build    # demo / sample / bench の bin へ共有ライブラリを配置
pkf run demo     # ヘッドレスで MoonPlayer の動作を照合
pkf run sample   # ゲーム風サンプル (MoonMover)
```

## ビルドと検証

```sh
mise install    # moon / pkl / pkf のみ (Godot は入れない)
pkf run ci      # check / fmt-check / test / build / demo / sample
```

個別タスク: `pkf run check`, `pkf run test`, `pkf run build`
(.so を作って demo/bin と sample/bin へ配置), `pkf run demo`,
`pkf run sample`, `pkf run integration` (demo + sample の
ヘッドレス実行と期待出力照合), `pkf run gen` (bindgen 再生成)。

## カバレッジ (Godot 4.8 extension_api.json に対して)

生成器の集計は `bindgen/report.json` にある。要約:

- interface 関数: 179 / 179
- クラス: 1069 / 1069、メソッド: 17142 / 17205
  (ptrcall 15995 + Variant 経路 1147。未対応 63 件はポインタ型の
  引数・戻り値などで、変換手段がないため。内訳は report.json 参照)
- builtin: 38 種のうち原始型 4 種 (Nil / bool / int / float) を除く
  34 種を core で手書き対応
- utility 関数: 114 / 114、singleton: 42 / 42、シグナル: 518
- enum: 799 件中 733 件を MoonBit の enum 型として生成、
  23 件を定数フォールバック、43 件の bitfield を定数化。
  クラス定数・enum 値などの定数 785 件はすべて `pub const`
- enum 署名: 型のある enum はメソッド引数 1197 件・戻り値 698 件で
  その enum 型を使い、ptrcall / Variant 境界で Int64 へ変換する
- プロパティアクセサ: 4270 件中 4234 件に getter を呼ぶ
  フィールド風アクセサを生成 (規則と対象外は bindgen/report.json)

## 既知の制限

- 対応プラットフォームは Linux x86_64 / Windows x86_64 /
  macOS arm64。他の Godot バージョンは未対応
- macOS 向けの .dylib はアドホック署名のみで、公証
  (notarization) はしていない。配布する場合は開発者署名と
  公証が別途必要
- Windows / macOS は CI でビルドと Godot ヘッドレスでの
  ロード・demo 動作までを検証している。実機でのゲーム動作
  確認は Linux が中心
- 型として表現できない enum (負値・別名を持つもの) と bitfield は
  シグネチャでも Int64 + 定数のまま (対象件数は bindgen/report.json)
- 利用者クラスの仮想メソッドのうち、戻り値のない
  _ready / _process / _physics_process 以外は、Godot からの
  呼び出し時に Variant へ変換してから MoonBit ハンドラへ渡る
  (上記 3 つは引数ストレージを直接読む typed 経路を使う。
  計測は bench/README.md)
- Variant の indexed/keyed アクセスは Array / Dictionary のみ対応
  (Packed 系は要素ポインタ経由の専用実装を使う)
