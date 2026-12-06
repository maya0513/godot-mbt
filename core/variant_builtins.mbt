///|
/// Variant と builtin 値型の相互変換。

///|
pub fn Variant::from_vector2(v : Vector2) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_VECTOR2, v.storage())
}

///|
pub fn Variant::to_vector2(self : Variant) -> Vector2 {
  Vector2::from_storage(self.to_storage(type_id=VARIANT_TYPE_VECTOR2))
}

///|
pub fn Variant::from_vector2i(v : Vector2i) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_VECTOR2I, v.storage())
}

///|
pub fn Variant::to_vector2i(self : Variant) -> Vector2i {
  Vector2i::from_storage(self.to_storage(type_id=VARIANT_TYPE_VECTOR2I))
}

///|
pub fn Variant::from_rect2(v : Rect2) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_RECT2, v.storage())
}

///|
pub fn Variant::to_rect2(self : Variant) -> Rect2 {
  Rect2::from_storage(self.to_storage(type_id=VARIANT_TYPE_RECT2))
}

///|
pub fn Variant::from_rect2i(v : Rect2i) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_RECT2I, v.storage())
}

///|
pub fn Variant::to_rect2i(self : Variant) -> Rect2i {
  Rect2i::from_storage(self.to_storage(type_id=VARIANT_TYPE_RECT2I))
}

///|
pub fn Variant::from_vector3(v : Vector3) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_VECTOR3, v.storage())
}

///|
pub fn Variant::to_vector3(self : Variant) -> Vector3 {
  Vector3::from_storage(self.to_storage(type_id=VARIANT_TYPE_VECTOR3))
}

///|
pub fn Variant::from_vector3i(v : Vector3i) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_VECTOR3I, v.storage())
}

///|
pub fn Variant::to_vector3i(self : Variant) -> Vector3i {
  Vector3i::from_storage(self.to_storage(type_id=VARIANT_TYPE_VECTOR3I))
}

///|
pub fn Variant::from_vector4(v : Vector4) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_VECTOR4, v.storage())
}

///|
pub fn Variant::to_vector4(self : Variant) -> Vector4 {
  Vector4::from_storage(self.to_storage(type_id=VARIANT_TYPE_VECTOR4))
}

///|
pub fn Variant::from_vector4i(v : Vector4i) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_VECTOR4I, v.storage())
}

///|
pub fn Variant::to_vector4i(self : Variant) -> Vector4i {
  Vector4i::from_storage(self.to_storage(type_id=VARIANT_TYPE_VECTOR4I))
}

///|
pub fn Variant::from_transform2d(v : Transform2D) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_TRANSFORM2D, v.storage())
}

///|
pub fn Variant::to_transform2d(self : Variant) -> Transform2D {
  Transform2D::from_storage(self.to_storage(type_id=VARIANT_TYPE_TRANSFORM2D))
}

///|
pub fn Variant::from_plane(v : Plane) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_PLANE, v.storage())
}

///|
pub fn Variant::to_plane(self : Variant) -> Plane {
  Plane::from_storage(self.to_storage(type_id=VARIANT_TYPE_PLANE))
}

///|
pub fn Variant::from_quaternion(v : Quaternion) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_QUATERNION, v.storage())
}

///|
pub fn Variant::to_quaternion(self : Variant) -> Quaternion {
  Quaternion::from_storage(self.to_storage(type_id=VARIANT_TYPE_QUATERNION))
}

///|
pub fn Variant::from_aabb(v : AABB) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_AABB, v.storage())
}

///|
pub fn Variant::to_aabb(self : Variant) -> AABB {
  AABB::from_storage(self.to_storage(type_id=VARIANT_TYPE_AABB))
}

///|
pub fn Variant::from_basis(v : Basis) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_BASIS, v.storage())
}

///|
pub fn Variant::to_basis(self : Variant) -> Basis {
  Basis::from_storage(self.to_storage(type_id=VARIANT_TYPE_BASIS))
}

///|
pub fn Variant::from_transform3d(v : Transform3D) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_TRANSFORM3D, v.storage())
}

///|
pub fn Variant::to_transform3d(self : Variant) -> Transform3D {
  Transform3D::from_storage(self.to_storage(type_id=VARIANT_TYPE_TRANSFORM3D))
}

///|
pub fn Variant::from_projection(v : Projection) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_PROJECTION, v.storage())
}

