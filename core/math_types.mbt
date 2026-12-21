///|
/// builtin 値型 (数学型)。MoonBit 側にフィールドを持ち、Godot との
/// 受け渡し時にストレージ (FixedArray[Byte]) へ符号化する。
/// 浮動小数点は Godot の単精度 (float32) に合わせて格納する。
fn f32_read(b : FixedArray[Byte], off : Int32) -> Double {
  @raw.mem_read_f32(@raw.storage_ptr(b), off).to_double()
}

///|
fn f32_write(b : FixedArray[Byte], off : Int32, v : Double) -> Unit {
  @raw.mem_write_f32(@raw.storage_ptr(b), off, Float::from_double(v))
}

///|
fn i32_read(b : FixedArray[Byte], off : Int32) -> Int32 {
  @raw.mem_read_i32(@raw.storage_ptr(b), off)
}

///|
fn i32_write(b : FixedArray[Byte], off : Int32, v : Int32) -> Unit {
  @raw.mem_write_i32(@raw.storage_ptr(b), off, v)
}

///|
#derive(Eq)
pub struct Vector2 {
  x : Double
  y : Double
}

///|
pub fn Vector2::new(x : Double, y : Double) -> Vector2 {
  { x, y, }
}

///|
pub fn Vector2::zero() -> Vector2 {
  { x: 0.0, y: 0.0, }
}

///|
pub fn Vector2::storage(self : Vector2) -> FixedArray[Byte] {
  let b : FixedArray[Byte] = FixedArray::make(8, 0)
  f32_write(b, 0, self.x)
  f32_write(b, 4, self.y)
  b
}

///|
pub fn Vector2::from_storage(b : FixedArray[Byte]) -> Vector2 {
  { x: f32_read(b, 0), y: f32_read(b, 4), }
}

///|
pub fn Vector2::dispose(self : Vector2) -> Unit {
  ignore(self)
}

///|
pub fn Vector2::add(self : Vector2, other : Vector2) -> Vector2 {
  { x: self.x + other.x, y: self.y + other.y, }
}

///|
pub fn Vector2::sub(self : Vector2, other : Vector2) -> Vector2 {
  { x: self.x - other.x, y: self.y - other.y, }
}

///|
pub fn Vector2::scale(self : Vector2, s : Double) -> Vector2 {
  { x: self.x * s, y: self.y * s, }
}

///|
pub fn Vector2::neg(self : Vector2) -> Vector2 {
  { x: -self.x, y: -self.y, }
}

///|
pub fn Vector2::dot(self : Vector2, other : Vector2) -> Double {
  self.x * other.x + self.y * other.y
}

///|
pub fn Vector2::length_squared(self : Vector2) -> Double {
  self.dot(self)
}

///|
pub fn Vector2::length(self : Vector2) -> Double {
  self.length_squared().sqrt()
}

///|
pub fn Vector2::normalized(self : Vector2) -> Vector2 {
  let l = self.length()
  if l == 0.0 {
    Vector2::zero()
  } else {
    self.scale(1.0 / l)
  }
}

///|
/// Component-wise reciprocal (Godot 4.8 Vector2.inverse).
pub fn Vector2::inverse(self : Vector2) -> Vector2 {
  { x: 1.0 / self.x, y: 1.0 / self.y, }
}

///|
pub fn Vector2::distance_to(self : Vector2, other : Vector2) -> Double {
  self.sub(other).length()
}

///|
pub fn Vector2::lerp(self : Vector2, other : Vector2, t : Double) -> Vector2 {
  { x: self.x + (other.x - self.x) * t, y: self.y + (other.y - self.y) * t, }
}

///|
#derive(Eq)
pub struct Vector2i {
  x : Int32
  y : Int32
}

///|
pub fn Vector2i::new(x : Int32, y : Int32) -> Vector2i {
  { x, y, }
}

///|
pub fn Vector2i::zero() -> Vector2i {
  { x: 0, y: 0, }
}

