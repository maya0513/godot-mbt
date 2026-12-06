///|
/// Packed 配列群。要素アクセスは GDExtension の operator_index 経由で
/// 要素ストレージへ直接触る。サイズ変更等は Variant 経由で行う。
fn packed_size(type_id : Int32, data : FixedArray[Byte]) -> Int64 {
  let v = Variant::from_storage(type_id~, data)
  let r = v.call("size", [])
  let n = r.to_int()
  r.dispose()
  v.dispose()
  n
}

///|
fn packed_resize(
  type_id : Int32,
  data : FixedArray[Byte],
  size : Int64,
) -> Unit {
  let v = Variant::from_storage(type_id~, data)
  let a = Variant::from_int(size)
  let r = v.call("resize", [a])
  r.dispose()
  a.dispose()
  v.dispose()
}

///|
fn packed_push_variant(
  type_id : Int32,
  data : FixedArray[Byte],
  value : Variant,
) -> Unit {
  let v = Variant::from_storage(type_id~, data)
  let r = v.call("push_back", [value])
  r.dispose()
  v.dispose()
}

///|
pub struct PackedByteArray {
  data : FixedArray[Byte]
}

///|
pub fn PackedByteArray::new() -> PackedByteArray {
  let data : FixedArray[Byte] = FixedArray::make(8, 0)
  let _ok = @raw.builtin_construct(VARIANT_TYPE_PACKED_BYTE_ARRAY, 0, [], data)
  { data, }
}

///|
pub fn PackedByteArray::from_bytes(bytes : Bytes) -> PackedByteArray {
  let arr = PackedByteArray::new()
  arr.resize(bytes.length().to_int64())
  for i in 0..<bytes.length() {
    arr.set(i.to_int64(), bytes[i])
  }
  arr
}

///|
pub fn PackedByteArray::from_storage(
  data : FixedArray[Byte],
) -> PackedByteArray {
  { data, }
}

///|
pub fn PackedByteArray::storage(self : PackedByteArray) -> FixedArray[Byte] {
  self.data
}

///|
pub fn PackedByteArray::dispose(self : PackedByteArray) -> Unit {
  @raw.builtin_destroy(VARIANT_TYPE_PACKED_BYTE_ARRAY, self.data)
}

///|
pub fn PackedByteArray::size(self : PackedByteArray) -> Int64 {
  packed_size(VARIANT_TYPE_PACKED_BYTE_ARRAY, self.data)
}

///|
pub fn PackedByteArray::resize(self : PackedByteArray, size : Int64) -> Unit {
  packed_resize(VARIANT_TYPE_PACKED_BYTE_ARRAY, self.data, size)
}

///|
pub fn PackedByteArray::get(self : PackedByteArray, index : Int64) -> Byte {
  let p = @raw.packed_index(VARIANT_TYPE_PACKED_BYTE_ARRAY, self.data, index)
  @raw.mem_read_i32(p, 0).to_byte()
}

///|
pub fn PackedByteArray::set(
  self : PackedByteArray,
  index : Int64,
  value : Byte,
) -> Unit {
  let p = @raw.packed_index(VARIANT_TYPE_PACKED_BYTE_ARRAY, self.data, index)
  @raw.mem_write_i32(p, 0, value.to_int())
}

///|
pub fn PackedByteArray::push_back(self : PackedByteArray, value : Byte) -> Unit {
  let v = Variant::from_int(value.to_int64())
  packed_push_variant(VARIANT_TYPE_PACKED_BYTE_ARRAY, self.data, v)
  v.dispose()
}

///|
pub fn PackedByteArray::to_array(self : PackedByteArray) -> Array[Byte] {
  let out : Array[Byte] = []
  for i in 0..<self.size().to_int() {
    out.push(self.get(i.to_int64()))
  }
  out
}

///|
pub struct PackedInt32Array {
  data : FixedArray[Byte]
}

///|
pub fn PackedInt32Array::new() -> PackedInt32Array {
  let data : FixedArray[Byte] = FixedArray::make(8, 0)
  let _ok = @raw.builtin_construct(VARIANT_TYPE_PACKED_INT32_ARRAY, 0, [], data)
  { data, }
}

///|
pub fn PackedInt32Array::from_storage(
  data : FixedArray[Byte],
) -> PackedInt32Array {
  { data, }
}

///|
pub fn PackedInt32Array::storage(self : PackedInt32Array) -> FixedArray[Byte] {
  self.data
}

