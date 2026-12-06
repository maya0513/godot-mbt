///|
test "builder accumulates declarations" {
  let b = @api.ClassBuilder::new("TestClass", "RefCounted", fn() { 0 })
  b.method_on(
    "get_value",
    return_type=@core.VARIANT_TYPE_INT,
    arg_types=[],
    arg_names=[],
    f=fn(inst, _obj, _args) { @core.Variant::from_int(inst.to_int64()) },
  )
  b.property("value", @core.VARIANT_TYPE_INT, getter="get_value", setter="")
  b.signal("changed", arg_types=[@core.VARIANT_TYPE_INT], arg_names=["value"])
  assert_eq(b.methods.length(), 1)
  assert_eq(b.properties.length(), 1)
  assert_eq(b.signals.length(), 1)
  assert_eq(b.methods[0].name, "get_value")
}

///|
/// レジストリの振り分けのうち、Godot 本体を必要としない経路を検証する。
/// Variant を返す経路 (メソッド/仮想) は Godot 統合テスト側で検証する。
test "registry dispatch without godot" {
  let cid = @api.allocate_class_id()
  let notified : Ref[Int32] = Ref(0)
  let entry = @api.ClassEntry::new(
    cid,
    "DispatchTest",
    "RefCounted",
    ["_ready"],
    [([], 0)],
    Map([]),
    [],
    fn() { 777 },
    fn(_token) { () },
    fn(_token, what) { notified.val = what },
    fn(_token) { "dispatch-test" },
    fn(_token, _obj) { () },
  )
  @api.store_entry(entry)
  let token = (entry.create_fn)()
  assert_eq(token, 777)
  @api.dispatch_bind(cid, token, @core.Gd::null())
  assert_eq(@api.object_of_token(token).is_null(), true)
  assert_eq(@api.dispatch_to_string(token), "dispatch-test")
  @api.dispatch_notification(token, 42)
  assert_eq(notified.val, 42)
  @api.dispatch_free(token)
  assert_eq(@api.dispatch_to_string(token), "")
  assert_eq(@api.registered_class_count() >= 1, true)
}
