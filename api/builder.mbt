///|
/// クラス登録ビルダ。インスタンス状態は MoonBit 側の表で管理し、
/// C 側トランポリンが返すトークンで識別する。契約 (トレイト) を先に置き、
/// 登録内容はこのビルダへの宣言データとして積み上げる。

///|
/// 登録ビルダ。T はユーザー定義のインスタンス状態の型。
pub struct ClassBuilder[T] {
  class_id : Int64
  name : String
  parent : String
  table : Map[Int64, T]
  objects : Map[Int64, @core.Gd]
  create : () -> T
  virtual_names : Array[String]
  virtual_sigs : Map[String, (Array[Int32], Int32)]
  virtual_fns : Map[String, (Int64, Array[@core.Variant]) -> @core.Variant]
  virtual_ptr_fns : Map[String, (Int64, @raw.RawPtr) -> Unit]
  methods : Array[MethodDecl]
  properties : Array[PropertyDecl]
  signals : Array[SignalDecl]
  notification_fn : Ref[(T, Int32) -> Unit]
  to_string_fn : Ref[(T) -> String]
  bind_fn : Ref[(T, @core.Gd) -> Unit]
}

///|
let next_token : Ref[Int64] = Ref(1)

///|
/// ビルダを作る。create は新しいインスタンス状態を返す。
pub fn[T] ClassBuilder::new(
  name : String,
  parent : String,
  create : () -> T,
) -> ClassBuilder[T] {
  {
    class_id: allocate_class_id(),
    name,
    parent,
    table: Map([]),
    objects: Map([]),
    create,
    virtual_names: [],
    virtual_sigs: Map([]),
    virtual_fns: Map([]),
    virtual_ptr_fns: Map([]),
    methods: [],
    properties: [],
    signals: [],
    notification_fn: Ref(fn(_inst, _what) { () }),
    to_string_fn: Ref(fn(_inst) { "" }),
    bind_fn: Ref(fn(_inst, _obj) { () }),
  }
}

///|
/// クラス ID (登録時に C 側へ渡す識別子)。
pub fn[T] ClassBuilder::class_id(self : ClassBuilder[T]) -> Int64 {
  self.class_id
}

///|
/// トークンからインスタンス状態を引く (メソッド実装用)。
pub fn[T] ClassBuilder::instance(self : ClassBuilder[T], token : Int64) -> T? {
  self.table.get(token)
}

///|
/// トークンからバインド済みオブジェクトを引く。
pub fn[T] ClassBuilder::object(
  self : ClassBuilder[T],
  token : Int64,
) -> @core.Gd {
  match self.objects.get(token) {
    Some(obj) => obj
    None => @core.Gd::null()
  }
}

///|
/// 仮想メソッドを登録する。名前は Godot 側の仮想名 (例: "_ready")。
/// ハンドラにはインスタンス状態・オブジェクト・引数が渡る。
pub fn[T] ClassBuilder::virtual_method(
  self : ClassBuilder[T],
  name : String,
  arg_types~ : Array[Int32] = [],
  return_type~ : Int32 = 0,
  f : (T, @core.Gd, Array[@core.Variant]) -> @core.Variant,
) -> Unit {
  if !self.virtual_names.contains(name) {
    self.virtual_names.push(name)
  }
  self.virtual_sigs[name] = (arg_types, return_type)
  let table = self.table
  let objects = self.objects
  self.virtual_fns[name] = fn(token, args) {
    match table.get(token) {
      Some(inst) => {
        let obj = match objects.get(token) {
          Some(o) => o
          None => @core.Gd::null()
        }
        f(inst, obj, args)
      }
      None => @core.Variant::nil()
    }
  }
}

///|
/// typed な仮想メソッドを登録する。ハンドラにはインスタンス状態・
/// オブジェクト・引数ストレージへのポインタが渡り、引数は
/// `arg_ptr_*` ヘルパーで型のまま読み取る。戻り値のない仮想メソッド
/// 専用で、登録がある場合は Variant 経路より優先される。
pub fn[T] ClassBuilder::virtual_ptr_method(
  self : ClassBuilder[T],
  name : String,
  f : (T, @core.Gd, @raw.RawPtr) -> Unit,
) -> Unit {
  let table = self.table
  let objects = self.objects
  self.virtual_ptr_fns[name] = fn(token, args) {
    match table.get(token) {
      Some(inst) => {
        let obj = match objects.get(token) {
          Some(o) => o
          None => @core.Gd::null()
        }
        f(inst, obj, args)
      }
      None => ()
    }
  }
}

///|
/// メソッド宣言をそのまま登録する (call_fn はトークンを受け取る)。
pub fn[T] ClassBuilder::add_method(
  self : ClassBuilder[T],
  decl : MethodDecl,
) -> Unit {
  self.methods.push(decl)
}

///|
/// インスタンス状態に対する Variant 経路メソッドを登録する。
pub fn[T] ClassBuilder::method_on(
  self : ClassBuilder[T],
  name : String,
  return_type~ : Int32,
  arg_types~ : Array[Int32] = [],
  arg_names~ : Array[String] = [],
  f~ : (T, @core.Gd, Array[@core.Variant]) -> @core.Variant,
) -> Unit {
  let table = self.table
  self.methods.push(
    MethodDecl::variant(name, return_type~, arg_types~, arg_names~, fn(
      token,
      obj,
      args,
    ) {
      match table.get(token) {
        Some(inst) => f(inst, obj, args)
        None => @core.Variant::nil()
      }
    }),
  )
}

