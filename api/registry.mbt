///|
/// クラス登録の宣言データと、生成・破棄・仮想呼び出しを振り分ける
/// レジストリ。契約 (トレイト) を先に置き、登録はデータとして宣言する。

///|
/// 仮想メソッドのスロット識別子。登録順に C 側トランポリンと対応する。
pub type VirtualSlot = Int32

///|
/// 1 つの公開メソッドの宣言。
pub struct MethodDecl {
  name : String
  return_type : Int32
  arg_types : Array[Int32]
  arg_names : Array[String]
  is_static : Bool
  call_fn : (Int64, @core.Gd, Array[@core.Variant]) -> @core.Variant
  ptr_fn : (Int64, @core.Gd, Array[FixedArray[Byte]], FixedArray[Byte]) -> Unit
}

///|
pub fn MethodDecl::variant(
  name : String,
  return_type~ : Int32,
  arg_types~ : Array[Int32] = [],
  arg_names~ : Array[String] = [],
  call_fn : (Int64, @core.Gd, Array[@core.Variant]) -> @core.Variant,
) -> MethodDecl {
  {
    name,
    return_type,
    arg_types,
    arg_names,
    is_static: false,
    call_fn,
    ptr_fn: fn(_token, _obj, _args, _ret) { () },
  }
}

///|
pub fn MethodDecl::ptrcall(
  name : String,
  return_type~ : Int32,
  arg_types~ : Array[Int32] = [],
  arg_names~ : Array[String] = [],
  call_fn : (Int64, @core.Gd, Array[@core.Variant]) -> @core.Variant,
  ptr_fn : (Int64, @core.Gd, Array[FixedArray[Byte]], FixedArray[Byte]) -> Unit,
) -> MethodDecl {
  {
    name,
    return_type,
    arg_types,
    arg_names,
    is_static: false,
    call_fn,
    ptr_fn,
  }
}

///|
/// 1 つのプロパティの宣言。getter / setter はメソッドとして登録される。
pub struct PropertyDecl {
  name : String
  type_id : Int32
  getter : String
  setter : String
}

///|
/// 1 つのシグナルの宣言。
pub struct SignalDecl {
  name : String
  arg_types : Array[Int32]
  arg_names : Array[String]
}

///|
/// クラス全体の登録エントリ (C 側トランポリンから引かれる)。
pub struct ClassEntry {
  class_id : Int64
  name : String
  parent : String
  virtual_names : Array[String]
  virtual_sigs : Array[(Array[Int32], Int32)]
  virtual_fns : Map[String, (Int64, Array[@core.Variant]) -> @core.Variant]
  virtual_ptr_fns : Map[String, (Int64, @raw.RawPtr) -> Unit]
  methods : Array[MethodDecl]
  create_fn : () -> Int64
  free_fn : (Int64) -> Unit
  notification_fn : (Int64, Int32) -> Unit
  to_string_fn : (Int64) -> String
  bind_fn : (Int64, @core.Gd) -> Unit
}

///|
let class_entries : Map[Int64, ClassEntry] = Map([])

///|
let class_ids_by_name : Map[String, Int64] = Map([])

///|
let class_by_token : Map[Int64, Int64] = Map([])

///|
let token_objects : Map[Int64, @core.Gd] = Map([])

///|
let next_class_id : Ref[Int64] = Ref(1000)

///|
/// 次のクラス ID を採番する (ビルダ内部用)。
pub fn allocate_class_id() -> Int64 {
  let id = next_class_id.val
  next_class_id.val = id + 1
  id
}

///|
/// エントリをレジストリへ登録する (ビルダ内部用)。
pub fn store_entry(entry : ClassEntry) -> Unit {
  class_entries[entry.class_id] = entry
  class_ids_by_name[entry.name] = entry.class_id
}

///|
/// トークンとオブジェクトの対応を記録する (生成トランポリン用)。
pub fn note_instance(token : Int64, class_id : Int64, obj : @core.Gd) -> Unit {
  class_by_token[token] = class_id
  token_objects[token] = obj
}

///|
/// トークンからバインド済みオブジェクトを引く。
pub fn object_of_token(token : Int64) -> @core.Gd {
  match token_objects.get(token) {
    Some(obj) => obj
    None => @core.Gd::null()
  }
}

///|
/// トークンに対応するインスタンスを破棄する (free トランポリン用)。
pub fn dispatch_free(token : Int64) -> Unit {
  match class_by_token.get(token) {
    Some(cid) =>
      match class_entries.get(cid) {
        Some(entry) => (entry.free_fn)(token)
        None => ()
      }
    None => ()
  }
  class_by_token.remove(token)
  token_objects.remove(token)
}

///|
/// バインド通知: 生成直後にオブジェクトハンドルをインスタンスへ渡す。
pub fn dispatch_bind(class_id : Int64, token : Int64, obj : @core.Gd) -> Unit {
  note_instance(token, class_id, obj)
  match class_entries.get(class_id) {
    Some(entry) => (entry.bind_fn)(token, obj)
    None => ()
  }
}