///|
pub fn PackedInt32Array::dispose(self : PackedInt32Array) -> Unit {
  @raw.builtin_destroy(VARIANT_TYPE_PACKED_INT32_ARRAY, self.data)
}

///|
pub fn PackedInt32Array::size(self : PackedInt32Array) -> Int64 {
  packed_size(VARIANT_TYPE_PACKED_INT32_ARRAY, self.data)
}

///|
pub fn PackedInt32Array::resize(self : PackedInt32Array, size : Int64) -> Unit {
  packed_resize(VARIANT_TYPE_PACKED_INT32_ARRAY, self.data, size)
}

///|
pub fn PackedInt32Array::get(self : PackedInt32Array, index : Int64) -> Int32 {
  let p = @raw.packed_index(VARIANT_TYPE_PACKED_INT32_ARRAY, self.data, index)
  @raw.mem_read_i32(p, 0)
}

///|
pub fn PackedInt32Array::set(
  self : PackedInt32Array,
  index : Int64,
  value : Int32,
) -> Unit {
  let p = @raw.packed_index(VARIANT_TYPE_PACKED_INT32_ARRAY, self.data, index)
  @raw.mem_write_i32(p, 0, value)
}

///|
pub fn PackedInt32Array::push_back(
  self : PackedInt32Array,
  value : Int32,
) -> Unit {
  let v = Variant::from_int(value.to_int64())
  packed_push_variant(VARIANT_TYPE_PACKED_INT32_ARRAY, self.data, v)
  v.dispose()
}

///|
pub fn PackedInt32Array::to_array(self : PackedInt32Array) -> Array[Int32] {
  let out : Array[Int32] = []
  for i in 0..<self.size().to_int() {
    out.push(self.get(i.to_int64()))
  }
  out
}

///|
pub struct PackedInt64Array {
  data : FixedArray[Byte]
}

///|
pub fn PackedInt64Array::new() -> PackedInt64Array {
  let data : FixedArray[Byte] = FixedArray::make(8, 0)
  let _ok = @raw.builtin_construct(VARIANT_TYPE_PACKED_INT64_ARRAY, 0, [], data)
  { data, }
}

///|
pub fn PackedInt64Array::from_storage(
  data : FixedArray[Byte],
) -> PackedInt64Array {
  { data, }
}

///|
pub fn PackedInt64Array::storage(self : PackedInt64Array) -> FixedArray[Byte] {
  self.data
}

///|
pub fn PackedInt64Array::dispose(self : PackedInt64Array) -> Unit {
  @raw.builtin_destroy(VARIANT_TYPE_PACKED_INT64_ARRAY, self.data)
}

///|
pub fn PackedInt64Array::size(self : PackedInt64Array) -> Int64 {
  packed_size(VARIANT_TYPE_PACKED_INT64_ARRAY, self.data)
}

///|
pub fn PackedInt64Array::resize(self : PackedInt64Array, size : Int64) -> Unit {
  packed_resize(VARIANT_TYPE_PACKED_INT64_ARRAY, self.data, size)
}

///|
pub fn PackedInt64Array::get(self : PackedInt64Array, index : Int64) -> Int64 {
  let p = @raw.packed_index(VARIANT_TYPE_PACKED_INT64_ARRAY, self.data, index)
  @raw.mem_read_i64(p, 0)
}

///|
pub fn PackedInt64Array::set(
  self : PackedInt64Array,
  index : Int64,
  value : Int64,
) -> Unit {
  let p = @raw.packed_index(VARIANT_TYPE_PACKED_INT64_ARRAY, self.data, index)
  @raw.mem_write_i64(p, 0, value)
}

///|
pub fn PackedInt64Array::push_back(
  self : PackedInt64Array,
  value : Int64,
) -> Unit {
  let v = Variant::from_int(value)
  packed_push_variant(VARIANT_TYPE_PACKED_INT64_ARRAY, self.data, v)
  v.dispose()
}

///|
pub fn PackedInt64Array::to_array(self : PackedInt64Array) -> Array[Int64] {
  let out : Array[Int64] = []
  for i in 0..<self.size().to_int() {
    out.push(self.get(i.to_int64()))
  }
  out
}

///|
pub struct PackedFloat32Array {
  data : FixedArray[Byte]
}

