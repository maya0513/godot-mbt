///|
/// # raw 層
///
/// GDExtension の C インターフェースに対する 1 対 1 の低レイヤ。
/// FFI (`extern "C"`) を書いてよいのはこのパッケージだけとする。
/// 実装の多くは `raw_stub.c` の C 側にあり、ここではその宣言と
/// 薄いラッパーを提供する。不透明ポインタは `RawPtr` で表す。

///|
/// 不透明ポインタ (void*)。Godot 側のオブジェクトやストレージを指す。
#external
pub type RawPtr

///|
pub fn RawPtr::null() -> RawPtr {
  null_ptr()
}

///|
pub fn RawPtr::is_null(self : RawPtr) -> Bool {
  ptr_is_null(self)
}

///|
pub extern "C" fn null_ptr() -> RawPtr = "gmb_null_ptr_impl"

///|
#borrow(p)
pub extern "C" fn ptr_is_null(p : RawPtr) -> Bool = "gmb_ptr_is_null_impl"

///|
/// FixedArray[Byte] のデータポインタを RawPtr として得る (ストレージ受け渡し用)。
#borrow(b)
pub extern "C" fn storage_ptr(b : FixedArray[Byte]) -> RawPtr = "gmb_identity_ptr"

///|
/// インターフェースが読み込み済みなら true。
pub fn load_interface() -> Bool {
  c_load_interface()
}

///|
pub extern "C" fn c_load_interface() -> Bool = "gmb_load_interface"

///|
pub fn interface_loaded() -> Bool {
  c_interface_loaded()
}

///|
pub extern "C" fn c_interface_loaded() -> Bool = "gmb_interface_loaded"

///|
pub fn version_major() -> Int32 {
  c_version_major()
}

///|
pub extern "C" fn c_version_major() -> Int32 = "gmb_version_major"

///|
pub fn version_minor() -> Int32 {
  c_version_minor()
}

///|
pub extern "C" fn c_version_minor() -> Int32 = "gmb_version_minor"

///|
pub fn version_patch() -> Int32 {
  c_version_patch()
}

///|
pub extern "C" fn c_version_patch() -> Int32 = "gmb_version_patch"

///|
/// Variant 型 (Variant.Type) のストレージサイズ。
pub fn type_storage_size(type_id : Int32) -> Int32 {
  c_type_storage_size(type_id)
}

///|
pub extern "C" fn c_type_storage_size(type_id : Int32) -> Int32 = "gmb_type_storage_size"

///|
/// Godot のメモリアロケータで確保する。
pub fn mem_alloc(size : Int32) -> RawPtr {
  c_mem_alloc(size)
}

///|
pub extern "C" fn c_mem_alloc(size : Int32) -> RawPtr = "gmb_mem_alloc"

///|
#borrow(p)
pub extern "C" fn c_mem_free(p : RawPtr) -> Unit = "gmb_mem_free"

///|
pub fn mem_free(p : RawPtr) -> Unit {
  c_mem_free(p)
}

///|
#borrow(p)
pub extern "C" fn mem_read_i32(p : RawPtr, off : Int32) -> Int32 = "gmb_mem_read_i32"

///|
#borrow(p)
pub extern "C" fn mem_read_i64(p : RawPtr, off : Int32) -> Int64 = "gmb_mem_read_i64"

///|
#borrow(p)
pub extern "C" fn mem_read_f64(p : RawPtr, off : Int32) -> Double = "gmb_mem_read_f64"

///|
#borrow(p)
pub extern "C" fn mem_read_f32(p : RawPtr, off : Int32) -> Float = "gmb_mem_read_f32"

///|
#borrow(p)
pub extern "C" fn mem_read_ptr(p : RawPtr, off : Int32) -> RawPtr = "gmb_mem_read_ptr"

///|
#borrow(p, v)
pub extern "C" fn mem_write_ptr(p : RawPtr, off : Int32, v : RawPtr) -> Unit = "gmb_mem_write_ptr"

///|
#borrow(p)
pub extern "C" fn mem_write_i32(p : RawPtr, off : Int32, v : Int32) -> Unit = "gmb_mem_write_i32"

///|
#borrow(p)
pub extern "C" fn mem_write_i64(p : RawPtr, off : Int32, v : Int64) -> Unit = "gmb_mem_write_i64"

