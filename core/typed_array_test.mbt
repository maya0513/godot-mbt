///|
test "typed array info: builtin typing" {
  let info = @core.TypedArrayInfo::for_builtin(@core.VARIANT_TYPE_INT)
  inspect(info.is_typed(), content="true")
  inspect(info.builtin_type, content="2")
}

///|
test "typed array info: class typing is OBJECT" {
  let name = @core.StringName::from_storage(FixedArray::make(8, 0))
  let info = @core.TypedArrayInfo::for_class(name)
  inspect(info.is_typed(), content="true")
  inspect(info.builtin_type, content="24")
}

///|
test "typed array info: untyped" {
  let info = @core.TypedArrayInfo::untyped()
  inspect(info.is_typed(), content="false")
  inspect(info.builtin_type, content="0")
}
