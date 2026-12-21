#!/usr/bin/env python3
"""bindgen: Godot GDExtension -> MoonBit binding generator.

Reads bindgen/data/extension_api.json and bindgen/data/gdextension_interface.json
and generates:
  - raw/gen_interface.mbt / raw/gen_interface_stub.c  (interface forwarders)
  - api/gen_classes_*.mbt                             (class wrappers)
  - api/gen_utility.mbt, api/gen_constants.mbt, api/gen_enums.mbt
  - core/gen_builtins.mbt                             (remaining builtin wrappers)
  - bindgen/report.json                               (coverage report)

Python 3 standard library only. Deterministic: same input -> same output.
"""

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "bindgen" / "data"

# ---------------------------------------------------------------------------
# Variant.Type numbers. The authoritative source is GDExtensionVariantType in
# host/gdextension_interface.h; this table mirrors it exactly.
# Generated MoonBit code never embeds these numbers directly: it always goes
# through the @core.VARIANT_TYPE_<NAME> constants, whose values must match
# this table.
VARIANT_TYPE_IDS = {
    "Nil": 0,
    "bool": 1,
    "int": 2,
    "float": 3,
    "String": 4,
    "Vector2": 5,
    "Vector2i": 6,
    "Rect2": 7,
    "Rect2i": 8,
    "Vector3": 9,
    "Vector3i": 10,
    "Transform2D": 11,
    "Vector4": 12,
    "Vector4i": 13,
    "Plane": 14,
    "Quaternion": 15,
    "AABB": 16,
    "Basis": 17,
    "Transform3D": 18,
    "Projection": 19,
    "Color": 20,
    "StringName": 21,
    "NodePath": 22,
    "RID": 23,
    "Object": 24,
    "Callable": 25,
    "Signal": 26,
    "Dictionary": 27,
    "Array": 28,
    "PackedByteArray": 29,
    "PackedInt32Array": 30,
    "PackedInt64Array": 31,
    "PackedFloat32Array": 32,
    "PackedFloat64Array": 33,
    "PackedStringArray": 34,
    "PackedVector2Array": 35,
    "PackedVector3Array": 36,
    "PackedColorArray": 37,
    "PackedVector4Array": 38,
}

# Godot builtin type name -> VARIANT_TYPE_<suffix> used in @core constants.
VT_SUFFIX = {
    "bool": "BOOL",
    "int": "INT",
    "float": "FLOAT",
    "String": "STRING",
    "Vector2": "VECTOR2",
    "Vector2i": "VECTOR2I",
    "Rect2": "RECT2",
    "Rect2i": "RECT2I",
    "Vector3": "VECTOR3",
    "Vector3i": "VECTOR3I",
    "Transform2D": "TRANSFORM2D",
    "Vector4": "VECTOR4",
    "Vector4i": "VECTOR4I",
    "Plane": "PLANE",
    "Quaternion": "QUATERNION",
    "AABB": "AABB",
    "Basis": "BASIS",
    "Transform3D": "TRANSFORM3D",
    "Projection": "PROJECTION",
    "Color": "COLOR",
    "StringName": "STRING_NAME",
    "NodePath": "NODE_PATH",
    "RID": "RID",
    "Object": "OBJECT",
    "Callable": "CALLABLE",
    "Signal": "SIGNAL",
    "Dictionary": "DICTIONARY",
    "Array": "ARRAY",
    "PackedByteArray": "PACKED_BYTE_ARRAY",
    "PackedInt32Array": "PACKED_INT32_ARRAY",
    "PackedInt64Array": "PACKED_INT64_ARRAY",
    "PackedFloat32Array": "PACKED_FLOAT32_ARRAY",
    "PackedFloat64Array": "PACKED_FLOAT64_ARRAY",
    "PackedStringArray": "PACKED_STRING_ARRAY",
    "PackedVector2Array": "PACKED_VECTOR2_ARRAY",
    "PackedVector3Array": "PACKED_VECTOR3_ARRAY",
    "PackedColorArray": "PACKED_COLOR_ARRAY",
    "PackedVector4Array": "PACKED_VECTOR4_ARRAY",
}

# Builtin classes whose wrappers are hand-written in core (per project plan).
# Everything else in builtin_classes gets a generated wrapper, except the
# primitive types (Nil / bool / int / float), which map onto MoonBit
# primitives and need no wrapper.
HANDWRITTEN_BUILTINS = {
    "String", "StringName", "NodePath",
    "Vector2", "Vector2i", "Vector3", "Vector3i", "Vector4", "Vector4i",
    "Rect2", "Rect2i", "Transform2D", "Color", "Plane", "Quaternion",
    "AABB", "Basis", "Transform3D", "Projection",
    "Array", "Dictionary", "Callable", "Signal", "RID",
    "PackedByteArray", "PackedInt32Array", "PackedInt64Array",
    "PackedFloat32Array", "PackedFloat64Array", "PackedStringArray",
    "PackedVector2Array", "PackedVector3Array", "PackedVector4Array",
    "PackedColorArray",
}
PRIMITIVE_BUILTINS = {"Nil", "bool", "int", "float"}

# Assumed size in bytes of a Godot Variant value, used as the return buffer
# for utility functions that are called through the Variant convention.
VARIANT_STORAGE_SIZE = 24

KEYWORDS = {
    "fn", "let", "const", "pub", "priv", "struct", "enum", "trait", "impl",
    "type", "import", "as", "is", "in", "if", "else", "match", "for",
    "while", "loop", "break", "continue", "return", "guard", "raise",
    "try", "catch", "throw", "true", "false", "self", "super", "extern",
    "abstract", "derive", "test", "async", "await", "mut", "ref", "using",
    "where", "use", "local", "member", "resume", "yield", "macro", "move",
    "virtual", "become", "typeof", "unsized", "gen", "do", "box",
    # Reserved words (MoonBit warns/errors on these as identifiers):
    "var", "with", "method", "override", "class", "object", "interface",
    "extends", "final", "lazy", "static", "get", "set",
}

# Type names that MoonBit reserves and therefore cannot be declared.
RESERVED_TYPE_NAMES = {"Error"}

# Words MoonBit reserves for possible future use (warning category
# `reserved_keyword`). Godot method names cannot be renamed, so the
# api package suppresses this single category at package level
# (see `warnings` in api/moon.pkg). This set documents which names are
# affected; argument identifiers are renamed by sanitize_ident instead.
RESERVED_FUTURE = {
    "method", "use", "local", "member", "resume", "yield", "macro",
    "move", "virtual", "become", "typeof", "unsized", "gen", "do", "box",
}


def snake_case(name):
    """CamelCase -> snake_case (Vector2Array -> vector2_array)."""
    s = re.sub(r"(?<=[a-z])(?=[A-Z])", "_", name)
    s = re.sub(r"(?<=[A-Z])(?=[A-Z][a-z])", "_", s)
    s = re.sub(r"(?<=[0-9])(?=[A-Z][a-z])", "_", s)
    return s.lower()