///|
#borrow(p)
pub extern "C" fn mem_write_f64(p : RawPtr, off : Int32, v : Double) -> Unit = "gmb_mem_write_f64"

///|
#borrow(p)
pub extern "C" fn mem_write_f32(p : RawPtr, off : Int32, v : Float) -> Unit = "gmb_mem_write_f32"

///|
/// ---- Variant -------------------------------------------------------

///|
pub extern "C" fn variant_new_nil() -> RawPtr = "gmb_variant_new_nil"

///|
#borrow(src)
pub extern "C" fn variant_new_copy(src : RawPtr) -> RawPtr = "gmb_variant_new_copy"

///|
#borrow(v)
pub extern "C" fn variant_destroy(v : RawPtr) -> Unit = "gmb_variant_destroy"

///|
#borrow(v)
pub extern "C" fn variant_type(v : RawPtr) -> Int32 = "gmb_variant_get_type"

///|
#borrow(storage)
pub extern "C" fn c_variant_from_storage(
  type_id : Int32,
  storage : RawPtr,
) -> RawPtr = "gmb_variant_from_storage"

///|

///|
/// MoonBit の Array は C 配列として渡せないため、FFI 境界では
/// FixedArray へ詰め替える。
fn ptrs_to_fixed(args : Array[RawPtr]) -> FixedArray[RawPtr] {
  let out : FixedArray[RawPtr] = FixedArray::make(args.length(), RawPtr::null())
  for i, x in args {
    out[i] = x
  }
  out
}

///|
fn i32s_to_fixed(args : Array[Int32]) -> FixedArray[Int32] {
  let out : FixedArray[Int32] = FixedArray::make(args.length(), 0)
  for i, x in args {
    out[i] = x
  }
  out
}

///|
fn strings_to_fixed(args : Array[String]) -> FixedArray[String] {
  let out : FixedArray[String] = FixedArray::make(args.length(), "")
  for i, x in args {
    out[i] = x
  }
  out
}

///|
pub fn variant_from_storage(type_id : Int32, data : FixedArray[Byte]) -> RawPtr {
  c_variant_from_storage(type_id, storage_ptr(data))
}

///|
#borrow(v, out)
pub extern "C" fn c_variant_to_storage(
  v : RawPtr,
  type_id : Int32,
  out : RawPtr,
) -> Unit = "gmb_variant_to_storage"

///|
pub fn variant_to_storage(
  v : RawPtr,
  type_id : Int32,
  out : FixedArray[Byte],
) -> Unit {
  c_variant_to_storage(v, type_id, storage_ptr(out))
}

///|
pub extern "C" fn variant_new_bool(b : Bool) -> RawPtr = "gmb_variant_new_bool"

///|
pub extern "C" fn variant_new_int(x : Int64) -> RawPtr = "gmb_variant_new_int"

///|
pub extern "C" fn variant_new_double(x : Double) -> RawPtr = "gmb_variant_new_double"

///|
#borrow(v)
pub extern "C" fn variant_to_bool(v : RawPtr) -> Bool = "gmb_variant_to_bool"

///|
#borrow(v)
pub extern "C" fn variant_to_int(v : RawPtr) -> Int64 = "gmb_variant_to_int"

///|
#borrow(v)
pub extern "C" fn variant_to_double(v : RawPtr) -> Double = "gmb_variant_to_double"

///|
#borrow(v)
pub extern "C" fn variant_to_object(v : RawPtr) -> RawPtr = "gmb_variant_to_object"

///|
#borrow(v)
pub extern "C" fn variant_to_rid(v : RawPtr) -> Int64 = "gmb_variant_to_rid"

///|
#borrow(o)
pub extern "C" fn variant_new_object(o : RawPtr) -> RawPtr = "gmb_variant_new_object"

///|
pub extern "C" fn variant_new_rid(id : Int64) -> RawPtr = "gmb_variant_new_rid"

///|
#borrow(s)
pub extern "C" fn variant_new_string(s : String) -> RawPtr = "gmb_variant_new_string"

///|
#borrow(s)
pub extern "C" fn variant_new_string_name(s : String) -> RawPtr = "gmb_variant_new_string_name"

///|
#borrow(s)
pub extern "C" fn variant_new_node_path(s : String) -> RawPtr = "gmb_variant_new_node_path"