///|
pub fn PackedFloat32Array::new() -> PackedFloat32Array {
  let data : FixedArray[Byte] = FixedArray::make(8, 0)
  let _ok = @raw.builtin_construct(
    VARIANT_TYPE_PACKED_FLOAT32_ARRAY,
    0,
    [],
    data,
  )
  { data, }
}

///|
pub fn PackedFloat32Array::from_storage(
  data : FixedArray[Byte],
) -> PackedFloat32Array {
  { data, }
}

///|
pub fn PackedFloat32Array::storage(
  self : PackedFloat32Array,
) -> FixedArray[Byte] {
  self.data
}

///|
pub fn PackedFloat32Array::dispose(self : PackedFloat32Array) -> Unit {
  @raw.builtin_destroy(VARIANT_TYPE_PACKED_FLOAT32_ARRAY, self.data)
}

///|
pub fn PackedFloat32Array::size(self : PackedFloat32Array) -> Int64 {
  packed_size(VARIANT_TYPE_PACKED_FLOAT32_ARRAY, self.data)
}

///|
pub fn PackedFloat32Array::resize(
  self : PackedFloat32Array,
  size : Int64,
) -> Unit {
  packed_resize(VARIANT_TYPE_PACKED_FLOAT32_ARRAY, self.data, size)
}

///|
pub fn PackedFloat32Array::get(
  self : PackedFloat32Array,
  index : Int64,
) -> Double {
  let p = @raw.packed_index(VARIANT_TYPE_PACKED_FLOAT32_ARRAY, self.data, index)
  @raw.mem_read_f32(p, 0).to_double()
}

///|
pub fn PackedFloat32Array::set(
  self : PackedFloat32Array,
  index : Int64,
  value : Double,
) -> Unit {
  let p = @raw.packed_index(VARIANT_TYPE_PACKED_FLOAT32_ARRAY, self.data, index)
  @raw.mem_write_f32(p, 0, Float::from_double(value))
}

///|
pub fn PackedFloat32Array::push_back(
  self : PackedFloat32Array,
  value : Double,
) -> Unit {
  let v = Variant::from_double(value)
  packed_push_variant(VARIANT_TYPE_PACKED_FLOAT32_ARRAY, self.data, v)
  v.dispose()
}

///|
pub struct PackedFloat64Array {
  data : FixedArray[Byte]
}

///|
pub fn PackedFloat64Array::new() -> PackedFloat64Array {
  let data : FixedArray[Byte] = FixedArray::make(8, 0)
  let _ok = @raw.builtin_construct(
    VARIANT_TYPE_PACKED_FLOAT64_ARRAY,
    0,
    [],
    data,
  )
  { data, }
}

///|
pub fn PackedFloat64Array::from_storage(
  data : FixedArray[Byte],
) -> PackedFloat64Array {
  { data, }
}

///|
pub fn PackedFloat64Array::storage(
  self : PackedFloat64Array,
) -> FixedArray[Byte] {
  self.data
}

///|
pub fn PackedFloat64Array::dispose(self : PackedFloat64Array) -> Unit {
  @raw.builtin_destroy(VARIANT_TYPE_PACKED_FLOAT64_ARRAY, self.data)
}

///|
pub fn PackedFloat64Array::size(self : PackedFloat64Array) -> Int64 {
  packed_size(VARIANT_TYPE_PACKED_FLOAT64_ARRAY, self.data)
}

///|
pub fn PackedFloat64Array::resize(
  self : PackedFloat64Array,
  size : Int64,
) -> Unit {
  packed_resize(VARIANT_TYPE_PACKED_FLOAT64_ARRAY, self.data, size)
}

///|
pub fn PackedFloat64Array::get(
  self : PackedFloat64Array,
  index : Int64,
) -> Double {
  let p = @raw.packed_index(VARIANT_TYPE_PACKED_FLOAT64_ARRAY, self.data, index)
  @raw.mem_read_f64(p, 0)
}

///|
pub fn PackedFloat64Array::set(
  self : PackedFloat64Array,
  index : Int64,
  value : Double,
) -> Unit {
  let p = @raw.packed_index(VARIANT_TYPE_PACKED_FLOAT64_ARRAY, self.data, index)
  @raw.mem_write_f64(p, 0, value)
}

///|
pub fn PackedFloat64Array::push_back(
  self : PackedFloat64Array,
  value : Double,
) -> Unit {
  let v = Variant::from_double(value)
  packed_push_variant(VARIANT_TYPE_PACKED_FLOAT64_ARRAY, self.data, v)
  v.dispose()
}

