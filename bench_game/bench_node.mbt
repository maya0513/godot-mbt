///|
/// 受け側ディスパッチの計測用カスタムクラス MoonBenchNode。
/// _process で delta を累積するだけの最小実装。bench プロジェクトに
/// 1000 個配置し、一定フレームの処理時間を測る (bench/README.md)。

///|
pub struct MoonBenchNode {
  mut total : Double
  mut frames : Int64
}

///|
pub fn MoonBenchNode::new() -> MoonBenchNode {
  { total: 0.0, frames: 0, }
}

///|
pub impl @api.NodeBehaviour for MoonBenchNode with fn ready(_self, _obj) {
  ()
}

///|
pub impl @api.NodeBehaviour for MoonBenchNode with fn process(self, _obj, delta) {
  self.total = self.total + delta
  self.frames = self.frames + 1
}

///|
pub impl @api.NodeBehaviour for MoonBenchNode with fn physics_process(
  _self,
  _obj,
  _delta,
) {
  ()
}

///|
pub impl @api.NodeBehaviour for MoonBenchNode with fn input(_self, _obj, _event) {
  ()
}

///|
pub impl @api.NodeBehaviour for MoonBenchNode with fn notification(_self, _what) {
  ()
}

///|
pub impl @api.NodeBehaviour for MoonBenchNode with fn to_string(self) {
  "MoonBenchNode(total=\{self.total})"
}

///|
/// MoonBenchNode を ClassDB へ登録する。
pub fn register_moon_bench_node() -> Unit {
  let _b = @api.register_node_behaviour(
    "MoonBenchNode",
    parent="Node",
    create=fn() { MoonBenchNode::new() },
    build=fn(b) { b },
  )
  ()
}

///|
/// bench 用クラスの登録 (bridge の初期化から呼ばれる)。
pub fn register_all() -> Unit {
  register_moon_bench_node()
}