///|
pub fn Vector2i::storage(self : Vector2i) -> FixedArray[Byte] {
  let b : FixedArray[Byte] = FixedArray::make(8, 0)
  i32_write(b, 0, self.x)
  i32_write(b, 4, self.y)
  b
}

///|
pub fn Vector2i::from_storage(b : FixedArray[Byte]) -> Vector2i {
  { x: i32_read(b, 0), y: i32_read(b, 4), }
}

///|
pub fn Vector2i::dispose(self : Vector2i) -> Unit {
  ignore(self)
}

///|
pub fn Vector2i::add(self : Vector2i, other : Vector2i) -> Vector2i {
  { x: self.x + other.x, y: self.y + other.y, }
}

///|
pub fn Vector2i::sub(self : Vector2i, other : Vector2i) -> Vector2i {
  { x: self.x - other.x, y: self.y - other.y, }
}

///|
#derive(Eq)
pub struct Vector3 {
  x : Double
  y : Double
  z : Double
}

///|
pub fn Vector3::new(x : Double, y : Double, z : Double) -> Vector3 {
  { x, y, z, }
}

///|
pub fn Vector3::zero() -> Vector3 {
  { x: 0.0, y: 0.0, z: 0.0, }
}

///|
pub fn Vector3::storage(self : Vector3) -> FixedArray[Byte] {
  let b : FixedArray[Byte] = FixedArray::make(12, 0)
  f32_write(b, 0, self.x)
  f32_write(b, 4, self.y)
  f32_write(b, 8, self.z)
  b
}

///|
pub fn Vector3::from_storage(b : FixedArray[Byte]) -> Vector3 {
  { x: f32_read(b, 0), y: f32_read(b, 4), z: f32_read(b, 8), }
}

///|
pub fn Vector3::dispose(self : Vector3) -> Unit {
  ignore(self)
}

///|
pub fn Vector3::add(self : Vector3, other : Vector3) -> Vector3 {
  { x: self.x + other.x, y: self.y + other.y, z: self.z + other.z, }
}

///|
pub fn Vector3::sub(self : Vector3, other : Vector3) -> Vector3 {
  { x: self.x - other.x, y: self.y - other.y, z: self.z - other.z, }
}

///|
pub fn Vector3::scale(self : Vector3, s : Double) -> Vector3 {
  { x: self.x * s, y: self.y * s, z: self.z * s, }
}

///|
pub fn Vector3::dot(self : Vector3, other : Vector3) -> Double {
  self.x * other.x + self.y * other.y + self.z * other.z
}

///|
pub fn Vector3::cross(self : Vector3, other : Vector3) -> Vector3 {
  {
    x: self.y * other.z - self.z * other.y,
    y: self.z * other.x - self.x * other.z,
    z: self.x * other.y - self.y * other.x,
  }
}

///|
pub fn Vector3::length_squared(self : Vector3) -> Double {
  self.dot(self)
}

///|
pub fn Vector3::length(self : Vector3) -> Double {
  self.length_squared().sqrt()
}

///|
pub fn Vector3::normalized(self : Vector3) -> Vector3 {
  let l = self.length()
  if l == 0.0 {
    Vector3::zero()
  } else {
    self.scale(1.0 / l)
  }
}

///|
pub fn Vector3::distance_to(self : Vector3, other : Vector3) -> Double {
  self.sub(other).length()
}

///|
pub fn Vector3::lerp(self : Vector3, other : Vector3, t : Double) -> Vector3 {
  {
    x: self.x + (other.x - self.x) * t,
    y: self.y + (other.y - self.y) * t,
    z: self.z + (other.z - self.z) * t,
  }
}

///|
#derive(Eq)
pub struct Vector3i {
  x : Int32
  y : Int32
  z : Int32
}

///|
pub fn Vector3i::new(x : Int32, y : Int32, z : Int32) -> Vector3i {
  { x, y, z, }
}