def screaming(name):
    return snake_case(name).upper()


def sanitize_ident(name, used):
    """Make a valid, non-keyword MoonBit local identifier, unique in `used`."""
    s = re.sub(r"[^A-Za-z0-9_]", "_", name)
    if not s:
        s = "arg"
    if s[0].isdigit():
        s = "arg_" + s
    if s[0].isupper():
        s = s.lower() if (s.isupper() and len(s) <= 4) else s[0].lower() + s[1:]
    if s in KEYWORDS:
        s += "_"
    base = s
    n = 2
    while s in used:
        s = f"{base}_{n}"
        n += 1
    used.add(s)
    return s


def i64_literal(v):
    if v == -(2 ** 63):
        # The magnitude 9223372036854775808 does not parse as an Int64
        # literal on its own, so spell INT64_MIN as an expression.
        return "-9223372036854775807L - 1L"
    return f"{v}L"


# ---------------------------------------------------------------------------
# Godot type mapping


class GT:
    """A mapped Godot type.

    cat: unit | bool | int | float | string | variant | value | class | enum
         | enumtyped | pointer | unknown
    vt:  VARIANT_TYPE suffix for 'value'/'string' types (storage-based).
    """

    def __init__(self, mb, cat, vt=None, cls=None, enum_name=None):
        self.mb = mb
        self.cat = cat
        self.vt = vt
        self.cls = cls
        # For cat == "enumtyped": the generated MoonBit enum type name.
        self.enum_name = enum_name

    @property
    def snake(self):
        if self.cat == "value":
            # from_<snake> / to_<snake> name on @core.Variant
            if self.mb == "@core.GArray":
                return "array"
            return snake_case(self.mb.split(".")[-1])
        return None


def map_godot_type(t, class_names, builtin_names, enums=None):
    if t == "void":
        return GT("Unit", "unit")
    if t == "bool":
        return GT("Bool", "bool")
    if t == "int":
        return GT("Int64", "int")
    if t == "float":
        return GT("Double", "float")
    if t == "String":
        return GT("String", "string", vt="STRING")
    if t == "Variant":
        return GT("@core.Variant", "variant")
    if "*" in t:
        return GT("@raw.RawPtr", "pointer")
    if t.startswith("enum::") or t.startswith("bitfield::"):
        # When a generated MoonBit enum type exists for this Godot enum,
        # signatures use it (cat "enumtyped") and convert to Int64 at
        # the ptrcall/Variant boundary. Bitfields and enums that fell
        # back to constants keep the Int64 representation.
        if enums is not None:
            suffix = t.split("::", 1)[1]
            entry = enums.get(suffix)
            if entry is not None and entry[1] == "enum":
                return GT(entry[0], "enumtyped", enum_name=entry[0])
        return GT("Int64", "enum")
    if t.startswith("typedarray::"):
        return GT("@core.GArray", "value", vt="ARRAY")
    if t == "Array":
        return GT("@core.GArray", "value", vt="ARRAY")
    if t in ("StringName", "NodePath", "Dictionary", "Callable", "Signal",
             "RID"):
        return GT(f"@core.{t}", "value", vt=VT_SUFFIX[t])
    if t in builtin_names:
        return GT(f"@core.{t}", "value", vt=VT_SUFFIX[t])
    if t in class_names:
        return GT(t, "class", cls=t)
    return GT("", "unknown")


def storage_size_expr(info):
    """FixedArray size expression for a ptrcall return value."""
    if info.cat == "unit":
        return "0"
    if info.cat == "bool":
        return "1"
    if info.cat in ("int", "float", "class", "enum", "enumtyped"):
        return "8"
    # string / value types: ask raw for the builtin storage size
    return f"@raw.type_storage_size(@core.VARIANT_TYPE_{info.vt})"


def ptrcall_arg(info, expr, p):
    """(pre_lines, ptr_expr, post_lines) encoding `expr` for ptrcall."""
    if info.cat == "bool":
        return ([f"let {p}_storage = @core.encode_bool_storage({expr})"],
                f"@raw.storage_ptr({p}_storage)", [])
    if info.cat in ("int", "enum"):
        return ([f"let {p}_storage = @core.encode_int64_storage({expr})"],
                f"@raw.storage_ptr({p}_storage)", [])
    if info.cat == "enumtyped":
        return ([f"let {p}_storage = @core.encode_int64_storage("
                 f"{expr}.to_int64())"],
                f"@raw.storage_ptr({p}_storage)", [])
    if info.cat == "float":
        return ([f"let {p}_storage = @core.encode_double_storage({expr})"],
                f"@raw.storage_ptr({p}_storage)", [])
    if info.cat == "string":
        pre = [
            f"let {p}_variant = @core.Variant::from_string({expr})",
            f"let {p}_storage : FixedArray[Byte] = FixedArray::make("
            f"@raw.type_storage_size(@core.VARIANT_TYPE_STRING), 0)",
            f"@raw.variant_to_storage({p}_variant.raw_ptr(), "
            f"@core.VARIANT_TYPE_STRING, {p}_storage)",
        ]
        return (pre, f"@raw.storage_ptr({p}_storage)",
                [f"{p}_variant.dispose()"])
    if info.cat == "value":
        return ([f"let {p}_storage = {expr}.storage()"],
                f"@raw.storage_ptr({p}_storage)", [])
    if info.cat == "class":
        return ([f"let {p}_storage = @core.encode_object_storage({expr}.gd())"],
                f"@raw.storage_ptr({p}_storage)", [])
    raise AssertionError(info.cat)


def ptrcall_return(info, ret="ret_storage"):
    """Lines producing the return value from a ptrcall storage buffer.
    Assumes any argument-cleanup lines have already been emitted and that
    this is the tail of the function body."""
    if info.cat == "unit":
        return []
    if info.cat == "bool":
        return [f"@core.decode_bool_storage({ret})"]
    if info.cat in ("int", "enum"):
        return [f"@core.decode_int64_storage({ret})"]
    if info.cat == "enumtyped":
        return [f"{info.enum_name}::from_int64("
                f"@core.decode_int64_storage({ret}))"]
    if info.cat == "float":
        return [f"@core.decode_double_storage({ret})"]
    if info.cat == "string":
        return [
            f"let ret_variant = @core.Variant::from_raw("
            f"@raw.variant_from_storage(@core.VARIANT_TYPE_STRING, {ret}))",
            "let result = ret_variant.to_string()",
            "ret_variant.dispose()",
            "result",
        ]
    if info.cat == "value":
        return [f"{info.mb}::from_storage({ret})"]
    if info.cat == "class":
        return [f"{info.cls}::from_gd(@core.decode_object_storage({ret}))"]
    raise AssertionError(info.cat)