///|
#borrow(v)
pub extern "C" fn variant_to_moonbit_string(v : RawPtr) -> String = "gmb_variant_to_moonbit_string"

///|
#borrow(v, method_name, args, ret)
pub extern "C" fn c_variant_call(
  v : RawPtr,
  method_name : String,
  args : FixedArray[RawPtr],
  argc : Int32,
  ret : RawPtr,
) -> Int32 = "gmb_variant_call"

///|
/// Variant に対するメソッド呼び出し (汎用経路)。戻り値は CallError の error 種別 (0 = OK)。
pub fn variant_call(
  v : RawPtr,
  method_name : String,
  args : Array[RawPtr],
  ret : RawPtr,
) -> Int32 {
  c_variant_call(v, method_name, ptrs_to_fixed(args), args.length(), ret)
}

///|
#borrow(a, b, ret)
pub extern "C" fn c_variant_evaluate(
  op : Int32,
  a : RawPtr,
  b : RawPtr,
  ret : RawPtr,
) -> Int32 = "gmb_variant_evaluate"

///|
pub fn variant_evaluate(
  op : Int32,
  a : RawPtr,
  b : RawPtr,
  ret : RawPtr,
) -> Bool {
  c_variant_evaluate(op, a, b, ret) != 0
}

///|
#borrow(v, value, valid)
pub extern "C" fn c_variant_set_indexed(
  v : RawPtr,
  index : Int64,
  value : RawPtr,
  valid : Ref[Int32],
) -> Unit = "gmb_variant_set_indexed"

///|
pub fn variant_set_indexed(v : RawPtr, index : Int64, value : RawPtr) -> Bool {
  let valid : Ref[Int32] = Ref(0)
  c_variant_set_indexed(v, index, value, valid)
  valid.val != 0
}

///|
#borrow(v, ret, valid)
pub extern "C" fn c_variant_get_indexed(
  v : RawPtr,
  index : Int64,
  ret : RawPtr,
  valid : Ref[Int32],
) -> Unit = "gmb_variant_get_indexed"

///|
pub fn variant_get_indexed(v : RawPtr, index : Int64, ret : RawPtr) -> Bool {
  let valid : Ref[Int32] = Ref(0)
  c_variant_get_indexed(v, index, ret, valid)
  valid.val != 0
}

///|
#borrow(v, key, value, valid)
pub extern "C" fn c_variant_set_keyed(
  v : RawPtr,
  key : RawPtr,
  value : RawPtr,
  valid : Ref[Int32],
) -> Unit = "gmb_variant_set_keyed"

///|
pub fn variant_set_keyed(v : RawPtr, key : RawPtr, value : RawPtr) -> Bool {
  let valid : Ref[Int32] = Ref(0)
  c_variant_set_keyed(v, key, value, valid)
  valid.val != 0
}

///|
#borrow(v, key, ret, valid)
pub extern "C" fn c_variant_get_keyed(
  v : RawPtr,
  key : RawPtr,
  ret : RawPtr,
  valid : Ref[Int32],
) -> Unit = "gmb_variant_get_keyed"

///|
pub fn variant_get_keyed(v : RawPtr, key : RawPtr, ret : RawPtr) -> Bool {
  let valid : Ref[Int32] = Ref(0)
  c_variant_get_keyed(v, key, ret, valid)
  valid.val != 0
}

///|
#borrow(v, key)
pub extern "C" fn variant_has_key(v : RawPtr, key : RawPtr) -> Bool = "gmb_variant_has_key"

///|
/// Godot の print (utility function) で Variant を出力する。
#borrow(v)
pub extern "C" fn print_variant(v : RawPtr) -> Unit = "gmb_print_variant"

///|
/// ---- builtin 型のストレージ操作 -------------------------------------

///|
#borrow(args, out)
pub extern "C" fn c_builtin_construct(
  type_id : Int32,
  index : Int32,
  args : FixedArray[RawPtr],
  out : RawPtr,
) -> Int32 = "gmb_builtin_construct"

///|
pub fn builtin_construct(
  type_id : Int32,
  index : Int32,
  args : Array[RawPtr],
  out : FixedArray[Byte],
) -> Bool {
  c_builtin_construct(type_id, index, ptrs_to_fixed(args), storage_ptr(out)) !=
  0
}