///|
pub struct PackedStringArray {
  data : FixedArray[Byte]
}

///|
pub fn PackedStringArray::new() -> PackedStringArray {
  let data : FixedArray[Byte] = FixedArray::make(8, 0)
  let _ok = @raw.builtin_construct(
    VARIANT_TYPE_PACKED_STRING_ARRAY,
    0,
    [],
    data,
  )
  { data, }
}

///|
pub fn PackedStringArray::from_storage(
  data : FixedArray[Byte],
) -> PackedStringArray {
  { data, }
}

///|
pub fn PackedStringArray::storage(self : PackedStringArray) -> FixedArray[Byte] {
  self.data
}

///|
pub fn PackedStringArray::dispose(self : PackedStringArray) -> Unit {
  @raw.builtin_destroy(VARIANT_TYPE_PACKED_STRING_ARRAY, self.data)
}

///|
pub fn PackedStringArray::size(self : PackedStringArray) -> Int64 {
  packed_size(VARIANT_TYPE_PACKED_STRING_ARRAY, self.data)
}

///|
pub fn PackedStringArray::resize(
  self : PackedStringArray,
  size : Int64,
) -> Unit {
  packed_resize(VARIANT_TYPE_PACKED_STRING_ARRAY, self.data, size)
}

///|
pub fn PackedStringArray::get(
  self : PackedStringArray,
  index : Int64,
) -> String {
  let p = @raw.packed_index(VARIANT_TYPE_PACKED_STRING_ARRAY, self.data, index)
  // 要素は String ストレージ (ポインタ1語)。借りて読む。
  let tmp : FixedArray[Byte] = FixedArray::make(8, 0)
  let sp = @raw.mem_read_ptr(p, 0)
  @raw.mem_write_ptr(@raw.storage_ptr(tmp), 0, sp)
  @raw.string_to_moonbit(tmp)
}

///|
pub fn PackedStringArray::set(
  self : PackedStringArray,
  index : Int64,
  value : String,
) -> Unit {
  let v = Variant::from_string(value)
  let view = Variant::from_storage(
    type_id=VARIANT_TYPE_PACKED_STRING_ARRAY,
    self.data,
  )
  let a = Variant::from_int(index)
  let r = view.call("set", [a, v])
  r.dispose()
  a.dispose()
  view.dispose()
  v.dispose()
}

///|
pub fn PackedStringArray::push_back(
  self : PackedStringArray,
  value : String,
) -> Unit {
  let v = Variant::from_string(value)
  packed_push_variant(VARIANT_TYPE_PACKED_STRING_ARRAY, self.data, v)
  v.dispose()
}

///|
pub fn PackedStringArray::to_array(self : PackedStringArray) -> Array[String] {
  let out : Array[String] = []
  for i in 0..<self.size().to_int() {
    out.push(self.get(i.to_int64()))
  }
  out
}

///|
pub struct PackedVector2Array {
  data : FixedArray[Byte]
}

///|
pub fn PackedVector2Array::new() -> PackedVector2Array {
  let data : FixedArray[Byte] = FixedArray::make(8, 0)
  let _ok = @raw.builtin_construct(
    VARIANT_TYPE_PACKED_VECTOR2_ARRAY,
    0,
    [],
    data,
  )
  { data, }
}

///|
pub fn PackedVector2Array::from_storage(
  data : FixedArray[Byte],
) -> PackedVector2Array {
  { data, }
}

///|
pub fn PackedVector2Array::storage(
  self : PackedVector2Array,
) -> FixedArray[Byte] {
  self.data
}

///|
pub fn PackedVector2Array::dispose(self : PackedVector2Array) -> Unit {
  @raw.builtin_destroy(VARIANT_TYPE_PACKED_VECTOR2_ARRAY, self.data)
}

///|
pub fn PackedVector2Array::size(self : PackedVector2Array) -> Int64 {
  packed_size(VARIANT_TYPE_PACKED_VECTOR2_ARRAY, self.data)
}

///|
pub fn PackedVector2Array::resize(
  self : PackedVector2Array,
  size : Int64,
) -> Unit {
  packed_resize(VARIANT_TYPE_PACKED_VECTOR2_ARRAY, self.data, size)
}

///|
pub fn PackedVector2Array::get(
  self : PackedVector2Array,
  index : Int64,
) -> Vector2 {
  let p = @raw.packed_index(VARIANT_TYPE_PACKED_VECTOR2_ARRAY, self.data, index)
  {
    x: @raw.mem_read_f32(p, 0).to_double(),
    y: @raw.mem_read_f32(p, 4).to_double(),
  }
}