def variant_arg(info, expr, p):
    """(pre_lines, ptr_expr, needs_dispose) encoding `expr` as a Variant."""
    if info.cat == "variant":
        return ([], f"{expr}.raw_ptr()", False)
    if info.cat == "enumtyped":
        return ([f"let {p}_variant = @core.Variant::from_int("
                 f"{expr}.to_int64())"], f"{p}_variant.raw_ptr()", True)
    conv = {
        "bool": "from_bool",
        "int": "from_int",
        "enum": "from_int",
        "float": "from_double",
        "string": "from_string",
    }.get(info.cat)
    if conv is None and info.cat == "value":
        conv = f"from_{info.snake}"
    if conv is not None:
        return ([f"let {p}_variant = @core.Variant::{conv}({expr})"],
                f"{p}_variant.raw_ptr()", True)
    if info.cat == "class":
        return ([f"let {p}_variant = @core.Variant::from_object({expr}.gd())"],
                f"{p}_variant.raw_ptr()", True)
    raise AssertionError(info.cat)


def variant_return(info, rv="ret_variant"):
    """Tail lines converting the call-result Variant `rv` to the return
    type. For cat == 'variant' the Variant itself is returned."""
    if info.cat == "unit":
        return [f"{rv}.dispose()"]
    if info.cat == "variant":
        return [rv]
    if info.cat == "enumtyped":
        return [f"let result = {info.enum_name}::from_int64({rv}.to_int())",
                f"{rv}.dispose()",
                "result"]
    conv = {
        "bool": "to_bool",
        "int": "to_int",
        "enum": "to_int",
        "float": "to_double",
        "string": "to_string",
    }.get(info.cat)
    if conv is None and info.cat == "value":
        conv = f"to_{info.snake}"
    if conv is not None:
        return [f"let result = {rv}.{conv}()",
                f"{rv}.dispose()",
                "result"]
    if info.cat == "class":
        return [f"let result = {info.cls}::from_gd({rv}.to_object())",
                f"{rv}.dispose()",
                "result"]
    raise AssertionError(info.cat)


# ---------------------------------------------------------------------------
# Class / utility method generation

GODOT_VERSION = ""  # filled in by main() from the API dump header

MBT_HEADER = """///|
/// Generated by bindgen/bindgen.py from bindgen/data/extension_api.json.
/// {version}. Do not edit by hand.
"""


def note_enum_usage(stats, raw_type, info, kind):
    """Count how an enum-typed argument/return was represented in the
    generated signature: typed enum, Int64 fallback (constants), or
    Int64 bitfield. `kind` is "arguments" or "returns"."""
    if stats is None:
        return
    if info.cat == "enumtyped":
        stats[f"typed_{kind}"] += 1
    elif raw_type.startswith("bitfield::"):
        stats[f"bitfield_{kind}"] += 1
    elif raw_type.startswith("enum::"):
        stats[f"fallback_{kind}"] += 1


def classify_enum(values, is_bitfield, type_name):
    """How an enum is represented: "enum" (MoonBit enum type),
    "bitfield" (Int64 + constants), or "constants" (Int64 fallback).
    Mirrors the decision handle_enum makes in main()."""
    if is_bitfield:
        return "bitfield"
    if type_name in RESERVED_TYPE_NAMES:
        return "constants"
    return "constants" if enum_issues(values) else "enum"


def unique_result_name(base, taken):
    """Pick a result variable name that does not collide with any
    argument-derived variable in `taken` (e.g. an argument called `ret`
    produces `ret_variant` / `ret_storage`)."""
    name = base
    while name in taken:
        name = "call_" + name
    return name


def gen_method(class_name, m, class_names, builtin_names, enums=None,
               sig_stats=None):
    """Generate one class method.

    Returns (lines, route) where route is 'ptrcall' | 'variant', or
    (None, reason) when the method is skipped.
    """
    args = m.get("arguments", [])
    infos = []
    raw_types = []
    for a in args:
        infos.append(map_godot_type(a["type"], class_names, builtin_names,
                                    enums))
        raw_types.append(a["type"])
    if "return_value" in m:
        ret_info = map_godot_type(m["return_value"]["type"],
                                   class_names, builtin_names, enums)
        raw_types.append(m["return_value"]["type"])
    else:
        ret_info = GT("Unit", "unit")
    for t, info in zip(raw_types, infos + [ret_info]):
        if info.cat == "pointer":
            return None, (f"pointer type '{t}' has no storage/Variant "
                          f"conversion in the core/raw contract"), None
        if info.cat == "unknown":
            return None, f"unmappable type '{t}'", None
    for a, info in zip(args, infos):
        note_enum_usage(sig_stats, a["type"], info, "arguments")
    if "return_value" in m:
        note_enum_usage(sig_stats, m["return_value"]["type"], ret_info,
                        "returns")
    is_vararg = bool(m.get("is_vararg"))
    variant_route = (
        is_vararg
        or any(i.cat in ("variant", "enum") for i in infos + [ret_info])
        or any(t.startswith("typedarray::") for t in raw_types)
    )
    used = {"self", "bind", "ret_storage", "ret_variant", "call_args",
            "result"}
    params = []
    pnames = []
    for a, info in zip(args, infos):
        p = sanitize_ident(a["name"], used)
        pnames.append(p)
        params.append(f"{p} : {info.mb}")
    if is_vararg:
        params.append("rest : Array[@core.Variant]")
    taken_vars = {f"{p}_variant" for p in pnames} | \
        {f"{p}_storage" for p in pnames}
    rv_name = unique_result_name("ret_variant", taken_vars)
    rs_name = unique_result_name("ret_storage", taken_vars)
    is_static = bool(m.get("is_static"))
    if is_static:
        sig = (f"pub fn {class_name}::{m['name']}({', '.join(params)})"
               f" -> {ret_info.mb} {{")
    else:
        all_params = [f"self : {class_name}"] + params
        sig = (f"pub fn {class_name}::{m['name']}({', '.join(all_params)})"
               f" -> {ret_info.mb} {{")
    obj_expr = "@raw.RawPtr::null()" if is_static else "self.obj.raw_ptr()"
    lines = [sig]
    lines.append(
        f"  let bind = @raw.get_method_bind(\"{class_name}\", "
        f"\"{m['name']}\", {i64_literal(m['hash'])})")
    if variant_route:
        pre, ptrs, disposes = [], [], []
        for info, p in zip(infos, pnames):
            a_pre, a_ptr, a_dis = variant_arg(info, p, p)
            pre += a_pre
            ptrs.append(a_ptr)
            if a_dis:
                disposes.append(f"{p}_variant.dispose()")
        lines += ["  " + x for x in pre]
        if is_vararg:
            lines.append(
                f"  let call_args : Array[@raw.RawPtr] = [{', '.join(ptrs)}]")
            lines.append("  for v in rest {")
            lines.append("    call_args.push(v.raw_ptr())")
            lines.append("  }")
            args_expr = "call_args"
        else:
            args_expr = f"[{', '.join(ptrs)}]"
        lines.append(f"  let {rv_name} = @core.Variant::nil()")
        lines.append(
            f"  let _ = @raw.method_bind_call(bind, {obj_expr}, "
            f"{args_expr}, {rv_name}.raw_ptr())")
        lines += ["  " + x for x in disposes]
        lines += ["  " + x for x in variant_return(ret_info, rv_name)]
    else:
        pre, ptrs, post = [], [], []
        for info, p in zip(infos, pnames):
            a_pre, a_ptr, a_post = ptrcall_arg(info, p, p)
            pre += a_pre
            ptrs.append(a_ptr)
            post += a_post
        lines += ["  " + x for x in pre]
        lines.append(
            f"  let {rs_name} : FixedArray[Byte] = FixedArray::make("
            f"{storage_size_expr(ret_info)}, 0)")
        lines.append(
            f"  @raw.method_bind_ptrcall(bind, {obj_expr}, "
            f"[{', '.join(ptrs)}], {rs_name})")
        lines += ["  " + x for x in post]
        lines += ["  " + x for x in ptrcall_return(ret_info, rs_name)]
    lines.append("}")
    meta = {
        "fn": m["name"],
        "params": list(zip(pnames, [i.mb for i in infos])),
        "ret": ret_info.mb,
        "static": is_static,
        "vararg": is_vararg,
    }
    return lines, ("variant" if variant_route else "ptrcall"), meta