///|
#borrow(storage)
pub extern "C" fn c_builtin_destroy(type_id : Int32, storage : RawPtr) -> Unit = "gmb_builtin_destroy"

///|
pub fn builtin_destroy(type_id : Int32, storage : FixedArray[Byte]) -> Unit {
  c_builtin_destroy(type_id, storage_ptr(storage))
}

///|
#borrow(src, out)
pub extern "C" fn c_builtin_copy(
  type_id : Int32,
  src : RawPtr,
  out : RawPtr,
) -> Unit = "gmb_builtin_copy"

///|
pub fn builtin_copy(
  type_id : Int32,
  src : FixedArray[Byte],
  out : FixedArray[Byte],
) -> Unit {
  c_builtin_copy(type_id, storage_ptr(src), storage_ptr(out))
}

///|
#borrow(name, self_storage, args, ret)
pub extern "C" fn c_builtin_method_ptrcall(
  type_id : Int32,
  name : String,
  hash : Int64,
  self_storage : RawPtr,
  args : FixedArray[RawPtr],
  ret : RawPtr,
) -> Int32 = "gmb_builtin_method_ptrcall"

///|
pub fn builtin_method_ptrcall(
  type_id : Int32,
  name : String,
  hash : Int64,
  self_storage : FixedArray[Byte],
  args : Array[RawPtr],
  ret : FixedArray[Byte],
) -> Bool {
  c_builtin_method_ptrcall(
    type_id,
    name,
    hash,
    storage_ptr(self_storage),
    ptrs_to_fixed(args),
    storage_ptr(ret),
  ) !=
  0
}

///|
#borrow(a, b, out)
pub extern "C" fn c_builtin_operator(
  op : Int32,
  t1 : Int32,
  t2 : Int32,
  a : RawPtr,
  b : RawPtr,
  out : RawPtr,
) -> Int32 = "gmb_builtin_operator"

///|
pub fn builtin_operator(
  op : Int32,
  t1 : Int32,
  t2 : Int32,
  a : FixedArray[Byte],
  b : FixedArray[Byte],
  out : FixedArray[Byte],
) -> Bool {
  c_builtin_operator(
    op,
    t1,
    t2,
    storage_ptr(a),
    storage_ptr(b),
    storage_ptr(out),
  ) !=
  0
}

///|
/// ---- String / StringName / NodePath ストレージ ------------------------

///|
#borrow(s, out)
pub extern "C" fn c_string_new(s : String, out : RawPtr) -> Unit = "gmb_string_new"

///|
pub fn string_new(s : String, out : FixedArray[Byte]) -> Unit {
  c_string_new(s, storage_ptr(out))
}

///|
#borrow(s, out)
pub extern "C" fn string_new_into(s : String, out : RawPtr) -> Unit = "gmb_string_new"

///|
#borrow(storage)
pub extern "C" fn c_string_to_moonbit(storage : RawPtr) -> String = "gmb_string_to_moonbit"

///|
pub fn string_to_moonbit(storage : FixedArray[Byte]) -> String {
  c_string_to_moonbit(storage_ptr(storage))
}

///|
#borrow(s, out)
pub extern "C" fn c_string_name_new(s : String, out : RawPtr) -> Unit = "gmb_string_name_new"

///|
pub fn string_name_new(s : String, out : FixedArray[Byte]) -> Unit {
  c_string_name_new(s, storage_ptr(out))
}

///|
#borrow(storage)
pub extern "C" fn c_string_name_to_moonbit(storage : RawPtr) -> String = "gmb_string_name_to_moonbit"

///|
pub fn string_name_to_moonbit(storage : FixedArray[Byte]) -> String {
  c_string_name_to_moonbit(storage_ptr(storage))
}

///|
#borrow(s, out)
pub extern "C" fn c_node_path_new(s : String, out : RawPtr) -> Unit = "gmb_node_path_new"

///|
pub fn node_path_new(s : String, out : FixedArray[Byte]) -> Unit {
  c_node_path_new(s, storage_ptr(out))
}

///|
#borrow(storage)
pub extern "C" fn c_node_path_to_moonbit(storage : RawPtr) -> String = "gmb_node_path_to_moonbit"

///|
pub fn node_path_to_moonbit(storage : FixedArray[Byte]) -> String {
  c_node_path_to_moonbit(storage_ptr(storage))
}

