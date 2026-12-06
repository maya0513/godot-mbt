///|
/// # raw 層
///
/// GDExtension の C インターフェースに対する 1 対 1 の低レイヤ。
/// `extension_api.json` と `gdextension_interface.json` から生成する
/// コードの置き場で、このモジュールで FFI (`extern "c"`) を書いてよいのは
/// 原則としてこのパッケージだけとする。境界を明確に保つため、
/// 上位層 (core / api) はここの不透明型やポインタを直接扱わない。

///|
/// raw 層が存在することを示すプレースホルダ。
pub fn raw_layer_name() -> String {
  "raw"
}