def gen_class(cls, class_names, builtin_names, singleton_names,
              signal_ctor_index, stats, enums=None, sig_stats=None,
              method_index=None, parents=None):
    """Generate the wrapper for one class. Returns list of lines."""
    name = cls["name"]
    out = []
    out.append("///|")
    out.append(f"pub struct {name} {{")
    out.append("  obj : @core.Gd")
    out.append("}")
    out.append("")
    out.append("///|")
    out.append(f"pub fn {name}::from_gd(gd : @core.Gd) -> {name} {{")
    out.append("  { obj: gd }")
    out.append("}")
    out.append("")
    out.append("///|")
    out.append(f"pub fn {name}::gd(self : {name}) -> @core.Gd {{")
    out.append("  self.obj")
    out.append("}")
    parent = cls.get("inherits")
    if parent:
        out.append("")
        out.append("///|")
        out.append(
            f"pub fn {name}::as_{snake_case(parent)}(self : {name}) "
            f"-> {parent} {{")
        out.append(f"  {parent}::from_gd(self.obj)")
        out.append("}")
    if name in singleton_names:
        out.append("")
        out.append("///|")
        out.append(f"pub fn {name}::singleton() -> {name} {{")
        out.append(
            f"  {name}::from_gd(@core.Gd::from_raw_ptr("
            f"@raw.global_get_singleton(\"{singleton_names[name]}\")))")
        out.append("}")
        stats["singletons_generated"] += 1
    reserved = {"from_gd", "gd", "singleton"}
    if parent:
        reserved.add(f"as_{snake_case(parent)}")
    for s in cls.get("signals", []):
        reserved.add(f"signal_{s['name']}")
    method_meta = {}
    for m in cls.get("methods", []):
        stats["methods_total"] += 1
        if m["name"] in reserved:
            stats["methods_skipped"].append({
                "class": name, "method": m["name"],
                "reason": "name collides with a generated helper function"})
            continue
        lines, route, meta = gen_method(name, m, class_names, builtin_names,
                                        enums, sig_stats)
        if lines is None:
            stats["methods_skipped"].append({
                "class": name, "method": m["name"], "reason": route})
            continue
        method_meta[m["name"]] = meta
        if route == "ptrcall":
            stats["methods_ptrcall"] += 1
        else:
            stats["methods_variant"] += 1
        out.append("")
        out.append("///|")
        out += lines
    for s in cls.get("signals", []):
        out.append("")
        out.append("///|")
        out.append(
            f"pub fn {name}::signal_{s['name']}(self : {name}) "
            f"-> @core.Signal {{")
        out.append(
            "  let obj_storage = @core.encode_object_storage(self.obj)")
        out.append(
            f"  let name_variant = @core.Variant::from_string(\"{s['name']}\")")
        out.append(
            "  let name_storage : FixedArray[Byte] = FixedArray::make("
            "@raw.type_storage_size(@core.VARIANT_TYPE_STRING_NAME), 0)")
        out.append(
            "  @raw.variant_to_storage(name_variant.raw_ptr(), "
            "@core.VARIANT_TYPE_STRING_NAME, name_storage)")
        out.append("  name_variant.dispose()")
        out.append(
            "  let out_storage : FixedArray[Byte] = FixedArray::make("
            "@raw.type_storage_size(@core.VARIANT_TYPE_SIGNAL), 0)")
        out.append(
            f"  let _ = @raw.builtin_construct(@core.VARIANT_TYPE_SIGNAL, "
            f"{signal_ctor_index}, [@raw.storage_ptr(obj_storage), "
            f"@raw.storage_ptr(name_storage)], out_storage)")
        out.append("  @core.Signal::from_storage(out_storage)")
        out.append("}")
        stats["signals_generated"] += 1
    # ---- property accessors: field-style wrappers around the getter.
    # Rules (recorded in bindgen/report.json): the getter must be a
    # generated, non-static, non-variadic method of this class or one
    # of its ancestors (the call goes through the as_<parent> chain);
    # the property name must be usable verbatim as a MoonBit function
    # name and must not collide with any other generated function of
    # the class. Indexed properties take the getter's arguments as-is.
    used_names = set(reserved) | {mt["fn"] for mt in method_meta.values()}
    for prop in cls.get("properties", []):
        stats["accessors_total"] += 1
        pname = prop["name"]

        def skip_accessor(reason):
            stats["accessors_skipped"].append({
                "class": name, "property": pname, "reason": reason})

        getter = prop.get("getter")
        if not getter:
            skip_accessor("property has no getter")
            continue
        meta = method_meta.get(getter)
        owner = name
        chain = []
        if meta is None and method_index is not None and parents is not None:
            anc = parents.get(name)
            while anc is not None:
                chain.append(anc)
                entry = method_index.get(anc, {}).get(getter)
                if entry is not None:
                    owner, meta = anc, entry
                    break
                anc = parents.get(anc)
        if meta is None:
            skip_accessor("getter method was not generated for this "
                          "class or its ancestors")
            continue
        if meta["static"]:
            skip_accessor("getter is static")
            continue
        if meta["vararg"]:
            skip_accessor("getter is variadic")
            continue
        if sanitize_ident(pname, set()) != pname:
            skip_accessor("property name is not a plain MoonBit "
                          "identifier")
            continue
        if pname in used_names:
            skip_accessor("name collides with a generated method or "
                          "helper")
            continue
        used_names.add(pname)
        params = ", ".join([f"self : {name}"] +
                           [f"{pn} : {pt}" for pn, pt in meta["params"]])
        call_args = ", ".join(pn for pn, _ in meta["params"])
        recv = "self"
        for anc in chain:
            recv = f"{recv}.as_{snake_case(anc)}()"
        out.append("")
        out.append("///|")
        out.append(f"pub fn {name}::{pname}({params}) -> {meta['ret']} {{")
        out.append(f"  {recv}.{meta['fn']}({call_args})")
        out.append("}")
        stats["accessors_generated"] += 1
    return out