///|
pub fn Vector3i::zero() -> Vector3i {
  { x: 0, y: 0, z: 0, }
}

///|
pub fn Vector3i::storage(self : Vector3i) -> FixedArray[Byte] {
  let b : FixedArray[Byte] = FixedArray::make(12, 0)
  i32_write(b, 0, self.x)
  i32_write(b, 4, self.y)
  i32_write(b, 8, self.z)
  b
}

///|
pub fn Vector3i::from_storage(b : FixedArray[Byte]) -> Vector3i {
  { x: i32_read(b, 0), y: i32_read(b, 4), z: i32_read(b, 8), }
}

///|
pub fn Vector3i::dispose(self : Vector3i) -> Unit {
  ignore(self)
}

///|
pub fn Vector3i::add(self : Vector3i, other : Vector3i) -> Vector3i {
  { x: self.x + other.x, y: self.y + other.y, z: self.z + other.z, }
}

///|
pub fn Vector3i::sub(self : Vector3i, other : Vector3i) -> Vector3i {
  { x: self.x - other.x, y: self.y - other.y, z: self.z - other.z, }
}

///|
#derive(Eq)
pub struct Vector4 {
  x : Double
  y : Double
  z : Double
  w : Double
}

///|
pub fn Vector4::new(x : Double, y : Double, z : Double, w : Double) -> Vector4 {
  { x, y, z, w, }
}

///|
pub fn Vector4::zero() -> Vector4 {
  { x: 0.0, y: 0.0, z: 0.0, w: 0.0, }
}

///|
pub fn Vector4::storage(self : Vector4) -> FixedArray[Byte] {
  let b : FixedArray[Byte] = FixedArray::make(16, 0)
  f32_write(b, 0, self.x)
  f32_write(b, 4, self.y)
  f32_write(b, 8, self.z)
  f32_write(b, 12, self.w)
  b
}

///|
pub fn Vector4::from_storage(b : FixedArray[Byte]) -> Vector4 {
  {
    x: f32_read(b, 0),
    y: f32_read(b, 4),
    z: f32_read(b, 8),
    w: f32_read(b, 12),
  }
}

///|
pub fn Vector4::dispose(self : Vector4) -> Unit {
  ignore(self)
}

///|
pub fn Vector4::add(self : Vector4, other : Vector4) -> Vector4 {
  {
    x: self.x + other.x,
    y: self.y + other.y,
    z: self.z + other.z,
    w: self.w + other.w,
  }
}

///|
pub fn Vector4::dot(self : Vector4, other : Vector4) -> Double {
  self.x * other.x + self.y * other.y + self.z * other.z + self.w * other.w
}

///|
pub fn Vector4::length(self : Vector4) -> Double {
  self.dot(self).sqrt()
}

///|
#derive(Eq)
pub struct Vector4i {
  x : Int32
  y : Int32
  z : Int32
  w : Int32
}

///|
pub fn Vector4i::new(x : Int32, y : Int32, z : Int32, w : Int32) -> Vector4i {
  { x, y, z, w, }
}

///|
pub fn Vector4i::zero() -> Vector4i {
  { x: 0, y: 0, z: 0, w: 0, }
}

///|
pub fn Vector4i::storage(self : Vector4i) -> FixedArray[Byte] {
  let b : FixedArray[Byte] = FixedArray::make(16, 0)
  i32_write(b, 0, self.x)
  i32_write(b, 4, self.y)
  i32_write(b, 8, self.z)
  i32_write(b, 12, self.w)
  b
}

///|
pub fn Vector4i::from_storage(b : FixedArray[Byte]) -> Vector4i {
  {
    x: i32_read(b, 0),
    y: i32_read(b, 4),
    z: i32_read(b, 8),
    w: i32_read(b, 12),
  }
}

///|
pub fn Vector4i::dispose(self : Vector4i) -> Unit {
  ignore(self)
}

