///|
/// 型付き配列の統合検証用カスタムクラス MoonTypedProbe。
/// ready で (1) Node::get_children が返す型付き配列の要素型読み戻し、
/// (2) 型付き配列を自前で構築して Font::set_fallbacks へ渡し、
/// get_fallbacks で型が保持されることの読み戻し、
/// (3) 無型配列の is_typed が false であること、を print する。

///|
pub struct MoonTypedProbe {
  dummy : Int64
}

///|
pub fn MoonTypedProbe::new() -> MoonTypedProbe {
  { dummy: 0, }
}

///|
pub impl @api.NodeBehaviour for MoonTypedProbe with fn ready(_self, obj) {
  // (1) Godot API から受け取った型付き配列の要素型を読み戻す。
  let node = @api.Node::from_gd(obj)
  let children = node.get_children(false)
  let cinfo = children.typed_info()
  @core.godot_print(
    "TYPED_CHILDREN builtin=\{cinfo.builtin_type} class=\{cinfo.class_name.to_moonbit()} size=\{children.size()} typed=\{children.is_typed()}",
  )
  cinfo.dispose()
  children.dispose()
  // (2) 型付き配列を構築して別の API へ渡し、型の保持を読み戻す。
  let font_gd = @core.Gd::construct("FontFile")
  let font = @api.Font::from_gd(font_gd)
  let arr = @core.GArray::new_typed_class("Font")
  let elem_gd = @core.Gd::construct("FontFile")
  let fv = @core.Variant::from_object(elem_gd)
  arr.push_back(fv)
  fv.dispose()
  font.set_fallbacks(arr)
  arr.dispose()
  let back = font.get_fallbacks()
  let binfo = back.typed_info()
  let bname = binfo.class_name.to_moonbit()
  let bsize = back.size()
  let btyped = back.is_typed()
  @core.godot_print("TYPED_FONT class=\{bname} size=\{bsize} typed=\{btyped}")
  binfo.dispose()
  back.dispose()
  let _ = elem_gd.ref_dec()
  let _ = font_gd.ref_dec()
  // (3) 無型配列。
  let plain = @core.GArray::new()
  @core.godot_print("TYPED_PLAIN typed=\{plain.is_typed()}")
  plain.dispose()
}

///|
pub impl @api.NodeBehaviour for MoonTypedProbe with fn process(
  _self,
  _obj,
  _delta,
) {
  ()
}

///|
pub impl @api.NodeBehaviour for MoonTypedProbe with fn physics_process(
  _self,
  _obj,
  _delta,
) {
  ()
}

///|
pub impl @api.NodeBehaviour for MoonTypedProbe with fn input(
  _self,
  _obj,
  _event,
) {
  ()
}

///|
pub impl @api.NodeBehaviour for MoonTypedProbe with fn notification(
  _self,
  _what,
) {
  ()
}

///|
pub impl @api.NodeBehaviour for MoonTypedProbe with fn to_string(_self) {
  "MoonTypedProbe"
}

///|
/// MoonTypedProbe を ClassDB へ登録する。
pub fn register_moon_typed_probe() -> Unit {
  let _b = @api.register_node_behaviour(
    "MoonTypedProbe",
    parent="Node",
    create=fn() { MoonTypedProbe::new() },
    build=fn(b) { b },
  )
  ()
}
