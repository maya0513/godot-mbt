///|
/// 基底クラスごとの仮想メソッド契約 (トレイト)。
/// 利用者は自分の状態型にこのトレイトを実装し、
/// `register_node_behaviour` で登録すると仮想メソッドが結線される。

///|
/// Node の基本ライフサイクル契約。
pub(open) trait NodeBehaviour {
  /// ツリーに入ったとき (_ready)。
  fn ready(Self, @core.Gd) -> Unit
  /// 毎フレーム (_process)。delta は秒。
  fn process(Self, @core.Gd, Double) -> Unit
  /// 物理フレーム (_physics_process)。delta は秒。
  fn physics_process(Self, @core.Gd, Double) -> Unit
  /// 入力イベント (_input)。event は InputEvent オブジェクト。
  fn input(Self, @core.Gd, @core.Gd) -> Unit
  /// 通知 (Object._notification)。what は通知種別。
  fn notification(Self, Int32) -> Unit
  /// 文字列表現 (Object._to_string)。
  fn to_string(Self) -> String
}

///|
/// NodeBehaviour の既定実装 (何もしない)。
pub impl NodeBehaviour for Int32 with fn ready(_self, _obj) {
  ()
}

///|
pub impl NodeBehaviour for Int32 with fn process(_self, _obj, _delta) {
  ()
}

///|
pub impl NodeBehaviour for Int32 with fn physics_process(_self, _obj, _delta) {
  ()
}

///|
pub impl NodeBehaviour for Int32 with fn input(_self, _obj, _event) {
  ()
}

///|
pub impl NodeBehaviour for Int32 with fn notification(_self, _what) {
  ()
}

///|
pub impl NodeBehaviour for Int32 with fn to_string(_self) {
  ""
}

///|
/// NodeBehaviour を実装した型を Node 派生クラスとして登録する。
pub fn[T : NodeBehaviour] register_node_behaviour(
  name : String,
  parent~ : String = "Node",
  create~ : () -> T,
  build~ : (ClassBuilder[T]) -> ClassBuilder[T],
) -> ClassBuilder[T] {
  let b = ClassBuilder::new(name, parent, create)
  ignore(
    b.virtual_method("_ready", arg_types=[], return_type=0, fn(
      inst,
      obj,
      _args,
    ) {
      NodeBehaviour::ready(inst, obj)
      @core.Variant::nil()
    }),
  )
  ignore(
    b.virtual_method(
      "_process",
      arg_types=[@core.VARIANT_TYPE_FLOAT],
      return_type=0,
      fn(inst, obj, args) {
        NodeBehaviour::process(inst, obj, arg_double(args, 0))
        @core.Variant::nil()
      },
    ),
  )
  ignore(
    b.virtual_method(
      "_physics_process",
      arg_types=[@core.VARIANT_TYPE_FLOAT],
      return_type=0,
      fn(inst, obj, args) {
        NodeBehaviour::physics_process(inst, obj, arg_double(args, 0))
        @core.Variant::nil()
      },
    ),
  )
  // ホットな仮想メソッドには typed な受け側経路も登録する
  // (Variant へ変換せず、引数ストレージから直接読み取る)。
  ignore(
    b.virtual_ptr_method("_ready", fn(inst, obj, _args) {
      NodeBehaviour::ready(inst, obj)
    }),
  )
  ignore(
    b.virtual_ptr_method("_process", fn(inst, obj, args) {
      NodeBehaviour::process(inst, obj, arg_ptr_double(args, 0))
    }),
  )
  ignore(
    b.virtual_ptr_method("_physics_process", fn(inst, obj, args) {
      NodeBehaviour::physics_process(inst, obj, arg_ptr_double(args, 0))
    }),
  )
  ignore(
    b.virtual_method(
      "_input",
      arg_types=[@core.VARIANT_TYPE_OBJECT],
      return_type=0,
      fn(inst, obj, args) {
        let ev = if args.length() > 0 {
          args[0].to_object()
        } else {
          @core.Gd::null()
        }
        NodeBehaviour::input(inst, obj, ev)
        @core.Variant::nil()
      },
    ),
  )
  ignore(
    b.on_notification(fn(inst, what) { NodeBehaviour::notification(inst, what) }),
  )
  ignore(b.on_to_string(fn(inst) { NodeBehaviour::to_string(inst) }))
  let b2 = build(b)
  b2.finish()
  b2
}

///|
/// Control の契約 (Node の契約に描画と GUI 入力を加えたもの)。
pub(open) trait ControlBehaviour: NodeBehaviour {
  /// 再描画要求時 (_draw)。
  fn draw(Self, @core.Gd) -> Unit
  /// GUI 入力 (_gui_input)。
  fn gui_input(Self, @core.Gd, @core.Gd) -> Unit
}

///|
/// RefCounted の契約。
pub(open) trait RefCountedBehaviour {
  /// 通知 (Object._notification)。
  fn notification(Self, Int32) -> Unit
  /// 文字列表現 (Object._to_string)。
  fn to_string(Self) -> String
}

///|
/// RefCountedBehaviour を実装した型を RefCounted 派生クラスとして登録する。
pub fn[T : RefCountedBehaviour] register_ref_counted(
  name : String,
  parent~ : String = "RefCounted",
  create~ : () -> T,
  build~ : (ClassBuilder[T]) -> ClassBuilder[T],
) -> ClassBuilder[T] {
  let b = ClassBuilder::new(name, parent, create)
  ignore(
    b.on_notification(fn(inst, what) {
      RefCountedBehaviour::notification(inst, what)
    }),
  )
  ignore(b.on_to_string(fn(inst) { RefCountedBehaviour::to_string(inst) }))
  let b2 = build(b)
  b2.finish()
  b2
}