///|
#derive(Eq)
pub struct Rect2 {
  position : Vector2
  size : Vector2
}

///|
pub fn Rect2::new(position : Vector2, size : Vector2) -> Rect2 {
  { position, size, }
}

///|
pub fn Rect2::from_xywh(
  x : Double,
  y : Double,
  w : Double,
  h : Double,
) -> Rect2 {
  { position: { x, y, }, size: { x: w, y: h, }, }
}

///|
pub fn Rect2::storage(self : Rect2) -> FixedArray[Byte] {
  let b : FixedArray[Byte] = FixedArray::make(16, 0)
  f32_write(b, 0, self.position.x)
  f32_write(b, 4, self.position.y)
  f32_write(b, 8, self.size.x)
  f32_write(b, 12, self.size.y)
  b
}

///|
pub fn Rect2::from_storage(b : FixedArray[Byte]) -> Rect2 {
  {
    position: { x: f32_read(b, 0), y: f32_read(b, 4), },
    size: { x: f32_read(b, 8), y: f32_read(b, 12), },
  }
}

///|
pub fn Rect2::dispose(self : Rect2) -> Unit {
  ignore(self)
}

///|
pub fn Rect2::has_point(self : Rect2, point : Vector2) -> Bool {
  point.x >= self.position.x &&
  point.y >= self.position.y &&
  point.x < self.position.x + self.size.x &&
  point.y < self.position.y + self.size.y
}

///|
pub fn Rect2::get_area(self : Rect2) -> Double {
  self.size.x * self.size.y
}

///|
#derive(Eq)
pub struct Rect2i {
  position : Vector2i
  size : Vector2i
}

///|
pub fn Rect2i::new(position : Vector2i, size : Vector2i) -> Rect2i {
  { position, size, }
}

///|
pub fn Rect2i::storage(self : Rect2i) -> FixedArray[Byte] {
  let b : FixedArray[Byte] = FixedArray::make(16, 0)
  i32_write(b, 0, self.position.x)
  i32_write(b, 4, self.position.y)
  i32_write(b, 8, self.size.x)
  i32_write(b, 12, self.size.y)
  b
}

///|
pub fn Rect2i::from_storage(b : FixedArray[Byte]) -> Rect2i {
  {
    position: { x: i32_read(b, 0), y: i32_read(b, 4), },
    size: { x: i32_read(b, 8), y: i32_read(b, 12), },
  }
}

///|
pub fn Rect2i::dispose(self : Rect2i) -> Unit {
  ignore(self)
}

///|
pub fn Rect2i::has_point(self : Rect2i, point : Vector2i) -> Bool {
  point.x >= self.position.x &&
  point.y >= self.position.y &&
  point.x < self.position.x + self.size.x &&
  point.y < self.position.y + self.size.y
}

///|
#derive(Eq)
pub struct Color {
  r : Double
  g : Double
  b : Double
  a : Double
}

///|
pub fn Color::new(r : Double, g : Double, b : Double, a : Double) -> Color {
  { r, g, b, a, }
}

///|
pub fn Color::rgb(r : Double, g : Double, b : Double) -> Color {
  { r, g, b, a: 1.0, }
}

///|
pub fn Color::storage(self : Color) -> FixedArray[Byte] {
  let buf : FixedArray[Byte] = FixedArray::make(16, 0)
  f32_write(buf, 0, self.r)
  f32_write(buf, 4, self.g)
  f32_write(buf, 8, self.b)
  f32_write(buf, 12, self.a)
  buf
}

///|
pub fn Color::from_storage(buf : FixedArray[Byte]) -> Color {
  {
    r: f32_read(buf, 0),
    g: f32_read(buf, 4),
    b: f32_read(buf, 8),
    a: f32_read(buf, 12),
  }
}

///|
pub fn Color::dispose(self : Color) -> Unit {
  ignore(self)
}