///|
/// ---- Object / メソッドバインド ---------------------------------------

///|
#borrow(class_name, method_name)
pub extern "C" fn get_method_bind(
  class_name : String,
  method_name : String,
  hash : Int64,
) -> RawPtr = "gmb_get_method_bind"

///|
#borrow(bind, obj, args, ret)
pub extern "C" fn c_method_bind_call(
  bind : RawPtr,
  obj : RawPtr,
  args : FixedArray[RawPtr],
  argc : Int32,
  ret : RawPtr,
) -> Int32 = "gmb_method_bind_call"

///|
pub fn method_bind_call(
  bind : RawPtr,
  obj : RawPtr,
  args : Array[RawPtr],
  ret : RawPtr,
) -> Int32 {
  c_method_bind_call(bind, obj, ptrs_to_fixed(args), args.length(), ret)
}

///|
#borrow(bind, obj, args, ret)
pub extern "C" fn c_method_bind_ptrcall(
  bind : RawPtr,
  obj : RawPtr,
  args : FixedArray[RawPtr],
  ret : RawPtr,
) -> Unit = "gmb_method_bind_ptrcall"

///|
pub fn method_bind_ptrcall(
  bind : RawPtr,
  obj : RawPtr,
  args : Array[RawPtr],
  ret : FixedArray[Byte],
) -> Unit {
  c_method_bind_ptrcall(bind, obj, ptrs_to_fixed(args), storage_ptr(ret))
}

///|
#borrow(class_name)
pub extern "C" fn classdb_construct_object(class_name : String) -> RawPtr = "gmb_classdb_construct_object"

///|
#borrow(obj, class_name)
pub extern "C" fn object_set_instance(
  obj : RawPtr,
  class_name : String,
  token : Int64,
) -> Unit = "gmb_object_set_instance"

///|
#borrow(obj)
pub extern "C" fn object_get_instance_id(obj : RawPtr) -> Int64 = "gmb_object_get_instance_id"

///|
#borrow(obj)
pub extern "C" fn object_destroy(obj : RawPtr) -> Unit = "gmb_object_destroy"

///|
#borrow(name)
pub extern "C" fn global_get_singleton(name : String) -> RawPtr = "gmb_global_get_singleton"

///|
#borrow(obj)
pub extern "C" fn ref_init(obj : RawPtr) -> Bool = "gmb_ref_init"

///|
#borrow(obj)
pub extern "C" fn ref_inc(obj : RawPtr) -> Bool = "gmb_ref_inc"

///|
#borrow(obj)
pub extern "C" fn ref_dec(obj : RawPtr) -> Bool = "gmb_ref_dec"

///|
#borrow(name, args, ret)
pub extern "C" fn c_call_utility(
  name : String,
  hash : Int64,
  args : FixedArray[RawPtr],
  ret : RawPtr,
) -> Int32 = "gmb_call_utility"

///|
pub fn call_utility(
  name : String,
  hash : Int64,
  args : Array[RawPtr],
  ret : FixedArray[Byte],
) -> Bool {
  c_call_utility(name, hash, ptrs_to_fixed(args), storage_ptr(ret)) != 0
}

///|
/// ---- Callable / Signal ------------------------------------------------

///|
#borrow(obj, method_name, out)
pub extern "C" fn c_callable_from_object_method(
  obj : RawPtr,
  method_name : String,
  out : RawPtr,
) -> Unit = "gmb_callable_from_object_method"

///|
pub fn callable_from_object_method(
  obj : RawPtr,
  method_name : String,
  out : FixedArray[Byte],
) -> Unit {
  c_callable_from_object_method(obj, method_name, storage_ptr(out))
}

///|
#borrow(obj, name, out)
pub extern "C" fn c_signal_from_object(
  obj : RawPtr,
  name : String,
  out : RawPtr,
) -> Unit = "gmb_signal_from_object"

///|
pub fn signal_from_object(
  obj : RawPtr,
  name : String,
  out : FixedArray[Byte],
) -> Unit {
  c_signal_from_object(obj, name, storage_ptr(out))
}

///|
#borrow(storage, args, ret)
pub extern "C" fn c_callable_call(
  storage : RawPtr,
  args : FixedArray[RawPtr],
  argc : Int32,
  ret : RawPtr,
) -> Int32 = "gmb_callable_call"