///|
pub fn Variant::to_projection(self : Variant) -> Projection {
  Projection::from_storage(self.to_storage(type_id=VARIANT_TYPE_PROJECTION))
}

///|
pub fn Variant::from_color(v : Color) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_COLOR, v.storage())
}

///|
pub fn Variant::to_color(self : Variant) -> Color {
  Color::from_storage(self.to_storage(type_id=VARIANT_TYPE_COLOR))
}

///|
pub fn Variant::from_packed_byte_array(v : PackedByteArray) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_PACKED_BYTE_ARRAY, v.storage())
}

///|
pub fn Variant::to_packed_byte_array(self : Variant) -> PackedByteArray {
  PackedByteArray::from_storage(
    self.to_storage(type_id=VARIANT_TYPE_PACKED_BYTE_ARRAY),
  )
}

///|
pub fn Variant::from_packed_int32_array(v : PackedInt32Array) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_PACKED_INT32_ARRAY, v.storage())
}

///|
pub fn Variant::to_packed_int32_array(self : Variant) -> PackedInt32Array {
  PackedInt32Array::from_storage(
    self.to_storage(type_id=VARIANT_TYPE_PACKED_INT32_ARRAY),
  )
}

///|
pub fn Variant::from_packed_int64_array(v : PackedInt64Array) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_PACKED_INT64_ARRAY, v.storage())
}

///|
pub fn Variant::to_packed_int64_array(self : Variant) -> PackedInt64Array {
  PackedInt64Array::from_storage(
    self.to_storage(type_id=VARIANT_TYPE_PACKED_INT64_ARRAY),
  )
}

///|
pub fn Variant::from_packed_float32_array(v : PackedFloat32Array) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_PACKED_FLOAT32_ARRAY, v.storage())
}

///|
pub fn Variant::to_packed_float32_array(self : Variant) -> PackedFloat32Array {
  PackedFloat32Array::from_storage(
    self.to_storage(type_id=VARIANT_TYPE_PACKED_FLOAT32_ARRAY),
  )
}

///|
pub fn Variant::from_packed_float64_array(v : PackedFloat64Array) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_PACKED_FLOAT64_ARRAY, v.storage())
}

///|
pub fn Variant::to_packed_float64_array(self : Variant) -> PackedFloat64Array {
  PackedFloat64Array::from_storage(
    self.to_storage(type_id=VARIANT_TYPE_PACKED_FLOAT64_ARRAY),
  )
}

///|
pub fn Variant::from_packed_string_array(v : PackedStringArray) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_PACKED_STRING_ARRAY, v.storage())
}

///|
pub fn Variant::to_packed_string_array(self : Variant) -> PackedStringArray {
  PackedStringArray::from_storage(
    self.to_storage(type_id=VARIANT_TYPE_PACKED_STRING_ARRAY),
  )
}

///|
pub fn Variant::from_packed_vector2_array(v : PackedVector2Array) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_PACKED_VECTOR2_ARRAY, v.storage())
}

///|
pub fn Variant::to_packed_vector2_array(self : Variant) -> PackedVector2Array {
  PackedVector2Array::from_storage(
    self.to_storage(type_id=VARIANT_TYPE_PACKED_VECTOR2_ARRAY),
  )
}

///|
pub fn Variant::from_packed_vector3_array(v : PackedVector3Array) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_PACKED_VECTOR3_ARRAY, v.storage())
}

///|
pub fn Variant::to_packed_vector3_array(self : Variant) -> PackedVector3Array {
  PackedVector3Array::from_storage(
    self.to_storage(type_id=VARIANT_TYPE_PACKED_VECTOR3_ARRAY),
  )
}

///|
pub fn Variant::from_packed_vector4_array(v : PackedVector4Array) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_PACKED_VECTOR4_ARRAY, v.storage())
}

///|
pub fn Variant::to_packed_vector4_array(self : Variant) -> PackedVector4Array {
  PackedVector4Array::from_storage(
    self.to_storage(type_id=VARIANT_TYPE_PACKED_VECTOR4_ARRAY),
  )
}

///|
pub fn Variant::from_packed_color_array(v : PackedColorArray) -> Variant {
  Variant::from_storage(type_id=VARIANT_TYPE_PACKED_COLOR_ARRAY, v.storage())
}

///|
pub fn Variant::to_packed_color_array(self : Variant) -> PackedColorArray {
  PackedColorArray::from_storage(
    self.to_storage(type_id=VARIANT_TYPE_PACKED_COLOR_ARRAY),
  )
}