///|
pub fn Color::lerp(self : Color, other : Color, t : Double) -> Color {
  {
    r: self.r + (other.r - self.r) * t,
    g: self.g + (other.g - self.g) * t,
    b: self.b + (other.b - self.b) * t,
    a: self.a + (other.a - self.a) * t,
  }
}

///|
#derive(Eq)
pub struct Plane {
  normal : Vector3
  d : Double
}

///|
pub fn Plane::new(normal : Vector3, d : Double) -> Plane {
  { normal, d, }
}

///|
pub fn Plane::storage(self : Plane) -> FixedArray[Byte] {
  let b : FixedArray[Byte] = FixedArray::make(16, 0)
  f32_write(b, 0, self.normal.x)
  f32_write(b, 4, self.normal.y)
  f32_write(b, 8, self.normal.z)
  f32_write(b, 12, self.d)
  b
}

///|
pub fn Plane::from_storage(b : FixedArray[Byte]) -> Plane {
  {
    normal: { x: f32_read(b, 0), y: f32_read(b, 4), z: f32_read(b, 8), },
    d: f32_read(b, 12),
  }
}

///|
pub fn Plane::dispose(self : Plane) -> Unit {
  ignore(self)
}

///|
pub fn Plane::distance_to(self : Plane, point : Vector3) -> Double {
  self.normal.dot(point) - self.d
}

///|
#derive(Eq)
pub struct Quaternion {
  x : Double
  y : Double
  z : Double
  w : Double
}

///|
pub fn Quaternion::new(
  x : Double,
  y : Double,
  z : Double,
  w : Double,
) -> Quaternion {
  { x, y, z, w, }
}

///|
pub fn Quaternion::identity() -> Quaternion {
  { x: 0.0, y: 0.0, z: 0.0, w: 1.0, }
}

///|
pub fn Quaternion::storage(self : Quaternion) -> FixedArray[Byte] {
  let b : FixedArray[Byte] = FixedArray::make(16, 0)
  f32_write(b, 0, self.x)
  f32_write(b, 4, self.y)
  f32_write(b, 8, self.z)
  f32_write(b, 12, self.w)
  b
}

///|
pub fn Quaternion::from_storage(b : FixedArray[Byte]) -> Quaternion {
  {
    x: f32_read(b, 0),
    y: f32_read(b, 4),
    z: f32_read(b, 8),
    w: f32_read(b, 12),
  }
}

///|
pub fn Quaternion::dispose(self : Quaternion) -> Unit {
  ignore(self)
}

///|
pub fn Quaternion::multiply(
  self : Quaternion,
  other : Quaternion,
) -> Quaternion {
  {
    x: self.w * other.x + self.x * other.w + self.y * other.z - self.z * other.y,
    y: self.w * other.y + self.y * other.w + self.z * other.x - self.x * other.z,
    z: self.w * other.z + self.z * other.w + self.x * other.y - self.y * other.x,
    w: self.w * other.w - self.x * other.x - self.y * other.y - self.z * other.z,
  }
}

///|
pub fn Quaternion::length(self : Quaternion) -> Double {
  self.x * self.x + self.y * self.y + self.z * self.z + self.w * self.w.sqrt()
}

///|
pub fn Quaternion::normalized(self : Quaternion) -> Quaternion {
  let l = self.length()
  if l == 0.0 {
    Quaternion::identity()
  } else {
    { x: self.x / l, y: self.y / l, z: self.z / l, w: self.w / l, }
  }
}

///|
#derive(Eq)
pub struct AABB {
  position : Vector3
  size : Vector3
}

///|
pub fn AABB::new(position : Vector3, size : Vector3) -> AABB {
  { position, size, }
}

///|
pub fn AABB::storage(self : AABB) -> FixedArray[Byte] {
  let b : FixedArray[Byte] = FixedArray::make(24, 0)
  f32_write(b, 0, self.position.x)
  f32_write(b, 4, self.position.y)
  f32_write(b, 8, self.position.z)
  f32_write(b, 12, self.size.x)
  f32_write(b, 16, self.size.y)
  f32_write(b, 20, self.size.z)
  b
}

