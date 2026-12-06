///|
/// Godot Array のストレージ所有ラッパー。要素アクセスは Variant 経由。
pub struct GArray {
  data : FixedArray[Byte]
}

///|
pub fn GArray::new() -> GArray {
  let data : FixedArray[Byte] = FixedArray::make(8, 0)
  let _ok = @raw.builtin_construct(VARIANT_TYPE_ARRAY, 0, [], data)
  { data, }
}

///|
pub fn GArray::from_storage(data : FixedArray[Byte]) -> GArray {
  { data, }
}

///|
pub fn GArray::storage(self : GArray) -> FixedArray[Byte] {
  self.data
}

///|
pub fn GArray::clone(self : GArray) -> GArray {
  let data : FixedArray[Byte] = FixedArray::make(8, 0)
  @raw.builtin_copy(VARIANT_TYPE_ARRAY, self.data, data)
  { data, }
}

///|
pub fn GArray::dispose(self : GArray) -> Unit {
  @raw.builtin_destroy(VARIANT_TYPE_ARRAY, self.data)
}

///|
fn GArray::as_variant(self : GArray) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_ARRAY, self.data)
}

///|
pub fn GArray::size(self : GArray) -> Int64 {
  let v = self.as_variant()
  let r = v.call("size", [])
  let n = r.to_int()
  r.dispose()
  v.dispose()
  n
}

///|
pub fn GArray::is_empty(self : GArray) -> Bool {
  self.size() == 0
}

///|
pub fn GArray::get_at(self : GArray, index : Int64) -> Variant {
  let v = self.as_variant()
  let a = Variant::from_int(index)
  let r = v.call("get", [a])
  a.dispose()
  v.dispose()
  r
}

///|
pub fn GArray::set_at(self : GArray, index : Int64, value : Variant) -> Unit {
  let v = self.as_variant()
  let a = Variant::from_int(index)
  let r = v.call("set", [a, value])
  r.dispose()
  a.dispose()
  v.dispose()
}

///|
pub fn GArray::push_back(self : GArray, value : Variant) -> Unit {
  let v = self.as_variant()
  let r = v.call("push_back", [value])
  r.dispose()
  v.dispose()
}

///|
pub fn GArray::append(self : GArray, value : Variant) -> Unit {
  self.push_back(value)
}

///|
pub fn GArray::clear(self : GArray) -> Unit {
  let v = self.as_variant()
  let r = v.call("clear", [])
  r.dispose()
  v.dispose()
}

///|
pub fn GArray::has(self : GArray, value : Variant) -> Bool {
  let v = self.as_variant()
  let r = v.call("has", [value])
  let b = r.to_bool()
  r.dispose()
  v.dispose()
  b
}

///|
pub fn GArray::from_variants(values : Array[Variant]) -> GArray {
  let arr = GArray::new()
  for v in values {
    arr.push_back(v)
  }
  arr
}

///|
/// Godot Dictionary のストレージ所有ラッパー。
pub struct Dictionary {
  data : FixedArray[Byte]
}

///|
pub fn Dictionary::new() -> Dictionary {
  let data : FixedArray[Byte] = FixedArray::make(8, 0)
  let _ok = @raw.builtin_construct(VARIANT_TYPE_DICTIONARY, 0, [], data)
  { data, }
}

///|
pub fn Dictionary::from_storage(data : FixedArray[Byte]) -> Dictionary {
  { data, }
}

///|
pub fn Dictionary::storage(self : Dictionary) -> FixedArray[Byte] {
  self.data
}

///|
pub fn Dictionary::clone(self : Dictionary) -> Dictionary {
  let data : FixedArray[Byte] = FixedArray::make(8, 0)
  @raw.builtin_copy(VARIANT_TYPE_DICTIONARY, self.data, data)
  { data, }
}

///|
pub fn Dictionary::dispose(self : Dictionary) -> Unit {
  @raw.builtin_destroy(VARIANT_TYPE_DICTIONARY, self.data)
}

///|
fn Dictionary::as_variant(self : Dictionary) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_DICTIONARY, self.data)
}

///|
pub fn Dictionary::size(self : Dictionary) -> Int64 {
  let v = self.as_variant()
  let r = v.call("size", [])
  let n = r.to_int()
  r.dispose()
  v.dispose()
  n
}

///|
pub fn Dictionary::get(self : Dictionary, key : Variant) -> Variant {
  let v = self.as_variant()
  let r = v.call("get", [key, Variant::nil()])
  v.dispose()
  r
}

///|
pub fn Dictionary::set(
  self : Dictionary,
  key : Variant,
  value : Variant,
) -> Unit {
  let v = self.as_variant()
  let r = v.call("set", [key, value])
  r.dispose()
  v.dispose()
}

