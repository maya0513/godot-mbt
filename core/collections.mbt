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