///|
pub fn PackedVector2Array::set(
  self : PackedVector2Array,
  index : Int64,
  value : Vector2,
) -> Unit {
  let p = @raw.packed_index(VARIANT_TYPE_PACKED_VECTOR2_ARRAY, self.data, index)
  @raw.mem_write_f32(p, 0, Float::from_double(value.x))
  @raw.mem_write_f32(p, 4, Float::from_double(value.y))
}

///|
pub fn PackedVector2Array::push_back(
  self : PackedVector2Array,
  value : Vector2,
) -> Unit {
  let v = Variant::from_vector2(value)
  packed_push_variant(VARIANT_TYPE_PACKED_VECTOR2_ARRAY, self.data, v)
  v.dispose()
}

///|
pub struct PackedVector3Array {
  data : FixedArray[Byte]
}

///|
pub fn PackedVector3Array::new() -> PackedVector3Array {
  let data : FixedArray[Byte] = FixedArray::make(8, 0)
  let _ok = @raw.builtin_construct(
    VARIANT_TYPE_PACKED_VECTOR3_ARRAY,
    0,
    [],
    data,
  )
  { data, }
}

///|
pub fn PackedVector3Array::from_storage(
  data : FixedArray[Byte],
) -> PackedVector3Array {
  { data, }
}

///|
pub fn PackedVector3Array::storage(
  self : PackedVector3Array,
) -> FixedArray[Byte] {
  self.data
}

///|
pub fn PackedVector3Array::dispose(self : PackedVector3Array) -> Unit {
  @raw.builtin_destroy(VARIANT_TYPE_PACKED_VECTOR3_ARRAY, self.data)
}

///|
pub fn PackedVector3Array::size(self : PackedVector3Array) -> Int64 {
  packed_size(VARIANT_TYPE_PACKED_VECTOR3_ARRAY, self.data)
}

///|
pub fn PackedVector3Array::resize(
  self : PackedVector3Array,
  size : Int64,
) -> Unit {
  packed_resize(VARIANT_TYPE_PACKED_VECTOR3_ARRAY, self.data, size)
}

///|
pub fn PackedVector3Array::get(
  self : PackedVector3Array,
  index : Int64,
) -> Vector3 {
  let p = @raw.packed_index(VARIANT_TYPE_PACKED_VECTOR3_ARRAY, self.data, index)
  {
    x: @raw.mem_read_f32(p, 0).to_double(),
    y: @raw.mem_read_f32(p, 4).to_double(),
    z: @raw.mem_read_f32(p, 8).to_double(),
  }
}

///|
pub fn PackedVector3Array::set(
  self : PackedVector3Array,
  index : Int64,
  value : Vector3,
) -> Unit {
  let p = @raw.packed_index(VARIANT_TYPE_PACKED_VECTOR3_ARRAY, self.data, index)
  @raw.mem_write_f32(p, 0, Float::from_double(value.x))
  @raw.mem_write_f32(p, 4, Float::from_double(value.y))
  @raw.mem_write_f32(p, 8, Float::from_double(value.z))
}

///|
pub fn PackedVector3Array::push_back(
  self : PackedVector3Array,
  value : Vector3,
) -> Unit {
  let v = Variant::from_vector3(value)
  packed_push_variant(VARIANT_TYPE_PACKED_VECTOR3_ARRAY, self.data, v)
  v.dispose()
}

///|
pub struct PackedVector4Array {
  data : FixedArray[Byte]
}

///|
pub fn PackedVector4Array::new() -> PackedVector4Array {
  let data : FixedArray[Byte] = FixedArray::make(8, 0)
  let _ok = @raw.builtin_construct(
    VARIANT_TYPE_PACKED_VECTOR4_ARRAY,
    0,
    [],
    data,
  )
  { data, }
}

///|
pub fn PackedVector4Array::from_storage(
  data : FixedArray[Byte],
) -> PackedVector4Array {
  { data, }
}

///|
pub fn PackedVector4Array::storage(
  self : PackedVector4Array,
) -> FixedArray[Byte] {
  self.data
}

///|
pub fn PackedVector4Array::dispose(self : PackedVector4Array) -> Unit {
  @raw.builtin_destroy(VARIANT_TYPE_PACKED_VECTOR4_ARRAY, self.data)
}