///|
pub fn AABB::from_storage(b : FixedArray[Byte]) -> AABB {
  {
    position: { x: f32_read(b, 0), y: f32_read(b, 4), z: f32_read(b, 8), },
    size: { x: f32_read(b, 12), y: f32_read(b, 16), z: f32_read(b, 20), },
  }
}

///|
pub fn AABB::dispose(self : AABB) -> Unit {
  ignore(self)
}

///|
pub fn AABB::has_point(self : AABB, point : Vector3) -> Bool {
  point.x >= self.position.x &&
  point.y >= self.position.y &&
  point.z >= self.position.z &&
  point.x < self.position.x + self.size.x &&
  point.y < self.position.y + self.size.y &&
  point.z < self.position.z + self.size.z
}

///|
pub fn AABB::get_volume(self : AABB) -> Double {
  self.size.x * self.size.y * self.size.z
}

///|
/// Basis は行 (x, y, z の3行) として保持する。
#derive(Eq)
pub struct Basis {
  x : Vector3
  y : Vector3
  z : Vector3
}

///|
pub fn Basis::new(x : Vector3, y : Vector3, z : Vector3) -> Basis {
  { x, y, z, }
}

///|
pub fn Basis::identity() -> Basis {
  {
    x: { x: 1.0, y: 0.0, z: 0.0, },
    y: { x: 0.0, y: 1.0, z: 0.0, },
    z: { x: 0.0, y: 0.0, z: 1.0, },
  }
}

///|
pub fn Basis::storage(self : Basis) -> FixedArray[Byte] {
  let b : FixedArray[Byte] = FixedArray::make(36, 0)
  let rows = [self.x, self.y, self.z]
  for i in 0..<3 {
    f32_write(b, i * 12, rows[i].x)
    f32_write(b, i * 12 + 4, rows[i].y)
    f32_write(b, i * 12 + 8, rows[i].z)
  }
  b
}

///|
pub fn Basis::from_storage(b : FixedArray[Byte]) -> Basis {
  let row = fn(i : Int32) -> Vector3 {
    {
      x: f32_read(b, i * 12),
      y: f32_read(b, i * 12 + 4),
      z: f32_read(b, i * 12 + 8),
    }
  }
  { x: row(0), y: row(1), z: row(2), }
}

///|
pub fn Basis::dispose(self : Basis) -> Unit {
  ignore(self)
}

///|
/// ベクトルへの適用 (行列 × ベクトル、行ベクトル表現)。
pub fn Basis::transform(self : Basis, v : Vector3) -> Vector3 {
  {
    x: self.x.x * v.x + self.x.y * v.y + self.x.z * v.z,
    y: self.y.x * v.x + self.y.y * v.y + self.y.z * v.z,
    z: self.z.x * v.x + self.z.y * v.y + self.z.z * v.z,
  }
}

///|
#derive(Eq)
pub struct Transform2D {
  x : Vector2
  y : Vector2
  origin : Vector2
}

///|
pub fn Transform2D::new(
  x : Vector2,
  y : Vector2,
  origin : Vector2,
) -> Transform2D {
  { x, y, origin, }
}

///|
pub fn Transform2D::identity() -> Transform2D {
  {
    x: { x: 1.0, y: 0.0, },
    y: { x: 0.0, y: 1.0, },
    origin: { x: 0.0, y: 0.0, },
  }
}

///|
pub fn Transform2D::from_position(pos : Vector2) -> Transform2D {
  { x: { x: 1.0, y: 0.0, }, y: { x: 0.0, y: 1.0, }, origin: pos, }
}

///|
pub fn Transform2D::storage(self : Transform2D) -> FixedArray[Byte] {
  let b : FixedArray[Byte] = FixedArray::make(24, 0)
  f32_write(b, 0, self.x.x)
  f32_write(b, 4, self.x.y)
  f32_write(b, 8, self.y.x)
  f32_write(b, 12, self.y.y)
  f32_write(b, 16, self.origin.x)
  f32_write(b, 20, self.origin.y)
  b
}

