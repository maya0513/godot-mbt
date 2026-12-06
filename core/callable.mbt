///|
/// MoonBit 関数を Godot の Callable として公開するための登録表。
/// C 側のカスタム Callable トランポリンが fn_id でここへ戻ってくる。
let callable_registry : Map[Int64, (Array[Variant]) -> Variant] = Map([])

///|
let callable_next_id : Ref[Int64] = Ref(1)

///|
/// カスタム Callable のディスパッチ (bridge から呼ばれる)。
pub fn dispatch_callable(fn_id : Int64, args : Array[Variant]) -> Variant {
  match callable_registry.get(fn_id) {
    Some(f) => f(args)
    None => Variant::nil()
  }
}

///|
/// カスタム Callable の解放通知 (bridge から呼ばれる)。
pub fn dispatch_callable_free(fn_id : Int64) -> Unit {
  callable_registry.remove(fn_id)
}

///|
/// Godot Callable のストレージ所有ラッパー。
pub struct Callable {
  data : FixedArray[Byte]
}

///|
pub fn Callable::new() -> Callable {
  let data : FixedArray[Byte] = FixedArray::make(16, 0)
  let _ok = @raw.builtin_construct(VARIANT_TYPE_CALLABLE, 0, [], data)
  { data, }
}

///|
/// オブジェクトのメソッドを指す Callable を作る。
pub fn Callable::from_object_method(obj : Gd, method_name : String) -> Callable {
  let data : FixedArray[Byte] = FixedArray::make(16, 0)
  @raw.callable_from_object_method(obj.raw_ptr(), method_name, data)
  { data, }
}

///|
/// MoonBit の関数からカスタム Callable を作る。
pub fn Callable::from_function(f : (Array[Variant]) -> Variant) -> Callable {
  let id = callable_next_id.val
  callable_next_id.val = id + 1
  callable_registry[id] = f
  let data : FixedArray[Byte] = FixedArray::make(16, 0)
  @raw.callable_custom_new(id, data)
  { data, }
}

///|
pub fn Callable::from_storage(data : FixedArray[Byte]) -> Callable {
  { data, }
}

///|
pub fn Callable::storage(self : Callable) -> FixedArray[Byte] {
  self.data
}

///|
pub fn Callable::clone(self : Callable) -> Callable {
  let data : FixedArray[Byte] = FixedArray::make(16, 0)
  @raw.builtin_copy(VARIANT_TYPE_CALLABLE, self.data, data)
  { data, }
}

///|
pub fn Callable::dispose(self : Callable) -> Unit {
  @raw.builtin_destroy(VARIANT_TYPE_CALLABLE, self.data)
}

///|
/// Callable を呼び出す。戻り値は呼び出し結果の Variant。
pub fn Callable::call(self : Callable, args : Array[Variant]) -> Variant {
  let ret = Variant::nil()
  let arg_ptrs : Array[@raw.RawPtr] = args.map(fn(v) { v.raw_ptr() })
  let _err = @raw.callable_call(self.data, arg_ptrs, ret.raw_ptr())
  ret
}

///|
pub fn Callable::is_valid(self : Callable) -> Bool {
  let v = Variant::from_callable(self.clone())
  let r = v.call("is_valid", [])
  let b = r.to_bool()
  r.dispose()
  v.dispose()
  b
}

///|
/// Godot Signal のストレージ所有ラッパー。
pub struct Signal {
  data : FixedArray[Byte]
}

///|
pub fn Signal::new() -> Signal {
  let data : FixedArray[Byte] = FixedArray::make(16, 0)
  let _ok = @raw.builtin_construct(VARIANT_TYPE_SIGNAL, 0, [], data)
  { data, }
}

///|
pub fn Signal::from_object(obj : Gd, name : String) -> Signal {
  let data : FixedArray[Byte] = FixedArray::make(16, 0)
  @raw.signal_from_object(obj.raw_ptr(), name, data)
  { data, }
}

///|
pub fn Signal::from_storage(data : FixedArray[Byte]) -> Signal {
  { data, }
}

///|
pub fn Signal::storage(self : Signal) -> FixedArray[Byte] {
  self.data
}

///|
pub fn Signal::clone(self : Signal) -> Signal {
  let data : FixedArray[Byte] = FixedArray::make(16, 0)
  @raw.builtin_copy(VARIANT_TYPE_SIGNAL, self.data, data)
  { data, }
}

///|
pub fn Signal::dispose(self : Signal) -> Unit {
  @raw.builtin_destroy(VARIANT_TYPE_SIGNAL, self.data)
}

///|
/// シグナルを発火する。
pub fn Signal::emit(self : Signal, args : Array[Variant]) -> Unit {
  let v = Variant::from_signal(self.clone())
  let r = v.call("emit", args)
  r.dispose()
  v.dispose()
}

///|
pub fn Signal::get_object(self : Signal) -> Gd {
  let v = Variant::from_signal(self.clone())
  let r = v.call("get_object", [])
  let obj = r.to_object()
  r.dispose()
  v.dispose()
  obj
}

///|
pub fn Signal::get_name(self : Signal) -> String {
  let v = Variant::from_signal(self.clone())
  let r = v.call("get_name", [])
  let name = r.to_string_name()
  let s = name.to_moonbit()
  name.dispose()
  r.dispose()
  v.dispose()
  s
}
