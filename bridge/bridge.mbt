///|
/// C ホスト側トランポリンと api レジストリの橋渡し。
/// C 側はここで export した gmb_dispatch_* だけを呼ぶ。

///|
/// 拡張の初期化 (レベルごと)。SCENE レベルで利用者クラスを登録する。
#export_name("godot_mbt_on_initialize")
pub fn on_initialize(level : Int32) -> Unit {
  if level == 2 {
    @core.godot_print("[godot-mbt] MoonBit initialize (scene level)")
    @demo_game.register_all()
    @sample_game.register_all()
    @bench_game.register_all()
  }
}

///|
#export_name("godot_mbt_on_deinitialize")
pub fn on_deinitialize(_level : Int32) -> Unit {
  ()
}

// ---- クラス登録トランポリンの受け口 -------------------------------------

///|
#export_name("gmb_dispatch_create")
pub fn dispatch_create(class_id : Int64) -> Int64 {
  match @api.entry_of(class_id) {
    Some(entry) => (entry.create_fn)()
    None => 0
  }
}

///|
#export_name("gmb_dispatch_free")
pub fn dispatch_free(_class_id : Int64, token : Int64) -> Unit {
  @api.dispatch_free(token)
}

///|
#export_name("gmb_dispatch_bind")
pub fn dispatch_bind(
  class_id : Int64,
  token : Int64,
  obj_ptr : @raw.RawPtr,
) -> Unit {
  @api.dispatch_bind(class_id, token, @core.Gd::from_raw_ptr(obj_ptr))
}

///|
#export_name("gmb_dispatch_notification")
pub fn dispatch_notification(
  _class_id : Int64,
  token : Int64,
  what : Int32,
  _reversed : Int32,
) -> Unit {
  @api.dispatch_notification(token, what)
}

///|
#export_name("gmb_dispatch_to_string")
pub fn dispatch_to_string(
  _class_id : Int64,
  token : Int64,
  out : @raw.RawPtr,
) -> Int32 {
  let s = @api.dispatch_to_string(token)
  @raw.dispatch_write_string(out, s)
  1
}

///|
/// 仮想メソッドは ptrcall 規約 (ストレージ渡し) で届く。
/// ここで Variant に変換してからレジストリへ渡す。
#export_name("gmb_dispatch_virtual")
pub fn dispatch_virtual(
  token : Int64,
  vindex : Int32,
  args : @raw.RawPtr,
  ret : @raw.RawPtr,
) -> Unit {
  match @api.entry_of_token(token) {
    Some(entry) =>
      if vindex >= 0 && vindex < entry.virtual_sigs.length() {
        let (arg_types, return_type) = entry.virtual_sigs[vindex]
        // 戻り値のない仮想メソッドは typed 経路を先に試す
        // (登録がなければ従来の Variant 経路へフォールバック)。
        let handled = return_type == 0 &&
          @api.dispatch_virtual_ptr(token, vindex, args)
        if handled {
          return
        }
        let variants : Array[@core.Variant] = []
        for i, t in arg_types {
          let sp = @raw.dispatch_args_storage(args, i)
          variants.push(
            @core.Variant::from_raw(@raw.c_variant_from_storage(t, sp)),
          )
        }
        let r = @api.dispatch_virtual(token, vindex, variants)
        if return_type != 0 {
          @raw.c_variant_to_storage(r.raw_ptr(), return_type, ret)
        }
        for v in variants {
          v.dispose()
        }
        r.dispose()
      }
    None => ()
  }
}

///|
/// メソッドは Variant 規約で届く (ptrcall の場合も C 側で変換済み)。
#export_name("gmb_dispatch_method")
pub fn dispatch_method(
  class_id : Int64,
  token : Int64,
  method_index : Int64,
  args : @raw.RawPtr,
  argc : Int32,
  ret : @raw.RawPtr,
  _error : @raw.RawPtr,
) -> Unit {
  let obj = @api.object_of_token(token)
  let variants : Array[@core.Variant] = []
  for i in 0..<argc {
    variants.push(@core.Variant::borrowed(@raw.dispatch_args_variant(args, i)))
  }
  let r = @api.dispatch_method(
    class_id,
    method_index.to_int(),
    token,
    obj,
    variants,
  )
  @raw.dispatch_copy_variant(ret, r.raw_ptr())
  r.dispose()
}

// ---- カスタム Callable の受け口 -----------------------------------------

///|
#export_name("gmb_dispatch_callable_call")
pub fn dispatch_callable_call(
  fn_id : Int64,
  args : @raw.RawPtr,
  argc : Int32,
  ret : @raw.RawPtr,
  _error : @raw.RawPtr,
) -> Unit {
  let variants : Array[@core.Variant] = []
  for i in 0..<argc {
    variants.push(@core.Variant::borrowed(@raw.dispatch_args_variant(args, i)))
  }
  let r = @core.dispatch_callable(fn_id, variants)
  @raw.dispatch_copy_variant(ret, r.raw_ptr())
  r.dispose()
}

///|
#export_name("gmb_dispatch_callable_free")
pub fn dispatch_callable_free(fn_id : Int64) -> Unit {
  @core.dispatch_callable_free(fn_id)
}