def gen_utility(u, class_names, builtin_names, stats, enums=None,
                sig_stats=None):
    """Generate one utility function. Returns lines or (None, reason)."""
    args = u.get("arguments", [])
    infos = [map_godot_type(a["type"], class_names, builtin_names,
                            enums)
             for a in args]
    ret_raw = u.get("return_type") or "void"
    ret_info = map_godot_type(ret_raw, class_names, builtin_names, enums)
    for a, info in zip(args, infos):
        note_enum_usage(sig_stats, a["type"], info, "arguments")
    note_enum_usage(sig_stats, ret_raw, ret_info, "returns")
    raw_types = [a["type"] for a in args] + [ret_raw]
    for t, info in zip(raw_types, infos + [ret_info]):
        if info.cat == "pointer":
            return None, (f"pointer type '{t}' has no storage/Variant "
                          f"conversion in the core/raw contract")
        if info.cat == "unknown":
            return None, f"unmappable type '{t}'"
    is_vararg = bool(u.get("is_vararg"))
    variant_flavoured = (
        is_vararg
        or any(i.cat == "variant" for i in infos + [ret_info]))
    used = {"bind", "ret_storage", "ret_variant", "call_args", "result"}
    params, pnames = [], []
    for a, info in zip(args, infos):
        p = sanitize_ident(a["name"], used)
        pnames.append(p)
        params.append(f"{p} : {info.mb}")
    if is_vararg:
        params.append("rest : Array[@core.Variant]")
    taken_vars = {f"{p}_variant" for p in pnames} | \
        {f"{p}_storage" for p in pnames}
    rs_name = unique_result_name("ret_storage", taken_vars)
    lines = [
        f"pub fn utility_{u['name']}({', '.join(params)}) "
        f"-> {ret_info.mb} {{"]
    call = f"@raw.call_utility(\"{u['name']}\", {i64_literal(u['hash'])}"
    if variant_flavoured:
        pre, ptrs, disposes = [], [], []
        for info, p in zip(infos, pnames):
            if info.cat == "variant":
                ptrs.append(f"{p}.raw_ptr()")
            elif is_vararg:
                a_pre, a_ptr, a_dis = variant_arg(info, p, p)
                pre += a_pre
                ptrs.append(a_ptr)
                if a_dis:
                    disposes.append(f"{p}_variant.dispose()")
            else:
                a_pre, a_ptr, a_post = ptrcall_arg(info, p, p)
                pre += a_pre
                ptrs.append(a_ptr)
                disposes += a_post
        lines += ["  " + x for x in pre]
        if is_vararg:
            lines.append(
                f"  let call_args : Array[@raw.RawPtr] = [{', '.join(ptrs)}]")
            lines.append("  for v in rest {")
            lines.append("    call_args.push(v.raw_ptr())")
            lines.append("  }")
            args_expr = "call_args"
        else:
            args_expr = f"[{', '.join(ptrs)}]"
        lines.append(
            f"  let {rs_name} : FixedArray[Byte] = FixedArray::make("
            f"{VARIANT_STORAGE_SIZE}, 0)")
        lines.append(f"  let _ = {call}, {args_expr}, {rs_name})")
        lines += ["  " + x for x in disposes]
        lines.append(
            "  let ret_variant = @core.Variant::from_raw("
            f"@raw.variant_new_copy(@raw.storage_ptr({rs_name})))")
        lines += ["  " + x for x in variant_return(ret_info)]
        route = "variant"
    else:
        pre, ptrs, post = [], [], []
        for info, p in zip(infos, pnames):
            a_pre, a_ptr, a_post = ptrcall_arg(info, p, p)
            pre += a_pre
            ptrs.append(a_ptr)
            post += a_post
        lines += ["  " + x for x in pre]
        lines.append(
            f"  let {rs_name} : FixedArray[Byte] = FixedArray::make("
            f"{storage_size_expr(ret_info)}, 0)")
        lines.append(f"  let _ = {call}, [{', '.join(ptrs)}], {rs_name})")
        lines += ["  " + x for x in post]
        lines += ["  " + x for x in ptrcall_return(ret_info, rs_name)]
        route = "ptrcall"
    lines.append("}")
    return lines, route


# ---------------------------------------------------------------------------
# Interface forwarders (raw/gen_interface.mbt + raw/gen_interface_stub.c)

C_EXACT_MB = {
    "void": "Unit",
    "GDExtensionBool": "Bool",
    "int64_t": "Int64",
    "GDExtensionInt": "Int64",
    "uint64_t": "UInt64",
    "size_t": "UInt64",
    "GDObjectInstanceID": "UInt64",
    "int32_t": "Int32",
    "uint32_t": "UInt32",
    "int": "Int32",
    "double": "Double",
    "float": "Float",
    "char32_t": "UInt32",
}
MB_ABI_C = {
    "Unit": "void",
    "Bool": "int32_t",
    "Int64": "int64_t",
    "UInt64": "uint64_t",
    "Int32": "int32_t",
    "UInt32": "uint32_t",
    "Double": "double",
    "Float": "float",
    "Bytes": "const void *",
    "RawPtr": "void *",
}


def map_c_type(t, type_entries, seen=frozenset()):
    """Map a C type from gdextension_interface.json to a MoonBit FFI type.

    Returns None when the type cannot be expressed in MoonBit FFI
    (a struct passed by value).
    """
    ts = t.strip()
    if ts in ("const char*", "char*"):
        return "Bytes"
    if "*" in ts:
        return "RawPtr"
    if ts in C_EXACT_MB:
        return C_EXACT_MB[ts]
    entry = type_entries.get(ts)
    if entry is None:
        return None
    kind = entry["kind"]
    if kind == "enum":
        return "Int32"
    if kind in ("function", "handle"):
        return "RawPtr"
    if kind == "alias":
        if ts in seen:
            return None
        return map_c_type(entry["type"], type_entries, seen | {ts})
    # struct passed by value: not expressible
    return None