///|
pub fn PackedVector4Array::size(self : PackedVector4Array) -> Int64 {
  packed_size(VARIANT_TYPE_PACKED_VECTOR4_ARRAY, self.data)
}

///|
pub fn PackedVector4Array::resize(
  self : PackedVector4Array,
  size : Int64,
) -> Unit {
  packed_resize(VARIANT_TYPE_PACKED_VECTOR4_ARRAY, self.data, size)
}

///|
pub fn PackedVector4Array::get(
  self : PackedVector4Array,
  index : Int64,
) -> Vector4 {
  let p = @raw.packed_index(VARIANT_TYPE_PACKED_VECTOR4_ARRAY, self.data, index)
  {
    x: @raw.mem_read_f32(p, 0).to_double(),
    y: @raw.mem_read_f32(p, 4).to_double(),
    z: @raw.mem_read_f32(p, 8).to_double(),
    w: @raw.mem_read_f32(p, 12).to_double(),
  }
}

///|
pub fn PackedVector4Array::set(
  self : PackedVector4Array,
  index : Int64,
  value : Vector4,
) -> Unit {
  let p = @raw.packed_index(VARIANT_TYPE_PACKED_VECTOR4_ARRAY, self.data, index)
  @raw.mem_write_f32(p, 0, Float::from_double(value.x))
  @raw.mem_write_f32(p, 4, Float::from_double(value.y))
  @raw.mem_write_f32(p, 8, Float::from_double(value.z))
  @raw.mem_write_f32(p, 12, Float::from_double(value.w))
}

///|
pub fn PackedVector4Array::push_back(
  self : PackedVector4Array,
  value : Vector4,
) -> Unit {
  let v = Variant::from_vector4(value)
  packed_push_variant(VARIANT_TYPE_PACKED_VECTOR4_ARRAY, self.data, v)
  v.dispose()
}

///|
pub struct PackedColorArray {
  data : FixedArray[Byte]
}

///|
pub fn PackedColorArray::new() -> PackedColorArray {
  let data : FixedArray[Byte] = FixedArray::make(8, 0)
  let _ok = @raw.builtin_construct(VARIANT_TYPE_PACKED_COLOR_ARRAY, 0, [], data)
  { data, }
}

///|
pub fn PackedColorArray::from_storage(
  data : FixedArray[Byte],
) -> PackedColorArray {
  { data, }
}

///|
pub fn PackedColorArray::storage(self : PackedColorArray) -> FixedArray[Byte] {
  self.data
}

///|
pub fn PackedColorArray::dispose(self : PackedColorArray) -> Unit {
  @raw.builtin_destroy(VARIANT_TYPE_PACKED_COLOR_ARRAY, self.data)
}

///|
pub fn PackedColorArray::size(self : PackedColorArray) -> Int64 {
  packed_size(VARIANT_TYPE_PACKED_COLOR_ARRAY, self.data)
}

///|
pub fn PackedColorArray::resize(self : PackedColorArray, size : Int64) -> Unit {
  packed_resize(VARIANT_TYPE_PACKED_COLOR_ARRAY, self.data, size)
}

///|
pub fn PackedColorArray::get(self : PackedColorArray, index : Int64) -> Color {
  let p = @raw.packed_index(VARIANT_TYPE_PACKED_COLOR_ARRAY, self.data, index)
  {
    r: @raw.mem_read_f32(p, 0).to_double(),
    g: @raw.mem_read_f32(p, 4).to_double(),
    b: @raw.mem_read_f32(p, 8).to_double(),
    a: @raw.mem_read_f32(p, 12).to_double(),
  }
}

///|
pub fn PackedColorArray::set(
  self : PackedColorArray,
  index : Int64,
  value : Color,
) -> Unit {
  let p = @raw.packed_index(VARIANT_TYPE_PACKED_COLOR_ARRAY, self.data, index)
  @raw.mem_write_f32(p, 0, Float::from_double(value.r))
  @raw.mem_write_f32(p, 4, Float::from_double(value.g))
  @raw.mem_write_f32(p, 8, Float::from_double(value.b))
  @raw.mem_write_f32(p, 12, Float::from_double(value.a))
}

///|
pub fn PackedColorArray::push_back(
  self : PackedColorArray,
  value : Color,
) -> Unit {
  let v = Variant::from_color(value)
  packed_push_variant(VARIANT_TYPE_PACKED_COLOR_ARRAY, self.data, v)
  v.dispose()
}
