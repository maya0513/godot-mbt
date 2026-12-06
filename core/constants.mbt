///|
/// # core 層
///
/// raw 層の上に作る安全な土台。Variant や String、Object の寿命管理、
/// builtin 値型などをここに置く。FFI は raw に閉じ込め、この層は
/// raw の公開関数だけを使う。

///|
/// Variant.Type の番号 (Godot 4.7)。
pub const VARIANT_TYPE_NIL : Int32 = 0

///|
pub const VARIANT_TYPE_BOOL : Int32 = 1

///|
pub const VARIANT_TYPE_INT : Int32 = 2

///|
pub const VARIANT_TYPE_FLOAT : Int32 = 3

///|
pub const VARIANT_TYPE_STRING : Int32 = 4

///|
pub const VARIANT_TYPE_VECTOR2 : Int32 = 5

///|
pub const VARIANT_TYPE_VECTOR2I : Int32 = 6

///|
pub const VARIANT_TYPE_RECT2 : Int32 = 7

///|
pub const VARIANT_TYPE_RECT2I : Int32 = 8

///|
pub const VARIANT_TYPE_VECTOR3 : Int32 = 9

///|
pub const VARIANT_TYPE_VECTOR3I : Int32 = 10

///|
pub const VARIANT_TYPE_TRANSFORM2D : Int32 = 11

///|
pub const VARIANT_TYPE_PLANE : Int32 = 14

///|
pub const VARIANT_TYPE_QUATERNION : Int32 = 15

///|
pub const VARIANT_TYPE_AABB : Int32 = 16

///|
pub const VARIANT_TYPE_BASIS : Int32 = 17

///|
pub const VARIANT_TYPE_TRANSFORM3D : Int32 = 18

///|
pub const VARIANT_TYPE_COLOR : Int32 = 20

///|
pub const VARIANT_TYPE_STRING_NAME : Int32 = 21

///|
pub const VARIANT_TYPE_NODE_PATH : Int32 = 22

///|
pub const VARIANT_TYPE_RID : Int32 = 23

///|
pub const VARIANT_TYPE_OBJECT : Int32 = 24

///|
pub const VARIANT_TYPE_CALLABLE : Int32 = 25

///|
pub const VARIANT_TYPE_SIGNAL : Int32 = 26

///|
pub const VARIANT_TYPE_DICTIONARY : Int32 = 27

///|
pub const VARIANT_TYPE_ARRAY : Int32 = 28

///|
pub const VARIANT_TYPE_PACKED_BYTE_ARRAY : Int32 = 29

///|
pub const VARIANT_TYPE_PACKED_INT32_ARRAY : Int32 = 30

///|
pub const VARIANT_TYPE_PACKED_INT64_ARRAY : Int32 = 31

///|
pub const VARIANT_TYPE_PACKED_FLOAT32_ARRAY : Int32 = 32

///|
pub const VARIANT_TYPE_PACKED_FLOAT64_ARRAY : Int32 = 33

///|
pub const VARIANT_TYPE_PACKED_STRING_ARRAY : Int32 = 34

///|
pub const VARIANT_TYPE_PACKED_VECTOR2_ARRAY : Int32 = 35

///|
pub const VARIANT_TYPE_PACKED_VECTOR3_ARRAY : Int32 = 36

///|
pub const VARIANT_TYPE_PACKED_VECTOR4_ARRAY : Int32 = 38

///|
pub const VARIANT_TYPE_PACKED_COLOR_ARRAY : Int32 = 37

///|
pub const VARIANT_TYPE_VECTOR4 : Int32 = 12

///|
pub const VARIANT_TYPE_VECTOR4I : Int32 = 13

///|
pub const VARIANT_TYPE_PROJECTION : Int32 = 19

///|
/// Variant 演算子 (GDExtensionVariantOperator)。
pub const OP_EQUAL : Int32 = 0

///|
pub const OP_NOT_EQUAL : Int32 = 1

///|
pub const OP_LESS : Int32 = 2

///|
pub const OP_LESS_EQUAL : Int32 = 3

///|
pub const OP_GREATER : Int32 = 4

///|
pub const OP_GREATER_EQUAL : Int32 = 5

///|
pub const OP_ADD : Int32 = 6

///|
pub const OP_SUBTRACT : Int32 = 7

///|
pub const OP_MULTIPLY : Int32 = 8

///|
pub const OP_DIVIDE : Int32 = 9

///|
pub const OP_NEGATE : Int32 = 10

///|
pub const OP_POSITIVE : Int32 = 11

///|
pub const OP_MODULE : Int32 = 12

///|
pub const OP_POWER : Int32 = 13

///|
pub const OP_SHIFT_LEFT : Int32 = 14

///|
pub const OP_SHIFT_RIGHT : Int32 = 15

///|
pub const OP_BIT_AND : Int32 = 16

///|
pub const OP_BIT_OR : Int32 = 17

///|
pub const OP_BIT_XOR : Int32 = 18

///|
pub const OP_BIT_NEGATE : Int32 = 19

///|
pub const OP_AND : Int32 = 20

///|
pub const OP_OR : Int32 = 21

///|
pub const OP_XOR : Int32 = 22

///|
pub const OP_NOT : Int32 = 23

///|
pub const OP_IN : Int32 = 24

///|
/// CallError 種別 (GDExtensionCallErrorType)。
pub const CALL_OK : Int32 = 0

///|
pub const CALL_ERROR_INVALID_METHOD : Int32 = 1

///|
pub const CALL_ERROR_INVALID_ARGUMENT : Int32 = 2

///|
pub const CALL_ERROR_TOO_MANY_ARGUMENTS : Int32 = 3

///|
pub const CALL_ERROR_TOO_FEW_ARGUMENTS : Int32 = 4

///|
pub const CALL_ERROR_INSTANCE_IS_NULL : Int32 = 5

///|
/// ptrcall 用のストレージエンコード (リトルエンディアン、ホストと同一)。
pub fn encode_int64_storage(v : Int64) -> FixedArray[Byte] {
  let b : FixedArray[Byte] = FixedArray::make(8, 0)
  @raw.mem_write_i64(@raw.storage_ptr(b), 0, v)
  b
}

///|
pub fn decode_int64_storage(b : FixedArray[Byte]) -> Int64 {
  @raw.mem_read_i64(@raw.storage_ptr(b), 0)
}

///|
pub fn encode_double_storage(v : Double) -> FixedArray[Byte] {
  let b : FixedArray[Byte] = FixedArray::make(8, 0)
  @raw.mem_write_f64(@raw.storage_ptr(b), 0, v)
  b
}

///|
pub fn decode_double_storage(b : FixedArray[Byte]) -> Double {
  @raw.mem_read_f64(@raw.storage_ptr(b), 0)
}

///|
pub fn encode_bool_storage(v : Bool) -> FixedArray[Byte] {
  let b : FixedArray[Byte] = FixedArray::make(1, 0)
  b[0] = if v { 1 } else { 0 }
  b
}

///|
pub fn decode_bool_storage(b : FixedArray[Byte]) -> Bool {
  b[0] != 0
}

///|
pub fn encode_object_storage(gd : Gd) -> FixedArray[Byte] {
  let b : FixedArray[Byte] = FixedArray::make(8, 0)
  @raw.mem_write_ptr(@raw.storage_ptr(b), 0, gd.raw_ptr())
  b
}

///|
pub fn decode_object_storage(b : FixedArray[Byte]) -> Gd {
  Gd::from_raw_ptr(@raw.mem_read_ptr(@raw.storage_ptr(b), 0))
}