///|
pub fn Dictionary::has(self : Dictionary, key : Variant) -> Bool {
  let v = self.as_variant()
  let r = v.call("has", [key])
  let b = r.to_bool()
  r.dispose()
  v.dispose()
  b
}

///|
pub fn Dictionary::erase(self : Dictionary, key : Variant) -> Unit {
  let v = self.as_variant()
  let r = v.call("erase", [key])
  r.dispose()
  v.dispose()
}

///|
pub fn Dictionary::clear(self : Dictionary) -> Unit {
  let v = self.as_variant()
  let r = v.call("clear", [])
  r.dispose()
  v.dispose()
}

///|
pub fn Dictionary::keys(self : Dictionary) -> GArray {
  let v = self.as_variant()
  let r = v.call("keys", [])
  let arr = r.to_array()
  r.dispose()
  v.dispose()
  arr
}

///|
/// 型付き配列 (Typed Array) の要素型情報。Godot の Array が保持する
/// (builtin 型 ID, クラス名, script) の組をそのまま保持する。
/// builtin 型 ID が 0 (NIL) のものは無型を表す。
pub struct TypedArrayInfo {
  builtin_type : Int32
  class_name : StringName
  script : Variant
}

///|
/// builtin 型だけで型付けする情報 (クラス名・script なし)。
pub fn TypedArrayInfo::for_builtin(builtin_type : Int32) -> TypedArrayInfo {
  {
    builtin_type,
    class_name: StringName::from_storage(FixedArray::make(8, 0)),
    script: Variant::borrowed(@raw.null_ptr()),
  }
}

///|
/// クラス名で型付けする情報 (builtin 型は OBJECT になる)。
pub fn TypedArrayInfo::for_class(class_name : StringName) -> TypedArrayInfo {
  {
    builtin_type: VARIANT_TYPE_OBJECT,
    class_name,
    script: Variant::borrowed(@raw.null_ptr()),
  }
}

///|
/// 無型を表す情報。
pub fn TypedArrayInfo::untyped() -> TypedArrayInfo {
  TypedArrayInfo::for_builtin(VARIANT_TYPE_NIL)
}

///|
/// 型付きかどうか。
pub fn TypedArrayInfo::is_typed(self : TypedArrayInfo) -> Bool {
  self.builtin_type != VARIANT_TYPE_NIL
}

///|
/// 保持する script Variant とクラス名ストレージを破棄する。
pub fn TypedArrayInfo::dispose(self : TypedArrayInfo) -> Unit {
  self.script.dispose()
  self.class_name.dispose()
}

///|
/// 配列が型付きかどうかを Godot へ問い合わせる。
pub fn GArray::is_typed(self : GArray) -> Bool {
  let v = self.as_variant()
  let r = v.call("is_typed", [])
  let b = r.to_bool()
  r.dispose()
  v.dispose()
  b
}

///|
/// 配列の要素型情報を Godot から読み取る。無型配列では
/// `TypedArrayInfo::untyped()` 相当 (builtin 型 NIL) が返る。
pub fn GArray::typed_info(self : GArray) -> TypedArrayInfo {
  let v = self.as_variant()
  let rb = v.call("get_typed_builtin", [])
  let builtin_type : Int32 = rb.to_int().to_int()
  rb.dispose()
  let rc = v.call("get_typed_class_name", [])
  let class_name = rc.to_string_name()
  rc.dispose()
  let rs = v.call("get_typed_script", [])
  v.dispose()
  { builtin_type, class_name, script: rs, }
}

///|
/// 要素型を指定して空の型付き配列を作る。型情報は
/// `array_set_typed` インターフェースで Godot 側へ設定する。
pub fn GArray::new_typed(info : TypedArrayInfo) -> GArray {
  let arr = GArray::new()
  // array_set_typed は script 引数を常に参照するため、script が無い
  // 場合は NULL ではなく nil Variant へのポインタを渡す。
  let nil_script = Variant::nil()
  let script_ptr = if info.script.is_null() {
    nil_script.raw_ptr()
  } else {
    info.script.raw_ptr()
  }
  @raw.gen_array_set_typed(
    @raw.storage_ptr(arr.data),
    info.builtin_type,
    @raw.storage_ptr(info.class_name.storage()),
    script_ptr,
  )
  nil_script.dispose()
  arr
}

///|
/// builtin 型で型付けした空配列を作る。
pub fn GArray::new_typed_builtin(builtin_type : Int32) -> GArray {
  let info = TypedArrayInfo::for_builtin(builtin_type)
  let arr = GArray::new_typed(info)
  info.dispose()
  arr
}

///|
/// クラス名で型付けした空配列を作る (要素はそのクラスのオブジェクト)。
pub fn GArray::new_typed_class(class_name : String) -> GArray {
  let info = TypedArrayInfo::for_class(StringName::new(class_name))
  let arr = GArray::new_typed(info)
  info.dispose()
  arr
}
