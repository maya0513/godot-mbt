///|
/// Phase 2 の検証用カスタムクラス MoonPlayer。
/// Node を継承し、ready/process の仮想、メソッド、プロパティ、シグナルを持つ。

///|
pub struct MoonPlayer {
  mut speed : Double
  mut x : Double
  mut frames : Int64
  mut obj : @core.Gd
}

///|
pub fn MoonPlayer::new() -> MoonPlayer {
  { speed: 120.0, x: 0.0, frames: 0, obj: @core.Gd::null(), }
}

///|
pub impl @api.NodeBehaviour for MoonPlayer with fn ready(_self, _obj) {
  @core.godot_print("[MoonPlayer] ready")
}

///|
pub impl @api.NodeBehaviour for MoonPlayer with fn process(self, _obj, delta) {
  self.frames = self.frames + 1
  self.x = self.x + self.speed * delta
  if self.frames == 30 {
    @core.godot_print("[MoonPlayer] frames=30 x=\{self.x} speed=\{self.speed}")
    if !self.obj.is_null() {
      let arg = @core.Variant::from_double(self.x)
      self.obj.emit_signal("moved", [arg])
      arg.dispose()
    }
  }
}

///|
pub impl @api.NodeBehaviour for MoonPlayer with fn physics_process(
  _self,
  _obj,
  _delta,
) {
  ()
}

///|
pub impl @api.NodeBehaviour for MoonPlayer with fn input(_self, _obj, _event) {
  ()
}

///|
pub impl @api.NodeBehaviour for MoonPlayer with fn notification(_self, _what) {
  ()
}

///|
pub impl @api.NodeBehaviour for MoonPlayer with fn to_string(self) {
  "MoonPlayer(x=\{self.x})"
}

///|
/// MoonPlayer を ClassDB へ登録する。
pub fn register_moon_player() -> Unit {
  let _b = @api.register_node_behaviour(
    "MoonPlayer",
    parent="Node",
    create=fn() { MoonPlayer::new() },
    build=fn(b) {
      b.on_bind(fn(inst, obj) { inst.obj = obj })
      b.method_on(
        "greet",
        return_type=@core.VARIANT_TYPE_STRING,
        arg_types=[@core.VARIANT_TYPE_STRING],
        arg_names=["who"],
        f=fn(_inst, _obj, args) {
          let who = @api.arg_string(args, 0)
          @core.Variant::from_string("Hello, \{who}, from MoonBit!")
        },
      )
      b.method_on(
        "set_speed",
        return_type=@core.VARIANT_TYPE_NIL,
        arg_types=[@core.VARIANT_TYPE_FLOAT],
        arg_names=["value"],
        f=fn(inst, _obj, args) {
          inst.speed = @api.arg_double(args, 0)
          @core.Variant::nil()
        },
      )
      b.method_on(
        "get_speed",
        return_type=@core.VARIANT_TYPE_FLOAT,
        arg_types=[],
        arg_names=[],
        f=fn(inst, _obj, _args) { @core.Variant::from_double(inst.speed) },
      )
      b.method_on(
        "get_x",
        return_type=@core.VARIANT_TYPE_FLOAT,
        arg_types=[],
        arg_names=[],
        f=fn(inst, _obj, _args) { @core.Variant::from_double(inst.x) },
      )
      b.property(
        "speed",
        @core.VARIANT_TYPE_FLOAT,
        getter="get_speed",
        setter="set_speed",
      )
      b.signal("moved", arg_types=[@core.VARIANT_TYPE_FLOAT], arg_names=[
        "new_x",
      ])
      b
    },
  )
  ()
}

///|
/// 全ユーザー定義クラスを登録する (bridge の初期化から呼ばれる)。
pub fn register_all() -> Unit {
  register_moon_player()
  register_moon_typed_probe()
  @core.godot_print("[godot-mbt] user classes registered")
}
