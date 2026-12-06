///|
/// # core 層
///
/// Variant や String、Object、RefCounted の寿命管理など、
/// raw 層の上に作る安全な土台の置き場。Phase 0 では未実装で、
/// Phase 1 以降にここへ実装していく。

///|
/// core 層が存在することを示すプレースホルダ。
pub fn core_layer_name() -> String {
  "core"
}