///|
/// プロパティを宣言する。getter/setter はメソッドとして別途登録する。
pub fn[T] ClassBuilder::property(
  self : ClassBuilder[T],
  name : String,
  type_id : Int32,
  getter~ : String,
  setter~ : String,
) -> Unit {
  self.properties.push({ name, type_id, getter, setter, })
}

///|
/// シグナルを宣言する。
pub fn[T] ClassBuilder::signal(
  self : ClassBuilder[T],
  name : String,
  arg_types~ : Array[Int32] = [],
  arg_names~ : Array[String] = [],
) -> Unit {
  self.signals.push({ name, arg_types, arg_names, })
}

///|
/// 通知ハンドラを設定する。
pub fn[T] ClassBuilder::on_notification(
  self : ClassBuilder[T],
  f : (T, Int32) -> Unit,
) -> Unit {
  self.notification_fn.val = f
}

///|
/// to_string ハンドラを設定する。
pub fn[T] ClassBuilder::on_to_string(
  self : ClassBuilder[T],
  f : (T) -> String,
) -> Unit {
  self.to_string_fn.val = f
}

///|
/// バインド時ハンドラを設定する (生成直後、オブジェクトハンドルが渡る)。
pub fn[T] ClassBuilder::on_bind(
  self : ClassBuilder[T],
  f : (T, @core.Gd) -> Unit,
) -> Unit {
  self.bind_fn.val = f
}

///|
/// 登録を確定し、Godot の ClassDB へクラスを登録する。
pub fn[T] ClassBuilder::finish(self : ClassBuilder[T]) -> Unit {
  let table = self.table
  let objects = self.objects
  let create = self.create
  let notification_fn = self.notification_fn
  let to_string_fn = self.to_string_fn
  let bind_fn = self.bind_fn
  let entry : ClassEntry = {
    class_id: self.class_id,
    name: self.name,
    parent: self.parent,
    virtual_names: self.virtual_names,
    virtual_sigs: self.virtual_names.map(fn(n) {
      match self.virtual_sigs.get(n) {
        Some(sig) => sig
        None => ([], 0)
      }
    }),
    virtual_fns: self.virtual_fns,
    virtual_ptr_fns: self.virtual_ptr_fns,
    methods: self.methods,
    create_fn: fn() {
      let token = next_token.val
      next_token.val = token + 1
      table[token] = create()
      token
    },
    free_fn: fn(token) {
      table.remove(token)
      objects.remove(token)
      ()
    },
    notification_fn: fn(token, what) {
      match table.get(token) {
        Some(inst) => (notification_fn.val)(inst, what)
        None => ()
      }
    },
    to_string_fn: fn(token) {
      match table.get(token) {
        Some(inst) => (to_string_fn.val)(inst)
        None => ""
      }
    },
    bind_fn: fn(token, obj) {
      objects[token] = obj
      match table.get(token) {
        Some(inst) => (bind_fn.val)(inst, obj)
        None => ()
      }
    },
  }
  store_entry(entry)
  let _registered = @raw.register_class(self.class_id, self.name, self.parent)
  for i, vname in self.virtual_names {
    let _v = @raw.register_virtual(self.class_id, i, vname)
  }
  for i, d in self.methods {
    let _m = @raw.register_class_method(
      self.class_id,
      i.to_int64(),
      d.name,
      d.return_type,
      d.arg_types,
      d.arg_names,
      if d.is_static {
        32
      } else {
        1
      },
    )
  }
  for p in self.properties {
    let _p = @raw.register_class_property(
      self.class_id,
      p.name,
      p.type_id,
      0,
      "",
      6,
      p.setter,
      p.getter,
    )
  }
  for s in self.signals {
    let _s = @raw.register_class_signal(
      self.class_id,
      s.name,
      s.arg_types,
      s.arg_names,
    )
  }
}

///|
/// typed 経路の引数ストレージから Double を直接読み取る。
pub fn arg_ptr_double(args : @raw.RawPtr, index : Int32) -> Double {
  @raw.mem_read_f64(@raw.dispatch_args_storage(args, index), 0)
}

///|
/// typed 経路の引数ストレージから Int64 を直接読み取る。
pub fn arg_ptr_int(args : @raw.RawPtr, index : Int32) -> Int64 {
  @raw.mem_read_i64(@raw.dispatch_args_storage(args, index), 0)
}

///|
/// 仮想メソッド引数の読み取りヘルパー群。
pub fn arg_double(args : Array[@core.Variant], index : Int32) -> Double {
  if index < args.length() {
    args[index].to_double()
  } else {
    0.0
  }
}

///|
pub fn arg_int(args : Array[@core.Variant], index : Int32) -> Int64 {
  if index < args.length() {
    args[index].to_int()
  } else {
    0
  }
}

///|
pub fn arg_string(args : Array[@core.Variant], index : Int32) -> String {
  if index < args.length() {
    args[index].to_string()
  } else {
    ""
  }
}

///|
pub fn arg_bool(args : Array[@core.Variant], index : Int32) -> Bool {
  if index < args.length() {
    args[index].to_bool()
  } else {
    false
  }
}