///|
/// 通知の振り分け。
pub fn dispatch_notification(token : Int64, what : Int32) -> Unit {
  match entry_of_token(token) {
    Some(entry) => (entry.notification_fn)(token, what)
    None => ()
  }
}

///|
/// 仮想メソッドの振り分け。vindex はそのクラスでの登録順。
pub fn dispatch_virtual(
  token : Int64,
  vindex : Int32,
  args : Array[@core.Variant],
) -> @core.Variant {
  match class_by_token.get(token) {
    Some(cid) =>
      match class_entries.get(cid) {
        Some(entry) =>
          if vindex >= 0 && vindex < entry.virtual_names.length() {
            let name = entry.virtual_names[vindex]
            match entry.virtual_fns.get(name) {
              Some(f) => f(token, args)
              None => @core.Variant::nil()
            }
          } else {
            @core.Variant::nil()
          }
        None => @core.Variant::nil()
      }
    None => @core.Variant::nil()
  }
}

///|
/// typed な受け側経路の振り分け。戻り値なしの仮想メソッドについて、
/// 引数ストレージへのポインタをそのままハンドラへ渡す。typed
/// ハンドラが登録されていれば true を返す (呼び出し側は Variant
/// 経路を省略できる)。
pub fn dispatch_virtual_ptr(
  token : Int64,
  vindex : Int32,
  args : @raw.RawPtr,
) -> Bool {
  match class_by_token.get(token) {
    Some(cid) =>
      match class_entries.get(cid) {
        Some(entry) =>
          if vindex >= 0 && vindex < entry.virtual_names.length() {
            let name = entry.virtual_names[vindex]
            match entry.virtual_ptr_fns.get(name) {
              Some(f) => {
                f(token, args)
                true
              }
              None => false
            }
          } else {
            false
          }
        None => false
      }
    None => false
  }
}

///|
/// メソッド call の振り分け。
pub fn dispatch_method(
  class_id : Int64,
  method_index : Int32,
  token : Int64,
  obj : @core.Gd,
  args : Array[@core.Variant],
) -> @core.Variant {
  match class_entries.get(class_id) {
    Some(entry) =>
      if method_index >= 0 && method_index < entry.methods.length() {
        (entry.methods[method_index].call_fn)(token, obj, args)
      } else {
        @core.Variant::nil()
      }
    None => @core.Variant::nil()
  }
}

///|
/// メソッド ptrcall の振り分け。ストレージ配列で受け渡しする。
pub fn dispatch_method_ptr(
  class_id : Int64,
  method_index : Int32,
  token : Int64,
  obj : @core.Gd,
  args : Array[FixedArray[Byte]],
  ret : FixedArray[Byte],
) -> Unit {
  match class_entries.get(class_id) {
    Some(entry) =>
      if method_index >= 0 && method_index < entry.methods.length() {
        (entry.methods[method_index].ptr_fn)(token, obj, args, ret)
      }
    None => ()
  }
}

///|
/// to_string の振り分け。
pub fn dispatch_to_string(token : Int64) -> String {
  match class_by_token.get(token) {
    Some(cid) =>
      match class_entries.get(cid) {
        Some(entry) => (entry.to_string_fn)(token)
        None => ""
      }
    None => ""
  }
}

///|
/// クラス ID からエントリを引く。
pub fn entry_of(class_id : Int64) -> ClassEntry? {
  class_entries.get(class_id)
}

///|
/// トークンからエントリを引く。
pub fn entry_of_token(token : Int64) -> ClassEntry? {
  match class_by_token.get(token) {
    Some(cid) => class_entries.get(cid)
    None => None
  }
}

///|
/// 登録済みクラス数。
pub fn registered_class_count() -> Int32 {
  class_entries.length()
}

///|
/// ClassEntry のコンストラクタ (テストや手書き登録用)。
pub fn ClassEntry::new(
  class_id : Int64,
  name : String,
  parent : String,
  virtual_names : Array[String],
  virtual_sigs : Array[(Array[Int32], Int32)],
  virtual_fns : Map[String, (Int64, Array[@core.Variant]) -> @core.Variant],
  methods : Array[MethodDecl],
  create_fn : () -> Int64,
  free_fn : (Int64) -> Unit,
  notification_fn : (Int64, Int32) -> Unit,
  to_string_fn : (Int64) -> String,
  bind_fn : (Int64, @core.Gd) -> Unit,
) -> ClassEntry {
  {
    class_id,
    name,
    parent,
    virtual_names,
    virtual_sigs,
    virtual_fns,
    virtual_ptr_fns: Map([]),
    methods,
    create_fn,
    free_fn,
    notification_fn,
    to_string_fn,
    bind_fn,
  }
}