def gen_interface(iface, type_entries, stats):
    mbt = [MBT_HEADER.rstrip("\n")]
    c = ["""/* Generated by bindgen/bindgen.py from
 * bindgen/data/gdextension_interface.json. Do not edit by hand.
 *
 * One forwarder per GDExtension interface function. The real function
 * pointers are loaded in bulk by gmb_gen_load(); until then every
 * forwarder returns a safe default value.
 */
#include "../host/gdextension_interface.h"

#include <stddef.h>
#include <stdint.h>
"""]
    # Interface functions that raw/raw_stub.c implements by hand (they
    # need custom logic, e.g. error handling) must not get a generated
    # C forwarder: the duplicate symbol would fail the link as soon as
    # any generated-only forwarder pulls this file into the link.
    handwritten = set()
    stub_path = ROOT / "raw" / "raw_stub.c"
    if stub_path.exists():
        handwritten = set(re.findall(
            r"(?m)^[A-Za-z_][\w \*]*?\b(gmb_[a-z0-9_]+)\s*\(",
            stub_path.read_text()))
    stats["interface_handwritten"] = []
    forwards = []
    for f in iface:
        name = f["name"]
        args = f.get("arguments", [])
        ret_raw = f.get("return_value", {}).get("type", "void")
        mb_args = []
        skip_reason = None
        for a in args:
            mb = map_c_type(a["type"], type_entries)
            if mb is None:
                skip_reason = (f"argument '{a['name']}' of type "
                               f"'{a['type']}' cannot be expressed in "
                               f"MoonBit FFI (struct passed by value or "
                               f"unknown type)")
                break
            mb_args.append(mb)
        mb_ret = None
        if skip_reason is None:
            mb_ret = map_c_type(ret_raw, type_entries)
            if mb_ret is None:
                skip_reason = (f"return type '{ret_raw}' cannot be "
                               f"expressed in MoonBit FFI (struct passed "
                               f"by value or unknown type)")
        if skip_reason is not None:
            stats["interface_skipped"].append(
                {"name": name, "reason": skip_reason})
            continue
        stats["interface_generated"] += 1
        if f"gmb_{name}" in handwritten:
            stats["interface_handwritten"].append(name)
        # ---- MoonBit declaration
        used = set()
        params, borrows = [], []
        for a, mb in zip(args, mb_args):
            p = sanitize_ident(a["name"], used)
            params.append(f"{p} : {mb}")
            if mb in ("Bytes", "RawPtr"):
                borrows.append(p)
        mbt.append("")
        mbt.append("///|")
        if borrows:
            mbt.append(f"#borrow({', '.join(borrows)})")
        mbt.append(
            f"pub extern \"C\" fn gen_{name}({', '.join(params)}) "
            f"-> {mb_ret} = \"gmb_{name}\"")
        # ---- C forwarder (skipped for handwritten functions)
        if f"gmb_{name}" in handwritten:
            continue
        c_ret = ret_raw
        c_arg_sig = ", ".join(
            f"{a['type']} {a['name']}" for a in args) or "void"
        forwards.append(
            f"static {c_ret} (*fp_{name})({c_arg_sig});")
        abi_ret = MB_ABI_C[mb_ret]
        # The C parameter names reuse the sanitized MoonBit names so the
        # two sides stay in lockstep; compute them in the same order.
        used2 = set()
        c_params = []
        call_args = []
        for a, mb in zip(args, mb_args):
            p = sanitize_ident(a["name"], used2)
            c_params.append(f"{MB_ABI_C[mb]} {p}")
            call_args.append(f"({a['type']}){p}")
        abi_params = ", ".join(c_params) or "void"
        body = [f"{abi_ret} gmb_{name}({abi_params}) {{"]
        call = f"fp_{name}({', '.join(call_args)})"
        if mb_ret == "Unit":
            body.append(f"    if (fp_{name} != NULL) {{")
            body.append(f"        {call};")
            body.append("    }")
        else:
            default = "0.0" if mb_ret in ("Double", "Float") else \
                "NULL" if mb_ret == "RawPtr" else "0"
            body.append(f"    if (fp_{name} == NULL) {{")
            body.append(f"        return {default};")
            body.append("    }")
            body.append(f"    return ({abi_ret}){call};")
        body.append("}")
        forwards.append("\n".join(body))
    mbt.append("")
    mbt.append("///|")
    mbt.append("#borrow(get_proc_address)")
    mbt.append(
        "pub extern \"C\" fn gen_load(get_proc_address : RawPtr) "
        "-> Unit = \"gmb_gen_load\"")
    c.append("\n\n".join(forwards))
    c.append("""
static void *gmb_load_one(void *get_proc_address, const char *name) {
    GDExtensionInterfaceGetProcAddress gpa =
        (GDExtensionInterfaceGetProcAddress)get_proc_address;
    return (void *)gpa(name);
}

void gmb_gen_load(void *get_proc_address) {
    if (get_proc_address == NULL) {
        return;
    }""")
    for f in iface:
        if any(s["name"] == f["name"] for s in stats["interface_skipped"]):
            continue
        if f"gmb_{f['name']}" in handwritten:
            continue
        args = f.get("arguments", [])
        ret_raw = f.get("return_value", {}).get("type", "void")
        c_arg_sig = ", ".join(
            f"{a['type']} {a['name']}" for a in args) or "void"
        c.append(
            f"    fp_{f['name']} = ({ret_raw} (*)({c_arg_sig}))"
            f"gmb_load_one(get_proc_address, \"{f['name']}\");")
    c.append("}")
    return "\n".join(mbt) + "\n", "\n".join(c) + "\n"


# ---------------------------------------------------------------------------
# Enums and constants

def enum_issues(values):
    issues = []
    vals = [v["value"] for v in values]
    if any(v < 0 for v in vals):
        issues.append("negative value (MoonBit enum tags cannot be "
                      "negative)")
    if any(v > 2147483647 for v in vals):
        issues.append("value exceeds the Int32 enum tag range")
    if len(set(vals)) != len(vals):
        issues.append("duplicate values (aliases) cannot be expressed "
                      "as MoonBit enum constructors")
    for v in values:
        if not re.match(r"^[A-Z_][A-Za-z0-9_]*$", v["name"]):
            issues.append(f"value name '{v['name']}' is not a valid "
                          f"MoonBit constructor name")
            break
    return issues


class ConstantPool:
    def __init__(self):
        self.lines = []
        self.used = {}
        self.renamed = []

    def add(self, name, value):
        final = name
        if final in self.used:
            n = 2
            while f"{name}_{n}" in self.used:
                n += 1
            final = f"{name}_{n}"
            self.renamed.append({"from": name, "to": final})
        self.used[final] = value
        self.lines.append(f"pub const {final} : Int64 = {i64_literal(value)}")
        return final


# ---------------------------------------------------------------------------
# Builtin wrappers for the types core does not hand-write


