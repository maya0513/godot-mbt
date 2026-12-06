# godot-mbt

Godot を MoonBit で使うためのバインディング。mooncakes へは
`maya0513/godot-mbt` として公開する予定。

## 決定事項

- 対象は Godot **4.7.2** に固定 (当面)
- MoonBit は **native ターゲット**。GDExtension は C ABI の共有
  ライブラリを要求するため、他のターゲットでは成立しない
- 共有ライブラリは薄い C ホスト (`host/`) が担い、MoonBit の
  静的アーカイブをリンクする構成 (Phase 1 で接続)
- 参考実装は活発にメンテされている他言語実装:
  godot-cpp (公式 C++)、godot-rust / gdext、Godot 公式の
  GDExtension C example、graphics.gd (Go)
- ツールは mise で揃える (`mise.toml`)。タスクランナーは
  pkfire (`pkf` / `Taskfile.pkl`)

## 層構成

依存は一方向 (api → core → raw)。FFI は raw 層と C ホストだけに閉じる。

| パッケージ | 役割 |
|---|---|
| `raw/` | `extension_api.json` / `gdextension_interface.json` から生成する 1 対 1 の低レイヤ |
| `core/` | Variant・String・Object の寿命管理など安全な土台 (手書き) |
| `api/` | クラスラッパーと利用者クラスの登録 |
| `bindgen/` | raw 層の生成器 |
| `host/` | GDExtension エントリを持つ C ホスト。`gdextension_interface.h` は Godot 4.7.2 本体から生成して vendoring |
| `demo/` | 検証用の最小 Godot プロジェクト |

## Phase 計画

- Phase 0 (現在): 骨組み + 空の拡張が Godot に読めること
- Phase 1: MoonBit 静的アーカイブのリンクと `moonbit_init()` 呼び出し、
  インターフェース関数ポインタの読み込み、最小の Variant
- Phase 2: MoonBit 製カスタム Node が 1 つ動く
- Phase 3: core 型の拡充
- Phase 4: bindgen で全クラス生成
- Phase 5: 利用者向け API の書き味の改善

## ビルド手順

```sh
mise install
pkf run build   # demo/bin/godot_mbt.so を作る
pkf run demo    # Godot ヘッドレスで読み込み確認
pkf run ci      # check / fmt-check / test / build / demo
```

`moon check --target native` と `moon test --target native` も直接実行できる。
