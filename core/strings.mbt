///|
/// Godot String のストレージ所有ラッパー。
pub struct GString {
  data : FixedArray[Byte]
}

///|
pub fn GString::new(value : String) -> GString {
  let data : FixedArray[Byte] = FixedArray::make(8, 0)
  @raw.string_new(value, data)
  { data, }
}

///|
/// ストレージの所有権を引き取る。
pub fn GString::from_storage(data : FixedArray[Byte]) -> GString {
  { data, }
}

///|
pub fn GString::storage(self : GString) -> FixedArray[Byte] {
  self.data
}

///|
pub fn GString::to_moonbit(self : GString) -> String {
  @raw.string_to_moonbit(self.data)
}

///|
pub fn GString::clone(self : GString) -> GString {
  let data : FixedArray[Byte] = FixedArray::make(8, 0)
  @raw.builtin_copy(VARIANT_TYPE_STRING, self.data, data)
  { data, }
}

///|
pub fn GString::dispose(self : GString) -> Unit {
  @raw.builtin_destroy(VARIANT_TYPE_STRING, self.data)
}

///|
pub fn GString::length(self : GString) -> Int64 {
  let v = Variant::from_gstring(self.clone())
  let r = v.call("length", [])
  let n = r.to_int()
  r.dispose()
  v.dispose()
  n
}

///|
/// Godot StringName のストレージ所有ラッパー。
pub struct StringName {
  data : FixedArray[Byte]
}

///|
pub fn StringName::new(value : String) -> StringName {
  let data : FixedArray[Byte] = FixedArray::make(8, 0)
  @raw.string_name_new(value, data)
  { data, }
}

///|
pub fn StringName::from_storage(data : FixedArray[Byte]) -> StringName {
  { data, }
}

///|
pub fn StringName::storage(self : StringName) -> FixedArray[Byte] {
  self.data
}

///|
pub fn StringName::to_moonbit(self : StringName) -> String {
  @raw.string_name_to_moonbit(self.data)
}

///|
pub fn StringName::clone(self : StringName) -> StringName {
  let data : FixedArray[Byte] = FixedArray::make(8, 0)
  @raw.builtin_copy(VARIANT_TYPE_STRING_NAME, self.data, data)
  { data, }
}

///|
pub fn StringName::dispose(self : StringName) -> Unit {
  @raw.builtin_destroy(VARIANT_TYPE_STRING_NAME, self.data)
}

///|
/// Godot NodePath のストレージ所有ラッパー。
pub struct NodePath {
  data : FixedArray[Byte]
}

///|
pub fn NodePath::new(value : String) -> NodePath {
  let data : FixedArray[Byte] = FixedArray::make(8, 0)
  @raw.node_path_new(value, data)
  { data, }
}

///|
pub fn NodePath::from_storage(data : FixedArray[Byte]) -> NodePath {
  { data, }
}

///|
pub fn NodePath::storage(self : NodePath) -> FixedArray[Byte] {
  self.data
}

///|
pub fn NodePath::to_moonbit(self : NodePath) -> String {
  @raw.node_path_to_moonbit(self.data)
}

///|
pub fn NodePath::clone(self : NodePath) -> NodePath {
  let data : FixedArray[Byte] = FixedArray::make(8, 0)
  @raw.builtin_copy(VARIANT_TYPE_NODE_PATH, self.data, data)
  { data, }
}

///|
pub fn NodePath::dispose(self : NodePath) -> Unit {
  @raw.builtin_destroy(VARIANT_TYPE_NODE_PATH, self.data)
}

///|
/// RID (Resource ID)。実体は符号付き 64bit 値。
pub struct RID {
  id : Int64
}

///|
pub fn RID::new(id : Int64) -> RID {
  { id, }
}

///|
pub fn RID::storage(self : RID) -> FixedArray[Byte] {
  encode_int64_storage(self.id)
}

///|
pub fn RID::from_storage(data : FixedArray[Byte]) -> RID {
  { id: decode_int64_storage(data), }
}

///|
pub fn RID::dispose(self : RID) -> Unit {
  ignore(self)
}

///|
pub fn RID::is_valid(self : RID) -> Bool {
  self.id != 0
}

///|
/// 生成コード用の汎用ストレージ値。手書き型が無い builtin 型を保持する。
pub struct StorageValue {
  type_id : Int32
  data : FixedArray[Byte]
}

///|
pub fn StorageValue::new(type_id : Int32) -> StorageValue {
  { type_id, data: FixedArray::make(@raw.type_storage_size(type_id), 0), }
}

///|
pub fn StorageValue::from_storage(
  type_id : Int32,
  data : FixedArray[Byte],
) -> StorageValue {
  { type_id, data, }
}

///|
pub fn StorageValue::storage(self : StorageValue) -> FixedArray[Byte] {
  self.data
}

///|
pub fn StorageValue::get_type_id(self : StorageValue) -> Int32 {
  self.type_id
}

///|
pub fn StorageValue::dispose(self : StorageValue) -> Unit {
  @raw.builtin_destroy(self.type_id, self.data)
}

///|
pub fn StorageValue::to_variant(self : StorageValue) -> Variant {
  Variant::from_storage(type_id=self.type_id, self.data)
}

///|
pub fn StorageValue::from_variant(type_id : Int32, v : Variant) -> StorageValue {
  { type_id, data: v.to_storage(type_id~), }
}
