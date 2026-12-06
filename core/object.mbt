///|
/// Godot オブジェクトへのハンドル。所有権は Godot 側にあり、
/// このハンドル自体は破棄してもオブジェクトは解放されない。
/// RefCounted 系は参照カウント、非 RefCounted 系は `free()` で解放する。
pub struct Gd {
  ptr : @raw.RawPtr
}

///|
pub fn Gd::null() -> Gd {
  { ptr: @raw.RawPtr::null(), }
}

///|
pub fn Gd::from_raw_ptr(ptr : @raw.RawPtr) -> Gd {
  { ptr, }
}

///|
pub fn Gd::raw_ptr(self : Gd) -> @raw.RawPtr {
  self.ptr
}

///|
pub fn Gd::is_null(self : Gd) -> Bool {
  self.ptr.is_null()
}

///|
pub fn Gd::instance_id(self : Gd) -> Int64 {
  if self.is_null() {
    0
  } else {
    @raw.object_get_instance_id(self.ptr)
  }
}

///|
/// ptrcall 用にオブジェクトポインタを格納したストレージを返す。
pub fn Gd::storage(self : Gd) -> FixedArray[Byte] {
  encode_object_storage(self)
}

///|
pub fn Gd::from_storage(data : FixedArray[Byte]) -> Gd {
  decode_object_storage(data)
}

///|
/// メソッド呼び出し (汎用 Variant 経路)。
pub fn Gd::call(
  self : Gd,
  method_name : String,
  args : Array[Variant],
) -> Variant {
  let v = Variant::from_object(self)
  let r = v.call(method_name, args)
  v.dispose()
  r
}

///|
/// プロパティ取得 (Object.get 経由)。
pub fn Gd::get_property(self : Gd, name : String) -> Variant {
  let arg = Variant::from_string_name(StringName::new(name))
  let r = self.call("get", [arg])
  arg.dispose()
  r
}

///|
/// プロパティ設定 (Object.set 経由)。
pub fn Gd::set_property(self : Gd, name : String, value : Variant) -> Unit {
  let arg = Variant::from_string_name(StringName::new(name))
  let r = self.call("set", [arg, value])
  r.dispose()
  arg.dispose()
}

///|
/// RefCounted の初期参照を行う。RefCounted でなければ false。
pub fn Gd::ref_init(self : Gd) -> Bool {
  @raw.ref_init(self.ptr)
}

///|
pub fn Gd::ref_inc(self : Gd) -> Bool {
  @raw.ref_inc(self.ptr)
}

///|
/// 参照を減らす。true が返ったら参照カウントが 0 になった合図。
pub fn Gd::ref_dec(self : Gd) -> Bool {
  @raw.ref_dec(self.ptr)
}

///|
/// 非 RefCounted オブジェクトを解放する (Object.free 相当)。
pub fn Gd::free(self : Gd) -> Unit {
  let r = self.call("free", [])
  r.dispose()
}

///|
/// シグナルに Callable を接続する。戻り値は Error (0 = OK)。
pub fn Gd::connect_signal(
  self : Gd,
  signal_name : String,
  callable : Callable,
) -> Int64 {
  let a0 = Variant::from_string_name(StringName::new(signal_name))
  let a1 = Variant::from_callable(callable)
  let r = self.call("connect", [a0, a1])
  let e = r.to_int()
  r.dispose()
  a0.dispose()
  a1.dispose()
  e
}

///|
/// シグナルを発火する。
pub fn Gd::emit_signal(
  self : Gd,
  signal_name : String,
  args : Array[Variant],
) -> Unit {
  let a0 = Variant::from_string_name(StringName::new(signal_name))
  let all : Array[Variant] = [a0]
  for a in args {
    all.push(a)
  }
  let r = self.call("emit_signal", all)
  r.dispose()
  a0.dispose()
}

///|
/// クラス名を Godot 側から取得する。
pub fn Gd::get_class_name(self : Gd) -> String {
  let r = self.call("get_class", [])
  let s = r.to_string()
  r.dispose()
  s
}

///|
/// 指定クラスのインスタンスかどうか (Object.is_class)。
pub fn Gd::is_class(self : Gd, class_name : String) -> Bool {
  let a0 = Variant::from_string(class_name)
  let r = self.call("is_class", [a0])
  let b = r.to_bool()
  r.dispose()
  a0.dispose()
  b
}

///|
/// 新しいオブジェクトをクラス名から生成する (ClassDB 経由)。
pub fn Gd::construct(class_name : String) -> Gd {
  Gd::from_raw_ptr(@raw.classdb_construct_object(class_name))
}