///|
pub fn callable_call(
  storage : FixedArray[Byte],
  args : Array[RawPtr],
  ret : RawPtr,
) -> Int32 {
  c_callable_call(storage_ptr(storage), ptrs_to_fixed(args), args.length(), ret)
}

///|
#borrow(out)
pub extern "C" fn c_callable_custom_new(fn_id : Int64, out : RawPtr) -> Unit = "gmb_callable_custom_new"

///|
pub fn callable_custom_new(fn_id : Int64, out : FixedArray[Byte]) -> Unit {
  c_callable_custom_new(fn_id, storage_ptr(out))
}

///|
/// ---- クラス登録 (Phase 2) とディスパッチ補助 ----------------------------

///|
#borrow(name, parent)
pub extern "C" fn register_class(
  class_id : Int64,
  name : String,
  parent : String,
) -> Bool = "gmb_register_class"

///|
#borrow(name)
pub extern "C" fn register_virtual(
  class_id : Int64,
  vindex : Int32,
  name : String,
) -> Bool = "gmb_register_virtual"

///|
#borrow(name)
pub extern "C" fn unregister_class(name : String) -> Unit = "gmb_unregister_class"

///|
#borrow(name, arg_types, arg_names)
pub extern "C" fn c_register_class_method(
  class_id : Int64,
  method_index : Int64,
  name : String,
  return_type : Int32,
  arg_types : FixedArray[Int32],
  arg_names : FixedArray[String],
  flags : Int32,
) -> Bool = "gmb_register_class_method"

///|
pub fn register_class_method(
  class_id : Int64,
  method_index : Int64,
  name : String,
  return_type : Int32,
  arg_types : Array[Int32],
  arg_names : Array[String],
  flags : Int32,
) -> Bool {
  c_register_class_method(
    class_id,
    method_index,
    name,
    return_type,
    i32s_to_fixed(arg_types),
    strings_to_fixed(arg_names),
    flags,
  )
}

///|
#borrow(name, hint_string, setter, getter)
pub extern "C" fn register_class_property(
  class_id : Int64,
  name : String,
  type_id : Int32,
  hint : Int32,
  hint_string : String,
  usage : Int32,
  setter : String,
  getter : String,
) -> Bool = "gmb_register_class_property"

///|
#borrow(name, arg_types, arg_names)
pub extern "C" fn c_register_class_signal(
  class_id : Int64,
  name : String,
  arg_types : FixedArray[Int32],
  arg_names : FixedArray[String],
) -> Bool = "gmb_register_class_signal"

///|
pub fn register_class_signal(
  class_id : Int64,
  name : String,
  arg_types : Array[Int32],
  arg_names : Array[String],
) -> Bool {
  c_register_class_signal(
    class_id,
    name,
    i32s_to_fixed(arg_types),
    strings_to_fixed(arg_names),
  )
}

///|
#borrow(args)
pub extern "C" fn dispatch_args_variant(args : RawPtr, i : Int32) -> RawPtr = "gmb_dispatch_args_variant"

///|
#borrow(args)
pub extern "C" fn dispatch_args_storage(args : RawPtr, i : Int32) -> RawPtr = "gmb_dispatch_args_storage"

///|
#borrow(error)
pub extern "C" fn dispatch_set_error(
  error : RawPtr,
  error_type : Int32,
  argument : Int32,
  expected : Int32,
) -> Unit = "gmb_dispatch_set_error"

///|
#borrow(ret, value)
pub extern "C" fn dispatch_copy_variant(ret : RawPtr, value : RawPtr) -> Unit = "gmb_dispatch_copy_variant"

///|
/// Packed 配列の要素ストレージへのポインタを得る。
#borrow(storage)
pub extern "C" fn packed_index_ptr(
  type_id : Int32,
  storage : RawPtr,
  index : Int64,
) -> RawPtr = "gmb_packed_index_ptr"

///|
pub fn packed_index(
  type_id : Int32,
  storage : FixedArray[Byte],
  index : Int64,
) -> RawPtr {
  packed_index_ptr(type_id, storage_ptr(storage), index)
}

///|
/// 既存の String ストレージ (生ポインタ) へ MoonBit 文字列を書き込む。
#borrow(out, s)
pub extern "C" fn dispatch_write_string(out : RawPtr, s : String) -> Unit = "gmb_dispatch_write_string"
