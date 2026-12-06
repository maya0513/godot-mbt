///|
/// Godot の Variant の所有権付きラッパー。
/// `owned` な Variant は `dispose()` で破棄しなければならない。
/// ディスパッチ引数など借り物の Variant は owned にならない。
pub struct Variant {
  ptr : @raw.RawPtr
  owned : Bool
}

///|
pub fn Variant::nil() -> Variant {
  { ptr: @raw.variant_new_nil(), owned: true, }
}

///|
/// 既存の Variant ポインタの所有権を引き取る。
pub fn Variant::from_raw(ptr : @raw.RawPtr) -> Variant {
  { ptr, owned: true, }
}

///|
/// 借り物の Variant として参照する (dispose しても破棄しない)。
pub fn Variant::borrowed(ptr : @raw.RawPtr) -> Variant {
  { ptr, owned: false, }
}

///|
pub fn Variant::raw_ptr(self : Variant) -> @raw.RawPtr {
  self.ptr
}

///|
pub fn Variant::is_null(self : Variant) -> Bool {
  self.ptr.is_null()
}

///|
pub fn Variant::dispose(self : Variant) -> Unit {
  if self.owned && not(self.ptr.is_null()) {
    @raw.variant_destroy(self.ptr)
  }
}

///|
pub fn Variant::clone(self : Variant) -> Variant {
  { ptr: @raw.variant_new_copy(self.ptr), owned: true, }
}

///|
pub fn Variant::type_id(self : Variant) -> Int32 {
  @raw.variant_type(self.ptr)
}

///|
pub fn Variant::is_nil(self : Variant) -> Bool {
  self.type_id() == VARIANT_TYPE_NIL
}

///|
pub fn Variant::from_bool(v : Bool) -> Variant {
  { ptr: @raw.variant_new_bool(v), owned: true, }
}

///|
pub fn Variant::from_int(v : Int64) -> Variant {
  { ptr: @raw.variant_new_int(v), owned: true, }
}

///|
pub fn Variant::from_double(v : Double) -> Variant {
  { ptr: @raw.variant_new_double(v), owned: true, }
}

///|
pub fn Variant::from_string(v : String) -> Variant {
  { ptr: @raw.variant_new_string(v), owned: true, }
}

///|
pub fn Variant::from_gstring(v : GString) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_STRING, v.storage())
}

///|
pub fn Variant::from_string_name(v : StringName) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_STRING_NAME, v.storage())
}

///|
pub fn Variant::from_node_path(v : NodePath) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_NODE_PATH, v.storage())
}

///|
pub fn Variant::from_array(v : GArray) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_ARRAY, v.storage())
}

///|
pub fn Variant::from_dictionary(v : Dictionary) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_DICTIONARY, v.storage())
}

///|
pub fn Variant::from_callable(v : Callable) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_CALLABLE, v.storage())
}

///|
pub fn Variant::from_signal(v : Signal) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_SIGNAL, v.storage())
}

///|
pub fn Variant::from_object(v : Gd) -> Variant {
  { ptr: @raw.variant_new_object(v.raw_ptr()), owned: true, }
}

///|
pub fn Variant::from_rid(v : RID) -> Variant {
  { ptr: @raw.variant_new_rid(v.id), owned: true, }
}

///|
/// builtin 型のストレージから Variant を作る。
pub fn Variant::from_storage(
  type_id~ : Int32,
  storage : FixedArray[Byte],
) -> Variant {
  { ptr: @raw.variant_from_storage(type_id, storage), owned: true, }
}

///|
/// Variant の中身を指定型のストレージへ書き出す。
pub fn Variant::to_storage(
  self : Variant,
  type_id~ : Int32,
) -> FixedArray[Byte] {
  let out : FixedArray[Byte] = FixedArray::make(
    @raw.type_storage_size(type_id),
    0,
  )
  @raw.variant_to_storage(self.ptr, type_id, out)
  out
}

///|
pub fn Variant::to_bool(self : Variant) -> Bool {
  @raw.variant_to_bool(self.ptr)
}

///|
pub fn Variant::to_int(self : Variant) -> Int64 {
  @raw.variant_to_int(self.ptr)
}

///|
pub fn Variant::to_double(self : Variant) -> Double {
  @raw.variant_to_double(self.ptr)
}

///|
/// Godot String を MoonBit String として取り出す。
pub fn Variant::to_string(self : Variant) -> String {
  @raw.variant_to_moonbit_string(self.ptr)
}

///|
pub fn Variant::to_gstring(self : Variant) -> GString {
  GString::from_storage(self.to_storage(type_id=VARIANT_TYPE_STRING))
}

///|
pub fn Variant::to_string_name(self : Variant) -> StringName {
  StringName::from_storage(self.to_storage(type_id=VARIANT_TYPE_STRING_NAME))
}

///|
pub fn Variant::to_node_path(self : Variant) -> NodePath {
  NodePath::from_storage(self.to_storage(type_id=VARIANT_TYPE_NODE_PATH))
}

///|
pub fn Variant::to_array(self : Variant) -> GArray {
  GArray::from_storage(self.to_storage(type_id=VARIANT_TYPE_ARRAY))
}

///|
pub fn Variant::to_dictionary(self : Variant) -> Dictionary {
  Dictionary::from_storage(self.to_storage(type_id=VARIANT_TYPE_DICTIONARY))
}

///|
pub fn Variant::to_callable(self : Variant) -> Callable {
  Callable::from_storage(self.to_storage(type_id=VARIANT_TYPE_CALLABLE))
}

///|
pub fn Variant::to_signal(self : Variant) -> Signal {
  Signal::from_storage(self.to_storage(type_id=VARIANT_TYPE_SIGNAL))
}

///|
pub fn Variant::to_object(self : Variant) -> Gd {
  Gd::from_raw_ptr(@raw.variant_to_object(self.ptr))
}

///|
pub fn Variant::to_rid(self : Variant) -> RID {
  { id: @raw.variant_to_rid(self.ptr), }
}

///|
/// メソッド呼び出し (汎用 Variant 経路)。戻り値の Variant を返す。
pub fn Variant::call(
  self : Variant,
  method_name : String,
  args : Array[Variant],
) -> Variant {
  let ret = Variant::nil()
  let arg_ptrs : Array[@raw.RawPtr] = args.map(fn(v) { v.ptr })
  let _err = @raw.variant_call(self.ptr, method_name, arg_ptrs, ret.ptr)
  ret
}

///|
/// 演算子評価。評価できなければ None。
pub fn Variant::evaluate(
  self : Variant,
  op : Int32,
  other : Variant,
) -> Variant? {
  let ret = Variant::nil()
  if @raw.variant_evaluate(op, self.ptr, other.ptr, ret.ptr) {
    Some(ret)
  } else {
    ret.dispose()
    None
  }
}

///|
/// Godot の print で出力する。
pub fn Variant::print(self : Variant) -> Unit {
  @raw.print_variant(self.ptr)
}

///|
/// MoonBit の値を Godot の print で出力する便利関数。
pub fn godot_print(value : String) -> Unit {
  let v = Variant::from_string(value)
  v.print()
  v.dispose()
}

///|
/// 複数の Variant を空白区切りで print する。
pub fn godot_print_many(values : Array[Variant]) -> Unit {
  for v in values {
    v.print()
  }
}
