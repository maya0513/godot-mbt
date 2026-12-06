# 受け側ディスパッチの計測

利用者クラスの仮想メソッド (`_process` など) が Godot から呼ばれるときの
受け側コストを測るためのシーンと手順。

## 構成

- `bench_game/` パッケージ: 計測用クラス `MoonBenchNode`
  (`_process` で delta を累積するだけの最小実装)
- `bench/main.tscn`: `MoonBenchNode` を 1000 個配置し、ルートに
  計測ドライバ `bench_main.gd` を付けたシーン
- ドライバは最初のフレームで計測を開始し、120 フレーム経過後に
  `BENCH_MS <経過ミリ秒>` を出力して終了する

## 手順

```
pkf run bench        # build 込みで実行し、BENCH_MS の出力を確認する
```

手で測る場合:

```
godot --headless --path bench --import
godot --headless --fixed-fps 60 --path bench
```

`--fixed-fps 60` が必須。通常のヘッドレス実行はメインループが
約 6.8ms/フレームに律速され (ノード 100 個でも 1000 個でも
BENCH_MS は約 815 で変わらない)、CPU コストが見えなくなる。
`--fixed-fps` ではループが CPU 律速になり、ノード 100 個で
約 7ms、1000 個で下表の値になることを確認済み。

## 計測結果 (このマシン、3 回の中央値)

120 フレーム × 1000 ノード = 120,000 回の `_process` ディスパッチ。

| 経路 | BENCH_MS | 1 回あたり (空シーン分を差し引き) |
|---|---|---|
| Variant 経由 (従来) | 153 | 約 1.22 μs |
| typed 経路 (ストレージ直読み) | 43 | 約 0.30 μs |

typed 経路は約 3.5 倍速く、誤差範囲を大きく超えるため採用した。
対象は戻り値のない `_ready` / `_process` / `_physics_process`
(`register_node_behaviour` が自動で登録する)。それ以外の仮想
メソッドと、戻り値のあるものは従来の Variant 経路に
フォールバックする。