def gen_builtins(builtin_classes, stats):
    remaining = [b for b in builtin_classes
                 if b["name"] not in HANDWRITTEN_BUILTINS]
    generated = [b for b in remaining
                 if b["name"] not in PRIMITIVE_BUILTINS]
    stats["builtins_total"] = len(builtin_classes)
    stats["builtins_handwritten"] = len(
        [b for b in builtin_classes if b["name"] in HANDWRITTEN_BUILTINS])
    stats["builtins_primitive"] = [b["name"] for b in remaining
                                   if b["name"] in PRIMITIVE_BUILTINS]
    stats["builtins_generated"] = len(generated)
    lines = ["""///|
/// Generated by bindgen/bindgen.py from bindgen/data/extension_api.json.
/// {version}. Do not edit by hand.
///
/// Every builtin class in extension_api.json is either hand-written in
/// this package (see bindgen/README.md for the list) or is one of the
/// primitive types Nil / bool / int / float, which map directly onto
/// MoonBit primitives. No builtin class remains for generated
/// StorageValue wrappers, so this file intentionally contains no code.
"""]
    return "\n".join(lines), generated


# ---------------------------------------------------------------------------
# Main


def main():
    global GODOT_VERSION, MBT_HEADER
    api = json.loads((DATA / "extension_api.json").read_text())
    GODOT_VERSION = api["header"]["version_full_name"]
    MBT_HEADER = MBT_HEADER.format(version=GODOT_VERSION)
    iface_doc = json.loads(
        (DATA / "gdextension_interface.json").read_text())
    classes = sorted(api["classes"], key=lambda c: c["name"])
    class_names = {c["name"] for c in classes}
    builtin_classes = api["builtin_classes"]
    builtin_names = {b["name"] for b in builtin_classes}
    type_entries = {t["name"]: t for t in iface_doc["types"]}
    singleton_names = {s["type"]: s["name"] for s in api["singletons"]}
    signal_ctor_index = None
    for b in builtin_classes:
        if b["name"] == "Signal":
            for ctor in b["constructors"]:
                tys = [a["type"] for a in ctor.get("arguments", [])]
                if tys == ["Object", "StringName"]:
                    signal_ctor_index = ctor["index"]
    assert signal_ctor_index is not None

    stats = {
        "methods_total": 0, "methods_ptrcall": 0, "methods_variant": 0,
        "methods_skipped": [], "signals_generated": 0,
        "singletons_generated": 0,
        "interface_generated": 0, "interface_skipped": [],
        "accessors_total": 0, "accessors_generated": 0,
        "accessors_skipped": [],
    }
    sig_stats = {
        "typed_arguments": 0, "typed_returns": 0,
        "fallback_arguments": 0, "fallback_returns": 0,
        "bitfield_arguments": 0, "bitfield_returns": 0,
    }
    # Enum registry: Godot type suffix ("Node.ProcessMode",
    # "Variant.Type") -> (MoonBit type name, representation kind).
    # Built before class generation so method signatures can use the
    # generated enum types.
    enum_registry = {}
    for e in api["global_enums"]:
        tn = e["name"].replace(".", "")
        enum_registry[e["name"]] = (
            tn, classify_enum(e["values"], e["is_bitfield"], tn))
    for cls in classes:
        for e in cls.get("enums", []):
            tn = f"{cls['name']}{e['name'].replace('.', '')}"
            enum_registry[f"{cls['name']}.{e['name']}"] = (
                tn, classify_enum(e["values"], e["is_bitfield"], tn))
    report = {
        "generator": "bindgen/bindgen.py",
        "godot_version": api["header"]["version_full_name"],
        "variant_type_ids": VARIANT_TYPE_IDS,
    }

    # ---- raw interface
    mbt_text, c_text = gen_interface(iface_doc["interface"],
                                     type_entries, stats)
    (ROOT / "raw" / "gen_interface.mbt").write_text(mbt_text)
    (ROOT / "raw" / "gen_interface_stub.c").write_text(c_text)
    report["interface"] = {
        "total": len(iface_doc["interface"]),
        "generated": stats["interface_generated"],
        "skipped": stats["interface_skipped"],
        # MoonBit declarations are generated for these too, but the C
        # forwarder is handwritten in raw/raw_stub.c and is therefore
        # not emitted into raw/gen_interface_stub.c.
        "handwritten_c": stats["interface_handwritten"],
    }

    # Method index for property accessors whose getter is inherited:
    # class name -> {Godot method name -> signature meta}. Methods are
    # generated a second time inside gen_class; the index pass only
    # harvests metas (sig_stats=None, so nothing is double counted).
    parents = {c["name"]: c.get("inherits") for c in classes}
    method_index = {}
    for c in classes:
        reserved_i = {"from_gd", "gd", "singleton"}
        if c.get("inherits"):
            reserved_i.add(f"as_{snake_case(c['inherits'])}")
        for sg in c.get("signals", []):
            reserved_i.add(f"signal_{sg['name']}")
        entry = {}
        for m in c.get("methods", []):
            if m["name"] in reserved_i:
                continue
            _, _, meta = gen_method(c["name"], m, class_names,
                                    builtin_names, enum_registry, None)
            if meta is not None:
                entry[m["name"]] = meta
        method_index[c["name"]] = entry

    # ---- classes, bucketed by first letter (subdivided when large)
    buckets = {}
    for cls in classes:
        buckets.setdefault(cls["name"][0].upper(), []).append(cls)

    def bucket_methods(members):
        return sum(len(c.get("methods", [])) for c in members)

    file_map = {}  # filename -> [class lines]
    for letter, members in sorted(buckets.items()):
        if bucket_methods(members) > 1400 and len(members) > 1:
            sub = {}
            for cls in members:
                key = cls["name"][1].lower() if len(cls["name"]) > 1 else "_"
                sub.setdefault(key, []).append(cls)
            for key, sub_members in sorted(sub.items()):
                fname = f"gen_classes_{letter.lower()}{key}.mbt"
                file_map[fname] = sub_members
        else:
            file_map[f"gen_classes_{letter.lower()}.mbt"] = members
    # Remove stale generated class files from previous runs.
    api_dir = ROOT / "api"
    for old in api_dir.glob("gen_classes_*.mbt"):
        old.unlink()
    for fname, members in sorted(file_map.items()):
        out = [MBT_HEADER.rstrip("\n")]
        for cls in members:
            out.append("")
            out += gen_class(cls, class_names, builtin_names,
                             singleton_names, signal_ctor_index, stats,
                             enum_registry, sig_stats, method_index,
                             parents)
        (api_dir / fname).write_text("\n".join(out) + "\n")
    report["classes"] = {
        "total": len(classes),
        "generated": len(classes),
        "files": sorted(file_map.keys()),
    }
    report["class_methods"] = {
        "total": stats["methods_total"],
        "generated": stats["methods_ptrcall"] + stats["methods_variant"],
        "ptrcall": stats["methods_ptrcall"],
        "variant": stats["methods_variant"],
        "skipped": stats["methods_skipped"],
    }
    report["signals"] = {"generated": stats["signals_generated"]}
    report["enum_signatures"] = {
        "typed_enum_types": sum(
            1 for _, kind in enum_registry.values() if kind == "enum"),
        "fallback_enums": sum(
            1 for _, kind in enum_registry.values()
            if kind == "constants"),
        "bitfield_enums": sum(
            1 for _, kind in enum_registry.values()
            if kind == "bitfield"),
        **sig_stats,
        "note": "typed_* use the generated MoonBit enum type in "
                "signatures and convert to Int64 at the ptrcall / "
                "Variant boundary; fallback_* belong to enums that "
                "were generated as Int64 constants; bitfield_* are "
                "Int64 by design (flags compose with bitwise ops) "
                "with generated constants for each flag.",
    }
    report["property_accessors"] = {
        "total": stats["accessors_total"],
        "generated": stats["accessors_generated"],
        "skipped": stats["accessors_skipped"],
        "rules": "Accessor is generated only when the property has a "
                 "getter that was generated as a non-static, "
                 "non-variadic method of the same class or one of its "
                 "ancestors, the property "
                 "name is a plain MoonBit identifier, and it does not "
                 "collide with another generated function of the "
                 "class. Indexed properties take the getter's "
                 "arguments. Setters are not wrapped: set_<name> "
                 "methods are already generated.",
    }
    report["singletons"] = {
        "total": len(api["singletons"]),
        "generated": stats["singletons_generated"],
    }

    # ---- utility functions
    util_stats = {"ptrcall": 0, "variant": 0, "skipped": []}
    out = [MBT_HEADER.rstrip("\n")]
    for u in api["utility_functions"]:
        lines, route = gen_utility(u, class_names, builtin_names,
                                    util_stats, enum_registry, sig_stats)
        if lines is None:
            util_stats["skipped"].append(
                {"name": u["name"], "reason": route})
            continue
        util_stats[route] += 1
        out.append("")
        out.append("///|")
        out += lines
    (api_dir / "gen_utility.mbt").write_text("\n".join(out) + "\n")
    report["utility"] = {
        "total": len(api["utility_functions"]),
        "generated": util_stats["ptrcall"] + util_stats["variant"],
        "ptrcall": util_stats["ptrcall"],
        "variant": util_stats["variant"],
        "skipped": util_stats["skipped"],
    }

    # ---- enums + constants
    pool = ConstantPool()
    enum_lines = [MBT_HEADER.rstrip("\n")]
    enum_report = {"total": 0, "as_enum": 0, "as_constants": 0,
                   "bitfield_as_constants": 0, "fallback": []}
    for cst in api["global_constants"]:
        pool.add(cst["name"], cst["value"])
    for cls in classes:
        for cst in cls.get("constants", []):
            pool.add(f"{screaming(cls['name'])}_{cst['name']}",
                     cst["value"])

    def handle_enum(type_name, values, is_bitfield, owner):
        enum_report["total"] += 1
        issues = enum_issues(values)
        if type_name in RESERVED_TYPE_NAMES:
            issues.append(f"type name '{type_name}' is reserved in "
                          f"MoonBit and cannot be declared")
        if is_bitfield or issues:
            for v in values:
                pool.add(
                    f"{screaming(type_name)}_{v['name']}", v["value"])
            if is_bitfield:
                enum_report["bitfield_as_constants"] += 1
            else:
                enum_report["as_constants"] += 1
                enum_report["fallback"].append({
                    "enum": type_name, "owner": owner,
                    "reasons": issues})
            return
        enum_report["as_enum"] += 1
        enum_lines.append("")
        enum_lines.append("///|")
        enum_lines.append('#warnings("-unused_constructor")')
        enum_lines.append(f"pub enum {type_name} {{")
        for v in values:
            enum_lines.append(f"  {v['name']} = {v['value']}")
        enum_lines.append("}")
        # Int64 conversion used at the ptrcall / Variant boundary.
        # Unknown values map to the first constructor.
        enum_lines.append("")
        enum_lines.append("///|")
        enum_lines.append(
            f"pub fn {type_name}::to_int64(self : {type_name}) -> Int64 {{")
        enum_lines.append("  match self {")
        for v in values:
            enum_lines.append(
                f"    {v['name']} => {i64_literal(v['value'])}")
        enum_lines.append("  }")
        enum_lines.append("}")
        enum_lines.append("")
        enum_lines.append("///|")
        enum_lines.append(
            f"pub fn {type_name}::from_int64(value : Int64) "
            f"-> {type_name} {{")
        enum_lines.append("  match value {")
        for v in values:
            enum_lines.append(
                f"    {i64_literal(v['value'])} => {v['name']}")
        enum_lines.append(f"    _ => {values[0]['name']}")
        enum_lines.append("  }")
        enum_lines.append("}")

    for e in api["global_enums"]:
        # Some global enum names contain dots ("Variant.Type"); the
        # MoonBit type name drops them ("VariantType").
        handle_enum(e["name"].replace(".", ""), e["values"],
                    e["is_bitfield"], "global")
    for cls in classes:
        for e in cls.get("enums", []):
            handle_enum(f"{cls['name']}{e['name'].replace('.', '')}",
                        e["values"], e["is_bitfield"], cls["name"])
    (api_dir / "gen_enums.mbt").write_text("\n".join(enum_lines) + "\n")
    const_lines = [MBT_HEADER.rstrip("\n"), ""]
    for i, line in enumerate(pool.lines):
        if i:
            const_lines.append("")
            const_lines.append("///|")
        else:
            const_lines.append("///|")
        const_lines.append(line)
    (api_dir / "gen_constants.mbt").write_text(
        "\n".join(const_lines) + "\n")
    report["enums"] = enum_report
    report["constants"] = {
        "total": len(pool.lines),
        "renamed_collisions": pool.renamed,
    }

    # ---- builtins
    builtins_stats = {}
    text, _ = gen_builtins(builtin_classes, builtins_stats)
    (ROOT / "core" / "gen_builtins.mbt").write_text(text)
    report["builtins"] = {
        "total": builtins_stats["builtins_total"],
        "handwritten": builtins_stats["builtins_handwritten"],
        "generated": builtins_stats["builtins_generated"],
        "primitive_no_wrapper": builtins_stats["builtins_primitive"],
    }

    (ROOT / "bindgen" / "report.json").write_text(
        json.dumps(report, indent=2, ensure_ascii=False) + "\n")
    print(json.dumps({k: (v if not isinstance(v, dict) else
                          {kk: (vv if not isinstance(vv, list) else
                                f"<{len(vv)} entries>")
                           for kk, vv in v.items()})
                      for k, v in report.items()}, indent=2,
                     ensure_ascii=False))


if __name__ == "__main__":
    main()