///|
pub fn Transform2D::from_storage(b : FixedArray[Byte]) -> Transform2D {
  {
    x: { x: f32_read(b, 0), y: f32_read(b, 4), },
    y: { x: f32_read(b, 8), y: f32_read(b, 12), },
    origin: { x: f32_read(b, 16), y: f32_read(b, 20), },
  }
}

///|
pub fn Transform2D::dispose(self : Transform2D) -> Unit {
  ignore(self)
}

///|
pub fn Transform2D::transform_point(self : Transform2D, p : Vector2) -> Vector2 {
  {
    x: self.x.x * p.x + self.y.x * p.y + self.origin.x,
    y: self.x.y * p.x + self.y.y * p.y + self.origin.y,
  }
}

///|
#derive(Eq)
pub struct Transform3D {
  basis : Basis
  origin : Vector3
}

///|
pub fn Transform3D::new(basis : Basis, origin : Vector3) -> Transform3D {
  { basis, origin, }
}

///|
pub fn Transform3D::identity() -> Transform3D {
  { basis: Basis::identity(), origin: Vector3::zero(), }
}

///|
pub fn Transform3D::storage(self : Transform3D) -> FixedArray[Byte] {
  let b : FixedArray[Byte] = FixedArray::make(48, 0)
  let bb = self.basis.storage()
  for i in 0..<36 {
    b[i] = bb[i]
  }
  f32_write(b, 36, self.origin.x)
  f32_write(b, 40, self.origin.y)
  f32_write(b, 44, self.origin.z)
  b
}

///|
pub fn Transform3D::from_storage(b : FixedArray[Byte]) -> Transform3D {
  {
    basis: Basis::from_storage(b),
    origin: { x: f32_read(b, 36), y: f32_read(b, 40), z: f32_read(b, 44), },
  }
}

///|
pub fn Transform3D::dispose(self : Transform3D) -> Unit {
  ignore(self)
}

///|
pub fn Transform3D::transform_point(self : Transform3D, p : Vector3) -> Vector3 {
  self.basis.transform(p).add(self.origin)
}

///|
/// Projection は列 (4つの Vector4) として保持する。
#derive(Eq)
pub struct Projection {
  columns : Array[Vector4]
}

///|
pub fn Projection::new(columns : Array[Vector4]) -> Projection {
  { columns, }
}

///|
pub fn Projection::identity() -> Projection {
  {
    columns: [
      { x: 1.0, y: 0.0, z: 0.0, w: 0.0, },
      { x: 0.0, y: 1.0, z: 0.0, w: 0.0, },
      { x: 0.0, y: 0.0, z: 1.0, w: 0.0, },
      { x: 0.0, y: 0.0, z: 0.0, w: 1.0, },
    ],
  }
}

///|
pub fn Projection::storage(self : Projection) -> FixedArray[Byte] {
  let b : FixedArray[Byte] = FixedArray::make(64, 0)
  for i in 0..<4 {
    let c = self.columns[i]
    f32_write(b, i * 16, c.x)
    f32_write(b, i * 16 + 4, c.y)
    f32_write(b, i * 16 + 8, c.z)
    f32_write(b, i * 16 + 12, c.w)
  }
  b
}

///|
pub fn Projection::from_storage(b : FixedArray[Byte]) -> Projection {
  let cols : Array[Vector4] = []
  for i in 0..<4 {
    cols.push({
      x: f32_read(b, i * 16),
      y: f32_read(b, i * 16 + 4),
      z: f32_read(b, i * 16 + 8),
      w: f32_read(b, i * 16 + 12),
    })
  }
  { columns: cols, }
}

///|
pub fn Projection::dispose(self : Projection) -> Unit {
  ignore(self)
}
