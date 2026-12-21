///|
test "variant type ids match Godot 4.8" {
  assert_eq(@core.VARIANT_TYPE_NIL, 0)
  assert_eq(@core.VARIANT_TYPE_BOOL, 1)
  assert_eq(@core.VARIANT_TYPE_INT, 2)
  assert_eq(@core.VARIANT_TYPE_FLOAT, 3)
  assert_eq(@core.VARIANT_TYPE_STRING, 4)
  assert_eq(@core.VARIANT_TYPE_VECTOR2, 5)
  assert_eq(@core.VARIANT_TYPE_TRANSFORM2D, 11)
  assert_eq(@core.VARIANT_TYPE_COLOR, 20)
  assert_eq(@core.VARIANT_TYPE_STRING_NAME, 21)
  assert_eq(@core.VARIANT_TYPE_NODE_PATH, 22)
  assert_eq(@core.VARIANT_TYPE_RID, 23)
  assert_eq(@core.VARIANT_TYPE_OBJECT, 24)
  assert_eq(@core.VARIANT_TYPE_CALLABLE, 25)
  assert_eq(@core.VARIANT_TYPE_SIGNAL, 26)
  assert_eq(@core.VARIANT_TYPE_DICTIONARY, 27)
  assert_eq(@core.VARIANT_TYPE_ARRAY, 28)
  assert_eq(@core.VARIANT_TYPE_PACKED_BYTE_ARRAY, 29)
  assert_eq(@core.VARIANT_TYPE_PACKED_VECTOR4_ARRAY, 38)
}

///|
test "storage encode/decode roundtrip" {
  let data : FixedArray[Byte] = FixedArray::make(8, 0)
  @raw.mem_write_i64(@raw.storage_ptr(data), 0, -1234567890123)
  assert_eq(@raw.mem_read_i64(@raw.storage_ptr(data), 0), -1234567890123)
  let d2 = @core.encode_double_storage(3.25)
  assert_eq(@core.decode_double_storage(d2), 3.25)
  let b = @core.encode_bool_storage(true)
  assert_eq(@core.decode_bool_storage(b), true)
  let i = @core.encode_int64_storage(42)
  assert_eq(@core.decode_int64_storage(i), 42)
}

///|
test "vector2 storage roundtrip and ops" {
  let v = @core.Vector2::new(3.0, 4.0)
  assert_eq(v.length(), 5.0)
  let back = @core.Vector2::from_storage(v.storage())
  assert_eq(back.x, 3.0)
  assert_eq(back.y, 4.0)
  let sum = v.add(@core.Vector2::new(1.0, 1.0))
  assert_eq(sum.x, 4.0)
  assert_eq(sum.y, 5.0)
  let inv = @core.Vector2::new(2.0, 4.0).inverse()
  assert_eq(inv.x, 0.5)
  assert_eq(inv.y, 0.25)
}

///|
test "vector3 cross and dot" {
  let a = @core.Vector3::new(1.0, 0.0, 0.0)
  let b = @core.Vector3::new(0.0, 1.0, 0.0)
  let c = a.cross(b)
  assert_eq(c.z, 1.0)
  assert_eq(a.dot(b), 0.0)
  let back = @core.Vector3::from_storage(a.storage())
  assert_eq(back.x, 1.0)
}

///|
test "color storage roundtrip" {
  let c = @core.Color::new(0.25, 0.5, 0.75, 1.0)
  let back = @core.Color::from_storage(c.storage())
  assert_eq(back.r, 0.25)
  assert_eq(back.g, 0.5)
  assert_eq(back.b, 0.75)
  assert_eq(back.a, 1.0)
}

///|
test "transform2d roundtrip and point transform" {
  let t = @core.Transform2D::new(
    @core.Vector2::new(1.0, 0.0),
    @core.Vector2::new(0.0, 1.0),
    @core.Vector2::new(10.0, 20.0),
  )
  let back = @core.Transform2D::from_storage(t.storage())
  assert_eq(back.origin.x, 10.0)
  assert_eq(back.origin.y, 20.0)
  let p = t.transform_point(@core.Vector2::new(1.0, 2.0))
  assert_eq(p.x, 11.0)
  assert_eq(p.y, 22.0)
}

///|
test "rect2 has_point" {
  let r = @core.Rect2::new(
    @core.Vector2::new(0.0, 0.0),
    @core.Vector2::new(10.0, 10.0),
  )
  assert_eq(r.has_point(@core.Vector2::new(5.0, 5.0)), true)
  assert_eq(r.has_point(@core.Vector2::new(50.0, 5.0)), false)
  assert_eq(r.get_area(), 100.0)
}

///|
test "quaternion identity multiply" {
  let q = @core.Quaternion::new(0.0, 0.0, 0.0, 1.0)
  let back = @core.Quaternion::from_storage(q.storage())
  assert_eq(back.w, 1.0)
  let p = q.multiply(q)
  assert_eq(p.w, 1.0)
}
