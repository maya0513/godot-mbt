///|
/// サンプル用カスタムクラス MoonMover。
/// Node2D を継承し、生成バインディングの ptrcall ラッパーで実際に
/// ノードを動かす。右端に到達したら目標到達をログへ出す。

///|
pub struct MoonMover {
  mut x : Double
  mut dir : Double
  mut frames : Int64
  mut goal_reported : Bool
  mut obj : @core.Gd
}

///|
pub fn MoonMover::new() -> MoonMover {
  { x: 40.0, dir: 1.0, frames: 0, goal_reported: false, obj: @core.Gd::null(), }
}

///|
pub impl @api.NodeBehaviour for MoonMover with fn ready(_self, _obj) {
  @core.godot_print("[MoonMover] ready")
}

///|
pub impl @api.NodeBehaviour for MoonMover with fn process(self, _obj, delta) {
  self.frames = self.frames + 1
  self.x = self.x + self.dir * 300.0 * delta
  if self.x > 360.0 {
    self.x = 360.0
    self.dir = -1.0
  }
  if self.x < 40.0 {
    self.x = 40.0
    self.dir = 1.0
  }
  if !self.obj.is_null() {
    let node2d = @api.Node2D::from_gd(self.obj)
    node2d.set_position(@core.Vector2::new(self.x, 120.0))
    if self.frames == 150 {
      let pos = node2d.get_position()
      @core.godot_print("[MoonMover] frame=150 position=(\{pos.x}, \{pos.y})")
    }
  }
  if self.x >= 360.0 && !self.goal_reported {
    self.goal_reported = true
    @core.godot_print("SAMPLE_GOAL_REACHED x=\{self.x}")
  }
}

///|
pub impl @api.NodeBehaviour for MoonMover with fn physics_process(
  _self,
  _obj,
  _delta,
) {
  ()
}

///|
pub impl @api.NodeBehaviour for MoonMover with fn input(_self, _obj, _event) {
  ()
}

///|
pub impl @api.NodeBehaviour for MoonMover with fn notification(_self, _what) {
  ()
}

///|
pub impl @api.NodeBehaviour for MoonMover with fn to_string(self) {
  "MoonMover(x=\{self.x})"
}

///|
/// MoonMover を ClassDB へ登録する。
pub fn register_moon_mover() -> Unit {
  let _b = @api.register_node_behaviour(
    "MoonMover",
    parent="Node2D",
    create=fn() { MoonMover::new() },
    build=fn(b) {
      b.on_bind(fn(inst, obj) { inst.obj = obj })
      b.method_on(
        "get_x",
        return_type=@core.VARIANT_TYPE_FLOAT,
        arg_types=[],
        arg_names=[],
        f=fn(inst, _obj, _args) { @core.Variant::from_double(inst.x) },
      )
      b
    },
  )
  ()
}

///|
/// サンプル側の全クラスを登録する (bridge の初期化から呼ばれる)。
pub fn register_all() -> Unit {
  register_moon_mover()
}
