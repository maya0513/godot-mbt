/* godot-mbt raw layer: hand-written C bridge to the GDExtension interface.
 *
 * All GDExtension function pointers are loaded here from the
 * GDExtensionInterfaceGetProcAddress handed over by the host (godot_mbt.c)
 * via gmb_set_interface(). MoonBit code in the raw package calls the
 * gmb_* functions below through extern "C" declarations. Class/method/
 * property/callable trampolines dispatch back into MoonBit through the
 * gmb_dispatch_* exports provided by the bridge package.
 */
#include "moonbit.h"
#include "../host/gdextension_interface.h"

#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>

/* ---- MoonBit exports (bridge package) ------------------------------- */
#if defined(_WIN32)
/* MSVC has no weak externs. The dispatch entry points live in function
 * pointers that the host registers at initialize time via
 * gmb_set_dispatchers(); until then they are NULL. Test binaries link
 * the raw layer without the bridge package, and every call site guards
 * against NULL, on every platform. */
static int64_t (*gmb_dispatch_create)(int64_t class_id);
static void (*gmb_dispatch_free)(int64_t class_id, int64_t token);
static void (*gmb_dispatch_notification)(int64_t class_id, int64_t token,
                                          int32_t what, int32_t reversed);
static void (*gmb_dispatch_virtual)(int64_t token, int32_t vindex,
                                    void *args, void *ret);
static void (*gmb_dispatch_method)(int64_t class_id, int64_t token,
                                   int64_t method_index, void *args,
                                   int32_t argc, void *ret, void *error);
static int32_t (*gmb_dispatch_to_string)(int64_t class_id, int64_t token,
                                         void *ret_string_storage);
static void (*gmb_dispatch_bind)(int64_t class_id, int64_t token,
                                 void *obj);
static void (*gmb_dispatch_callable_call)(int64_t fn_id, void *args,
                                          int32_t argc, void *ret,
                                          void *error);
static void (*gmb_dispatch_callable_free)(int64_t fn_id);

void gmb_set_dispatchers(void *create, void *free_fn, void *notification,
                         void *virtual_fn, void *method, void *to_string,
                         void *bind, void *callable_call,
                         void *callable_free) {
  gmb_dispatch_create = (int64_t(*)(int64_t))create;
  gmb_dispatch_free = (void (*)(int64_t, int64_t))free_fn;
  gmb_dispatch_notification =
      (void (*)(int64_t, int64_t, int32_t, int32_t))notification;
  gmb_dispatch_virtual =
      (void (*)(int64_t, int32_t, void *, void *))virtual_fn;
  gmb_dispatch_method = (void (*)(int64_t, int64_t, int64_t, void *,
                                  int32_t, void *, void *))method;
  gmb_dispatch_to_string =
      (int32_t(*)(int64_t, int64_t, void *))to_string;
  gmb_dispatch_bind = (void (*)(int64_t, int64_t, void *))bind;
  gmb_dispatch_callable_call = (void (*)(int64_t, void *, int32_t,
                                         void *, void *))callable_call;
  gmb_dispatch_callable_free = (void (*)(int64_t))callable_free;
}

/* Generated interface forwarders loader (gen_interface_stub.c). */
extern void gmb_gen_load(void *get_proc_address);
#else
/* Weak: test binaries link the raw layer without the bridge package.
 * Every call site guards against NULL. */
__attribute__((weak)) extern int64_t gmb_dispatch_create(int64_t class_id);
__attribute__((weak)) extern void gmb_dispatch_free(int64_t class_id, int64_t token);
__attribute__((weak)) extern void gmb_dispatch_notification(int64_t class_id, int64_t token,
                                      int32_t what, int32_t reversed);
__attribute__((weak)) extern void gmb_dispatch_virtual(int64_t token, int32_t vindex, void *args,
                                 void *ret);
__attribute__((weak)) extern void gmb_dispatch_method(int64_t class_id, int64_t token,
                                int64_t method_index, void *args,
                                int32_t argc, void *ret, void *error);
__attribute__((weak)) extern int32_t gmb_dispatch_to_string(int64_t class_id, int64_t token,
                                      void *ret_string_storage);
__attribute__((weak)) extern void gmb_dispatch_bind(int64_t class_id, int64_t token, void *obj);
__attribute__((weak)) extern void gmb_dispatch_callable_call(int64_t fn_id, void *args,
                                       int32_t argc, void *ret, void *error);
__attribute__((weak)) extern void gmb_dispatch_callable_free(int64_t fn_id);

/* Generated interface forwarders loader (gen_interface_stub.c).
 * Weak fallback so the hand-written layer links before bindgen runs;
 * the generated strong symbol overrides it. */
__attribute__((weak)) void gmb_gen_load(void *get_proc_address) {
  (void)get_proc_address;
}
#endif

/* ---- Interface function pointers ------------------------------------ */
static GDExtensionInterfaceGetProcAddress g_gp = NULL;
static GDExtensionClassLibraryPtr g_lib = NULL;
static int g_loaded = 0;

static GDExtensionInterfaceGetGodotVersion g_get_godot_version;
static GDExtensionInterfaceMemAlloc g_mem_alloc;
static GDExtensionInterfaceMemFree g_mem_free;
static GDExtensionInterfaceVariantNewNil g_variant_new_nil;
static GDExtensionInterfaceVariantNewCopy g_variant_new_copy;
static GDExtensionInterfaceVariantDestroy g_variant_destroy;
static GDExtensionInterfaceVariantGetType g_variant_get_type;
static GDExtensionInterfaceVariantCall g_variant_call;
static GDExtensionInterfaceVariantEvaluate g_variant_evaluate;
static GDExtensionInterfaceVariantGetPtrBuiltinMethod g_variant_get_ptr_builtin_method;
static GDExtensionInterfaceVariantGetPtrConstructor g_variant_get_ptr_constructor;
static GDExtensionInterfaceVariantGetPtrDestructor g_variant_get_ptr_destructor;
static GDExtensionInterfaceVariantGetPtrOperatorEvaluator g_variant_get_ptr_operator_evaluator;
static GDExtensionInterfaceVariantGetPtrUtilityFunction g_variant_get_ptr_utility_function;
static GDExtensionInterfaceGetVariantFromTypeConstructor g_get_variant_from_type_constructor;
static GDExtensionInterfaceGetVariantToTypeConstructor g_get_variant_to_type_constructor;
static GDExtensionInterfaceStringNewWithUtf16CharsAndLen2 g_string_new_with_utf16;
static GDExtensionInterfaceStringToUtf16Chars g_string_to_utf16_chars;
static GDExtensionInterfaceStringToUtf8Chars g_string_to_utf8_chars;
static GDExtensionInterfaceStringNameNewWithUtf8CharsAndLen g_string_name_new_utf8;
static GDExtensionInterfaceClassdbGetMethodBind g_classdb_get_method_bind;
static GDExtensionInterfaceObjectMethodBindCall g_object_method_bind_call;
static GDExtensionInterfaceObjectMethodBindPtrcall g_object_method_bind_ptrcall;
static GDExtensionInterfaceClassdbConstructObject2 g_classdb_construct_object2;
static GDExtensionInterfaceObjectSetInstance g_object_set_instance;
static GDExtensionInterfaceObjectGetInstanceId g_object_get_instance_id;
static GDExtensionInterfaceObjectDestroy g_object_destroy;
static GDExtensionInterfaceGlobalGetSingleton g_global_get_singleton;
static GDExtensionInterfaceClassdbRegisterExtensionClass6 g_register_class6;
static GDExtensionInterfaceClassdbRegisterExtensionClassMethod g_register_method;
static GDExtensionInterfaceClassdbRegisterExtensionClassProperty g_register_property;
static GDExtensionInterfaceClassdbRegisterExtensionClassSignal g_register_signal;
static GDExtensionInterfaceClassdbUnregisterExtensionClass g_unregister_class;
static GDExtensionInterfaceCallableCustomCreate2 g_callable_custom_create2;
static GDExtensionInterfaceVariantGetPtrIndexedSetter g_variant_get_ptr_indexed_setter;
static GDExtensionInterfaceVariantGetPtrIndexedGetter g_variant_get_ptr_indexed_getter;
static GDExtensionInterfaceVariantGetPtrKeyedSetter g_variant_get_ptr_keyed_setter;
static GDExtensionInterfaceVariantGetPtrKeyedGetter g_variant_get_ptr_keyed_getter;
static GDExtensionInterfaceVariantGetPtrKeyedChecker g_variant_get_ptr_keyed_checker;
static GDExtensionInterfaceRefGetObject g_ref_get_object;
static GDExtensionInterfaceRefSetObject g_ref_set_object;

#define LOAD(name, type, str) \
  g_##name = (type)g_gp(str)

void gmb_set_interface(void *get_proc_address, void *library) {
  g_gp = (GDExtensionInterfaceGetProcAddress)get_proc_address;
  g_lib = (GDExtensionClassLibraryPtr)library;
  if (!g_gp) return;
  LOAD(get_godot_version, GDExtensionInterfaceGetGodotVersion, "get_godot_version");
  LOAD(mem_alloc, GDExtensionInterfaceMemAlloc, "mem_alloc");
  LOAD(mem_free, GDExtensionInterfaceMemFree, "mem_free");
  LOAD(variant_new_nil, GDExtensionInterfaceVariantNewNil, "variant_new_nil");
  LOAD(variant_new_copy, GDExtensionInterfaceVariantNewCopy, "variant_new_copy");
  LOAD(variant_destroy, GDExtensionInterfaceVariantDestroy, "variant_destroy");
  LOAD(variant_get_type, GDExtensionInterfaceVariantGetType, "variant_get_type");
  LOAD(variant_call, GDExtensionInterfaceVariantCall, "variant_call");
  LOAD(variant_evaluate, GDExtensionInterfaceVariantEvaluate, "variant_evaluate");
  LOAD(variant_get_ptr_builtin_method, GDExtensionInterfaceVariantGetPtrBuiltinMethod, "variant_get_ptr_builtin_method");
  LOAD(variant_get_ptr_constructor, GDExtensionInterfaceVariantGetPtrConstructor, "variant_get_ptr_constructor");
  LOAD(variant_get_ptr_destructor, GDExtensionInterfaceVariantGetPtrDestructor, "variant_get_ptr_destructor");
  LOAD(variant_get_ptr_operator_evaluator, GDExtensionInterfaceVariantGetPtrOperatorEvaluator, "variant_get_ptr_operator_evaluator");
  LOAD(variant_get_ptr_utility_function, GDExtensionInterfaceVariantGetPtrUtilityFunction, "variant_get_ptr_utility_function");
  LOAD(get_variant_from_type_constructor, GDExtensionInterfaceGetVariantFromTypeConstructor, "get_variant_from_type_constructor");
  LOAD(get_variant_to_type_constructor, GDExtensionInterfaceGetVariantToTypeConstructor, "get_variant_to_type_constructor");
  LOAD(string_new_with_utf16, GDExtensionInterfaceStringNewWithUtf16CharsAndLen2, "string_new_with_utf16_chars_and_len2");
  LOAD(string_to_utf16_chars, GDExtensionInterfaceStringToUtf16Chars, "string_to_utf16_chars");
  LOAD(string_to_utf8_chars, GDExtensionInterfaceStringToUtf8Chars, "string_to_utf8_chars");
  LOAD(string_name_new_utf8, GDExtensionInterfaceStringNameNewWithUtf8CharsAndLen, "string_name_new_with_utf8_chars_and_len");
  LOAD(classdb_get_method_bind, GDExtensionInterfaceClassdbGetMethodBind, "classdb_get_method_bind");
  LOAD(object_method_bind_call, GDExtensionInterfaceObjectMethodBindCall, "object_method_bind_call");
  LOAD(object_method_bind_ptrcall, GDExtensionInterfaceObjectMethodBindPtrcall, "object_method_bind_ptrcall");
  LOAD(classdb_construct_object2, GDExtensionInterfaceClassdbConstructObject2, "classdb_construct_object2");
  LOAD(object_set_instance, GDExtensionInterfaceObjectSetInstance, "object_set_instance");
  LOAD(object_get_instance_id, GDExtensionInterfaceObjectGetInstanceId, "object_get_instance_id");
  LOAD(object_destroy, GDExtensionInterfaceObjectDestroy, "object_destroy");
  LOAD(global_get_singleton, GDExtensionInterfaceGlobalGetSingleton, "global_get_singleton");
  LOAD(register_class6, GDExtensionInterfaceClassdbRegisterExtensionClass6, "classdb_register_extension_class6");
  LOAD(register_method, GDExtensionInterfaceClassdbRegisterExtensionClassMethod, "classdb_register_extension_class_method");
  LOAD(register_property, GDExtensionInterfaceClassdbRegisterExtensionClassProperty, "classdb_register_extension_class_property");
  LOAD(register_signal, GDExtensionInterfaceClassdbRegisterExtensionClassSignal, "classdb_register_extension_class_signal");
  LOAD(unregister_class, GDExtensionInterfaceClassdbUnregisterExtensionClass, "classdb_unregister_extension_class");
  LOAD(callable_custom_create2, GDExtensionInterfaceCallableCustomCreate2, "callable_custom_create2");
  LOAD(variant_get_ptr_indexed_setter, GDExtensionInterfaceVariantGetPtrIndexedSetter, "variant_get_ptr_indexed_setter");
  LOAD(variant_get_ptr_indexed_getter, GDExtensionInterfaceVariantGetPtrIndexedGetter, "variant_get_ptr_indexed_getter");
  LOAD(variant_get_ptr_keyed_setter, GDExtensionInterfaceVariantGetPtrKeyedSetter, "variant_get_ptr_keyed_setter");
  LOAD(variant_get_ptr_keyed_getter, GDExtensionInterfaceVariantGetPtrKeyedGetter, "variant_get_ptr_keyed_getter");
  LOAD(variant_get_ptr_keyed_checker, GDExtensionInterfaceVariantGetPtrKeyedChecker, "variant_get_ptr_keyed_checker");
  LOAD(ref_get_object, GDExtensionInterfaceRefGetObject, "ref_get_object");
  LOAD(ref_set_object, GDExtensionInterfaceRefSetObject, "ref_set_object");
  gmb_gen_load(get_proc_address);
  g_loaded = 1;
}

int32_t gmb_load_interface(void) { return g_loaded; }
int32_t gmb_interface_loaded(void) { return g_loaded; }

static GDExtensionGodotVersion g_version;
static int g_version_filled = 0;
static void fill_version(void) {
  if (!g_version_filled && g_get_godot_version) {
    g_get_godot_version(&g_version);
    g_version_filled = 1;
  }
}
int32_t gmb_version_major(void) { fill_version(); return (int32_t)g_version.major; }
int32_t gmb_version_minor(void) { fill_version(); return (int32_t)g_version.minor; }
int32_t gmb_version_patch(void) { fill_version(); return (int32_t)g_version.patch; }

/* ---- Small utilities ------------------------------------------------- */
void *gmb_identity_ptr(void *p) { return p; }
void *gmb_null_ptr_impl(void) { return NULL; }
int32_t gmb_ptr_is_null_impl(void *p) { return p == NULL ? 1 : 0; }

int32_t gmb_type_storage_size(int32_t type) {
  /* Godot 4 single-precision build storage sizes.
   * Type numbers follow GDExtensionVariantType in the 4.7 header. */
  switch (type) {
    case 0: return 0;   /* Nil */
    case 1: return 1;   /* Bool */
    case 2: return 8;   /* Int */
    case 3: return 8;   /* Float (ptrcall: double) */
    case 4:             /* String */
    case 21:            /* StringName */
    case 22:            /* NodePath */
    case 23:            /* RID */
    case 24:            /* Object */
    case 27:            /* Dictionary */
    case 28:            /* Array */
    case 29: case 30: case 31: case 32: case 33: case 34:
    case 35: case 36: case 37: case 38:  /* Packed*Array */
      return 8;
    case 5: case 6:     /* Vector2, Vector2i */
      return 8;
    case 25: case 26:   /* Callable, Signal */
      return 16;
    case 7: case 8:     /* Rect2, Rect2i */
    case 12:            /* Vector4 */
    case 13:            /* Vector4i */
    case 14:            /* Plane */
    case 15:            /* Quaternion */
    case 20:            /* Color */
      return 16;
    case 9: case 10:    /* Vector3, Vector3i */
      return 12;
    case 11:            /* Transform2D */
      return 24;
    case 16:            /* AABB */
      return 24;
    case 17:            /* Basis */
      return 36;
    case 18:            /* Transform3D */
      return 48;
    case 19:            /* Projection */
      return 64;
    default: return 8;
  }
}

/* Temporary StringName / String storage helpers (destroy after use). */
static void *tmp_string_name(const char *utf8, int32_t len) {
  void *storage = g_mem_alloc(8);
  g_string_name_new_utf8(storage, utf8, len);
  return storage;
}
static void del_string_name(void *storage) {
  GDExtensionPtrDestructor d = g_variant_get_ptr_destructor(GDEXTENSION_VARIANT_TYPE_STRING_NAME);
  if (d) d(storage);
  g_mem_free(storage);
}
static void *tmp_string_utf8(const char *utf8, int32_t len) {
  /* Build a Godot String from UTF-8 via char32 path is unavailable here;
   * use Variant conversion: create StringName-free path through
   * string_new_with_utf16 after UTF-8 decode in this helper. */
  void *storage = g_mem_alloc(8);
  /* Decode UTF-8 to UTF-16 stack buffer (names here are short). */
  uint16_t buf[1024];
  int32_t out = 0;
  int32_t i = 0;
  while (i < len && out < 1023) {
    unsigned char c = (unsigned char)utf8[i];
    uint32_t cp;
    if (c < 0x80) { cp = c; i += 1; }
    else if ((c & 0xE0) == 0xC0) { cp = ((c & 0x1F) << 6) | (utf8[i+1] & 0x3F); i += 2; }
    else if ((c & 0xF0) == 0xE0) { cp = ((c & 0x0F) << 12) | ((utf8[i+1] & 0x3F) << 6) | (utf8[i+2] & 0x3F); i += 3; }
    else { cp = ((c & 0x07) << 18) | ((utf8[i+1] & 0x3F) << 12) | ((utf8[i+2] & 0x3F) << 6) | (utf8[i+3] & 0x3F); i += 4; }
    if (cp < 0x10000) { buf[out++] = (uint16_t)cp; }
    else { cp -= 0x10000; buf[out++] = (uint16_t)(0xD800 + (cp >> 10)); buf[out++] = (uint16_t)(0xDC00 + (cp & 0x3FF)); }
  }
  g_string_new_with_utf16(storage, buf, out, 1);
  return storage;
}
static void del_string(void *storage) {
  GDExtensionPtrDestructor d = g_variant_get_ptr_destructor(GDEXTENSION_VARIANT_TYPE_STRING);
  if (d) d(storage);
  g_mem_free(storage);
}
/* Convert a StringName storage to a UTF-8 C string (for comparisons). */
static int sn_equals_cstr(const void *sn_storage, const char *cstr) {
  /* from_type: StringName storage -> Variant; to_type: Variant -> String */
  uint8_t variant[24];
  uint8_t str_storage[8];
  GDExtensionVariantFromTypeConstructorFunc from =
      g_get_variant_from_type_constructor(GDEXTENSION_VARIANT_TYPE_STRING_NAME);
  GDExtensionTypeFromVariantConstructorFunc to =
      g_get_variant_to_type_constructor(GDEXTENSION_VARIANT_TYPE_STRING);
  from(variant, (GDExtensionConstTypePtr)sn_storage);
  to(str_storage, variant);
  char buf[256];
  GDExtensionInt n = g_string_to_utf8_chars(str_storage, buf, (GDExtensionInt)sizeof(buf) - 1);
  buf[n] = '\0';
  g_variant_destroy(variant);
  GDExtensionPtrDestructor d = g_variant_get_ptr_destructor(GDEXTENSION_VARIANT_TYPE_STRING);
  if (d) d(str_storage);
  return strcmp(buf, cstr) == 0;
}

/* ---- Memory read/write helpers (MoonBit side convenience) ------------ */
int32_t gmb_mem_read_i32(void *p, int32_t off) { return *(int32_t *)((char *)p + off); }
int64_t gmb_mem_read_i64(void *p, int32_t off) { return *(int64_t *)((char *)p + off); }
double gmb_mem_read_f64(void *p, int32_t off) { return *(double *)((char *)p + off); }
float gmb_mem_read_f32(void *p, int32_t off) { return *(float *)((char *)p + off); }
void *gmb_mem_read_ptr(void *p, int32_t off) { return *(void **)((char *)p + off); }
void gmb_mem_write_i32(void *p, int32_t off, int32_t v) { *(int32_t *)((char *)p + off) = v; }
void gmb_mem_write_i64(void *p, int32_t off, int64_t v) { *(int64_t *)((char *)p + off) = v; }
void gmb_mem_write_f64(void *p, int32_t off, double v) { *(double *)((char *)p + off) = v; }
void gmb_mem_write_f32(void *p, int32_t off, float v) { *(float *)((char *)p + off) = v; }
void gmb_mem_write_ptr(void *p, int32_t off, void *v) { *(void **)((char *)p + off) = v; }
void *gmb_mem_alloc(int32_t size) { return g_mem_alloc((size_t)size); }
void gmb_mem_free(void *p) { g_mem_free(p); }

/* ---- Variant operations ---------------------------------------------- */
static void *variant_alloc(void) { return g_mem_alloc(24); }

void *gmb_variant_new_nil(void) {
  void *v = variant_alloc();
  g_variant_new_nil(v);
  return v;
}
void *gmb_variant_new_copy(void *src) {
  void *v = variant_alloc();
  g_variant_new_copy(v, src);
  return v;
}
void gmb_variant_destroy(void *v) {
  if (!v) return;
  g_variant_destroy(v);
  g_mem_free(v);
}
int32_t gmb_variant_get_type(void *v) { return (int32_t)g_variant_get_type(v); }

void *gmb_variant_from_storage(int32_t type, void *storage) {
  void *v = variant_alloc();
  GDExtensionVariantFromTypeConstructorFunc from =
      g_get_variant_from_type_constructor((GDExtensionVariantType)type);
  from(v, storage);
  return v;
}
void gmb_variant_to_storage(void *v, int32_t type, void *out) {
  GDExtensionTypeFromVariantConstructorFunc to =
      g_get_variant_to_type_constructor((GDExtensionVariantType)type);
  to(out, v);
}
/* Primitive shortcuts built on from/to type constructors. */
void *gmb_variant_new_bool(int32_t b) {
  uint8_t s = (uint8_t)(b != 0);
  return gmb_variant_from_storage(1, &s);
}
void *gmb_variant_new_int(int64_t x) { return gmb_variant_from_storage(2, &x); }
void *gmb_variant_new_double(double x) { return gmb_variant_from_storage(3, &x); }
int32_t gmb_variant_to_bool(void *v) {
  uint8_t s = 0;
  gmb_variant_to_storage(v, 1, &s);
  return s ? 1 : 0;
}
int64_t gmb_variant_to_int(void *v) {
  int64_t s = 0;
  gmb_variant_to_storage(v, 2, &s);
  return s;
}
double gmb_variant_to_double(void *v) {
  double s = 0;
  gmb_variant_to_storage(v, 3, &s);
  return s;
}
void *gmb_variant_to_object(void *v) {
  void *s = NULL;
  gmb_variant_to_storage(v, 24, &s);
  return s;
}
int64_t gmb_variant_to_rid(void *v) {
  int64_t s = 0;
  gmb_variant_to_storage(v, 23, &s);
  return s;
}
void *gmb_variant_new_object(void *obj) {
  return gmb_variant_from_storage(24, &obj);
}
void *gmb_variant_new_rid(int64_t id) {
  return gmb_variant_from_storage(23, &id);
}

/* Strings: MoonBit String is UTF-16 (moonbit_string_t). */
void *gmb_variant_new_string(moonbit_string_t s) {
  uint8_t storage[8];
  int32_t len = Moonbit_array_length(s);
  g_string_new_with_utf16(storage, s, len, 1);
  void *v = gmb_variant_from_storage(4, storage);
  GDExtensionPtrDestructor d = g_variant_get_ptr_destructor(GDEXTENSION_VARIANT_TYPE_STRING);
  if (d) d(storage);
  return v;
}
void *gmb_variant_new_string_name(moonbit_string_t s) {
  /* MoonBit string -> UTF-8 bytes -> StringName */
  int32_t len = Moonbit_array_length(s);
  char *utf8 = (char *)malloc((size_t)len * 3 + 1);
  int32_t out = 0;
  for (int32_t i = 0; i < len; i++) {
    uint32_t cp = s[i];
    if (cp >= 0xD800 && cp <= 0xDBFF && i + 1 < len) {
      cp = 0x10000 + ((cp - 0xD800) << 10) + (s[i + 1] - 0xDC00);
      i++;
    }
    if (cp < 0x80) { utf8[out++] = (char)cp; }
    else if (cp < 0x800) { utf8[out++] = (char)(0xC0 | (cp >> 6)); utf8[out++] = (char)(0x80 | (cp & 0x3F)); }
    else if (cp < 0x10000) { utf8[out++] = (char)(0xE0 | (cp >> 12)); utf8[out++] = (char)(0x80 | ((cp >> 6) & 0x3F)); utf8[out++] = (char)(0x80 | (cp & 0x3F)); }
    else { utf8[out++] = (char)(0xF0 | (cp >> 18)); utf8[out++] = (char)(0x80 | ((cp >> 12) & 0x3F)); utf8[out++] = (char)(0x80 | ((cp >> 6) & 0x3F)); utf8[out++] = (char)(0x80 | (cp & 0x3F)); }
  }
  uint8_t storage[8];
  g_string_name_new_utf8(storage, utf8, out);
  free(utf8);
  void *v = gmb_variant_from_storage(21, storage);
  GDExtensionPtrDestructor d = g_variant_get_ptr_destructor(GDEXTENSION_VARIANT_TYPE_STRING_NAME);
  if (d) d(storage);
  return v;
}
void *gmb_variant_new_node_path(moonbit_string_t s) {
  /* NodePath from String: use Variant conversion via builtin constructor. */
  void *sv = gmb_variant_new_string(s);
  uint8_t str_storage[8];
  gmb_variant_to_storage(sv, 4, str_storage);
  uint8_t np_storage[8];
  GDExtensionPtrConstructor ctor =
      g_variant_get_ptr_constructor(GDEXTENSION_VARIANT_TYPE_NODE_PATH, 1); /* NodePath(String) */
  const void *args[1] = { str_storage };
  ctor(np_storage, args);
  void *v = gmb_variant_from_storage(22, np_storage);
  GDExtensionPtrDestructor dnp = g_variant_get_ptr_destructor(GDEXTENSION_VARIANT_TYPE_NODE_PATH);
  if (dnp) dnp(np_storage);
  GDExtensionPtrDestructor ds = g_variant_get_ptr_destructor(GDEXTENSION_VARIANT_TYPE_STRING);
  if (ds) ds(str_storage);
  gmb_variant_destroy(sv);
  return v;
}
moonbit_string_t gmb_variant_to_moonbit_string(void *v) {
  uint8_t storage[8];
  gmb_variant_to_storage(v, 4, storage);
  GDExtensionInt len = g_string_to_utf16_chars(storage, NULL, 0);
  moonbit_string_t s = moonbit_make_string_raw((int32_t)len);
  if (len > 0) g_string_to_utf16_chars(storage, s, len);
  GDExtensionPtrDestructor d = g_variant_get_ptr_destructor(GDEXTENSION_VARIANT_TYPE_STRING);
  if (d) d(storage);
  return s;
}
int32_t gmb_variant_call(void *v, moonbit_string_t method, void *args_array,
                         int32_t argc, void *ret) {
  /* args_array: MoonBit Array of variant pointers (data pointer layout). */
  void **args = (void **)args_array;
  void *sn = NULL;
  {
    void *name_variant = gmb_variant_new_string_name(method);
    sn = g_mem_alloc(8);
    gmb_variant_to_storage(name_variant, 21, sn);
    gmb_variant_destroy(name_variant);
  }
  GDExtensionCallError err;
  err.error = GDEXTENSION_CALL_OK;
  err.argument = 0;
  err.expected = 0;
  g_variant_call(v, sn, (const GDExtensionConstVariantPtr *)args,
                 (GDExtensionInt)argc, ret, &err);
  del_string_name(sn);
  return (int32_t)err.error;
}
int32_t gmb_variant_evaluate(int32_t op, void *a, void *b, void *ret) {
  GDExtensionBool valid = 0;
  g_variant_evaluate((GDExtensionVariantOperator)op, a, b, ret, &valid);
  return valid ? 1 : 0;
}
/* Indexed/keyed access: implemented for the Variant-element containers
 * (Array, Dictionary) whose element storage is a Variant. Packed arrays
 * are served by gmb_packed_index_ptr instead; other types report
 * valid = 0. */
void gmb_variant_set_indexed(void *v, int64_t index, void *value, int32_t *valid) {
  *valid = 0;
  int32_t type = (int32_t)g_variant_get_type(v);
  if (type != 28) return;
  uint8_t storage[8];
  gmb_variant_to_storage(v, type, storage);
  GDExtensionPtrIndexedSetter setter = g_variant_get_ptr_indexed_setter((GDExtensionVariantType)type);
  if (!setter) return;
  setter(storage, (GDExtensionInt)index, value);
  *valid = 1;
}
void gmb_variant_get_indexed(void *v, int64_t index, void *ret, int32_t *valid) {
  *valid = 0;
  int32_t type = (int32_t)g_variant_get_type(v);
  if (type != 28) return;
  uint8_t storage[8];
  gmb_variant_to_storage(v, type, storage);
  GDExtensionPtrIndexedGetter getter = g_variant_get_ptr_indexed_getter((GDExtensionVariantType)type);
  if (!getter) return;
  getter(storage, (GDExtensionInt)index, ret);
  *valid = 1;
}
void gmb_variant_set_keyed(void *v, void *key, void *value, int32_t *valid) {
  *valid = 0;
  int32_t type = (int32_t)g_variant_get_type(v);
  if (type != 27) return;
  uint8_t storage[8];
  gmb_variant_to_storage(v, type, storage);
  GDExtensionPtrKeyedSetter setter = g_variant_get_ptr_keyed_setter((GDExtensionVariantType)type);
  if (!setter) return;
  setter(storage, key, value);
  *valid = 1;
}
void gmb_variant_get_keyed(void *v, void *key, void *ret, int32_t *valid) {
  *valid = 0;
  int32_t type = (int32_t)g_variant_get_type(v);
  if (type != 27) return;
  uint8_t storage[8];
  gmb_variant_to_storage(v, type, storage);
  GDExtensionPtrKeyedGetter getter = g_variant_get_ptr_keyed_getter((GDExtensionVariantType)type);
  if (!getter) return;
  getter(storage, key, ret);
  *valid = 1;
}
int32_t gmb_variant_has_key(void *v, void *key) {
  GDExtensionPtrKeyedChecker checker =
      g_variant_get_ptr_keyed_checker(g_variant_get_type(v));
  if (!checker) return 0;
  return checker(v, key) ? 1 : 0;
}

/* ---- Builtin type storage operations --------------------------------- */
int32_t gmb_builtin_construct(int32_t type, int32_t index, void *args_array,
                              void *out) {
  GDExtensionPtrConstructor ctor =
      g_variant_get_ptr_constructor((GDExtensionVariantType)type, index);
  if (!ctor) return 0;
  ctor(out, (const GDExtensionConstTypePtr *)args_array);
  return 1;
}
void gmb_builtin_destroy(int32_t type, void *storage) {
  GDExtensionPtrDestructor d =
      g_variant_get_ptr_destructor((GDExtensionVariantType)type);
  if (d) d(storage);
}
void gmb_builtin_copy(int32_t type, void *src, void *out) {
  GDExtensionPtrConstructor ctor =
      g_variant_get_ptr_constructor((GDExtensionVariantType)type, 1);
  /* Constructor index 1 is the copy constructor for most builtin types;
   * callers that need an exact copy use variant_from/to_storage instead
   * when index 1 is not a copy constructor. */
  if (ctor) {
    const void *args[1] = { src };
    ctor(out, args);
  } else {
    memcpy(out, src, (size_t)gmb_type_storage_size(type));
  }
}
int32_t gmb_builtin_method_ptrcall(int32_t type, moonbit_string_t name,
                                   int64_t hash, void *self_storage,
                                   void *args_array, void *ret) {
  void *sn = NULL;
  {
    void *name_variant = gmb_variant_new_string_name(name);
    sn = g_mem_alloc(8);
    gmb_variant_to_storage(name_variant, 21, sn);
    gmb_variant_destroy(name_variant);
  }
  GDExtensionPtrBuiltInMethod m = g_variant_get_ptr_builtin_method(
      (GDExtensionVariantType)type, sn, (GDExtensionInt)hash);
  del_string_name(sn);
  if (!m) return 0;
  /* argument count is encoded by caller via a sentinel: args_array is a
   * MoonBit Array; its length is read from the array header. */
  int32_t argc = Moonbit_array_length(args_array);
  m(self_storage, (const GDExtensionConstTypePtr *)args_array, ret,
    (GDExtensionInt)argc);
  return 1;
}
int32_t gmb_builtin_operator(int32_t op, int32_t t1, int32_t t2, void *a,
                             void *b, void *out) {
  GDExtensionPtrOperatorEvaluator ev = g_variant_get_ptr_operator_evaluator(
      (GDExtensionVariantOperator)op, (GDExtensionVariantType)t1,
      (GDExtensionVariantType)t2);
  if (!ev) return 0;
  ev(a, b, out);
  return 1;
}

/* ---- String / StringName storage helpers ------------------------------ */
void gmb_string_new(moonbit_string_t s, void *out) {
  int32_t len = Moonbit_array_length(s);
  g_string_new_with_utf16(out, s, len, 1);
}
moonbit_string_t gmb_string_to_moonbit(void *storage) {
  GDExtensionInt len = g_string_to_utf16_chars(storage, NULL, 0);
  moonbit_string_t s = moonbit_make_string_raw((int32_t)len);
  if (len > 0) g_string_to_utf16_chars(storage, s, len);
  return s;
}
void gmb_string_name_new(moonbit_string_t s, void *out) {
  void *v = gmb_variant_new_string_name(s);
  gmb_variant_to_storage(v, 21, out);
  gmb_variant_destroy(v);
}
moonbit_string_t gmb_string_name_to_moonbit(void *storage) {
  void *v = gmb_variant_from_storage(21, storage);
  uint8_t str_storage[8];
  GDExtensionTypeFromVariantConstructorFunc to =
      g_get_variant_to_type_constructor(GDEXTENSION_VARIANT_TYPE_STRING);
  to(str_storage, v);
  moonbit_string_t s = gmb_string_to_moonbit(str_storage);
  GDExtensionPtrDestructor d = g_variant_get_ptr_destructor(GDEXTENSION_VARIANT_TYPE_STRING);
  if (d) d(str_storage);
  gmb_variant_destroy(v);
  return s;
}
void gmb_node_path_new(moonbit_string_t s, void *out) {
  void *v = gmb_variant_new_node_path(s);
  gmb_variant_to_storage(v, 22, out);
  gmb_variant_destroy(v);
}
moonbit_string_t gmb_node_path_to_moonbit(void *storage) {
  void *v = gmb_variant_from_storage(22, storage);
  uint8_t str_storage[8];
  GDExtensionTypeFromVariantConstructorFunc to =
      g_get_variant_to_type_constructor(GDEXTENSION_VARIANT_TYPE_STRING);
  to(str_storage, v);
  moonbit_string_t s = gmb_string_to_moonbit(str_storage);
  GDExtensionPtrDestructor d = g_variant_get_ptr_destructor(GDEXTENSION_VARIANT_TYPE_STRING);
  if (d) d(str_storage);
  gmb_variant_destroy(v);
  return s;
}

/* ---- Object / method bind helpers ------------------------------------- */
static void *sn_from_moonbit(moonbit_string_t s) {
  void *v = gmb_variant_new_string_name(s);
  void *sn = g_mem_alloc(8);
  gmb_variant_to_storage(v, 21, sn);
  gmb_variant_destroy(v);
  return sn;
}
void *gmb_get_method_bind(moonbit_string_t class_name, moonbit_string_t method,
                          int64_t hash) {
  void *cn = sn_from_moonbit(class_name);
  void *mn = sn_from_moonbit(method);
  void *bind = g_classdb_get_method_bind(cn, mn, (GDExtensionInt)hash);
  del_string_name(cn);
  del_string_name(mn);
  return bind;
}
int32_t gmb_method_bind_call(void *bind, void *obj, void *args_array,
                             int32_t argc, void *ret) {
  if (!bind) return 6; /* CALL_ERROR_INVALID_METHOD */
  GDExtensionCallError err;
  err.error = GDEXTENSION_CALL_OK;
  err.argument = 0;
  err.expected = 0;
  g_object_method_bind_call(bind, obj,
                            (const GDExtensionConstVariantPtr *)args_array,
                            (GDExtensionInt)argc, ret, &err);
  return (int32_t)err.error;
}
void gmb_method_bind_ptrcall(void *bind, void *obj, void *args_array,
                             void *ret) {
  if (!bind) return;
  g_object_method_bind_ptrcall(bind, obj,
                               (const GDExtensionConstTypePtr *)args_array,
                               ret);
}
void *gmb_classdb_construct_object(moonbit_string_t class_name) {
  void *cn = sn_from_moonbit(class_name);
  void *obj = g_classdb_construct_object2(cn);
  del_string_name(cn);
  return obj;
}
void gmb_object_set_instance(void *obj, moonbit_string_t class_name, int64_t token) {
  /* Godot 4.7: object_set_instance takes the class name, not the library. */
  void *cn = sn_from_moonbit(class_name);
  g_object_set_instance(obj, cn, (void *)(intptr_t)token);
  del_string_name(cn);
}
int64_t gmb_object_get_instance_id(void *obj) {
  return (int64_t)g_object_get_instance_id(obj);
}
void gmb_object_destroy(void *obj) {
  if (obj) g_object_destroy(obj);
}
void *gmb_global_get_singleton(moonbit_string_t name) {
  void *sn = sn_from_moonbit(name);
  void *obj = g_global_get_singleton(sn);
  del_string_name(sn);
  return obj;
}
/* Reference counting via RefCounted method binds (cached). */
static void *bind_ref(const char *method, GDExtensionInt hash) {
  void *cn = tmp_string_name("RefCounted", 10);
  void *mn = tmp_string_name(method, (int32_t)strlen(method));
  void *b = g_classdb_get_method_bind(cn, mn, hash);
  del_string_name(cn);
  del_string_name(mn);
  return b;
}
static int32_t ref_call(void *obj, const char *method, GDExtensionInt hash) {
  static void *b_init = NULL, *b_inc = NULL, *b_dec = NULL;
  void *bind = NULL;
  if (strcmp(method, "init_ref") == 0) { if (!b_init) b_init = bind_ref(method, hash); bind = b_init; }
  else if (strcmp(method, "reference") == 0) { if (!b_inc) b_inc = bind_ref(method, hash); bind = b_inc; }
  else { if (!b_dec) b_dec = bind_ref(method, hash); bind = b_dec; }
  if (!bind || !obj) return 0;
  uint8_t ret_storage = 0;
  g_object_method_bind_ptrcall(bind, obj, NULL, &ret_storage);
  return ret_storage ? 1 : 0;
}
/* Hashes for RefCounted.reference/unreference/init_ref (4.7.2). */
int32_t gmb_ref_init(void *obj) { return ref_call(obj, "init_ref", 2240911060); }
int32_t gmb_ref_inc(void *obj) { return ref_call(obj, "reference", 2240911060); }
int32_t gmb_ref_dec(void *obj) { return ref_call(obj, "unreference", 2240911060); }

/* Utility functions (ptrcall). */
int32_t gmb_call_utility(moonbit_string_t name, int64_t hash, void *args_array,
                         void *ret) {
  void *sn = sn_from_moonbit(name);
  GDExtensionPtrUtilityFunction fn =
      g_variant_get_ptr_utility_function(sn, (GDExtensionInt)hash);
  del_string_name(sn);
  if (!fn) return 0;
  int32_t argc = Moonbit_array_length(args_array);
  fn(ret, (const GDExtensionConstTypePtr *)args_array, (GDExtensionInt)argc);
  return 1;
}
/* Godot print via the print utility function (vararg, Variant args). */
void gmb_print_variant(void *variant) {
  void *sn = tmp_string_name("print", 5);
  GDExtensionPtrUtilityFunction fn =
      g_variant_get_ptr_utility_function(sn, 2648703342);
  del_string_name(sn);
  if (!fn) return;
  /* Vararg utility functions receive pointers to Variants. */
  const void *args[1] = { variant };
  fn(NULL, (const GDExtensionConstTypePtr *)args, 1);
}

/* Callable / Signal construction helpers. */
void gmb_callable_from_object_method(void *obj, moonbit_string_t method,
                                     void *out) {
  uint8_t obj_storage[8];
  *(void **)obj_storage = obj;
  uint8_t name_storage[8];
  gmb_string_name_new(method, name_storage);
  const void *args[2] = { obj_storage, name_storage };
  gmb_builtin_construct(25, 2, (void *)args, out);
  gmb_builtin_destroy(18, name_storage);
}
void gmb_signal_from_object(void *obj, moonbit_string_t name, void *out) {
  uint8_t obj_storage[8];
  *(void **)obj_storage = obj;
  uint8_t name_storage[8];
  gmb_string_name_new(name, name_storage);
  const void *args[2] = { obj_storage, name_storage };
  gmb_builtin_construct(26, 2, (void *)args, out);
  gmb_builtin_destroy(18, name_storage);
}
int32_t gmb_callable_call(void *callable_storage, void *args_array,
                          int32_t argc, void *ret_variant) {
  void *cv = gmb_variant_from_storage(25, callable_storage);
  void *sn = tmp_string_name("call", 4);
  GDExtensionCallError err;
  err.error = GDEXTENSION_CALL_OK;
  err.argument = 0;
  err.expected = 0;
  void **args = (void **)args_array;
  g_variant_call(cv, sn, (const GDExtensionConstVariantPtr *)args,
                 (GDExtensionInt)argc, ret_variant, &err);
  del_string_name(sn);
  gmb_variant_destroy(cv);
  return (int32_t)err.error;
}

/* ---- Class registration + trampolines --------------------------------- */
#define GMB_MAX_CLASSES 512
#define GMB_MAX_VIRTUALS 128
typedef struct {
  int64_t class_id;
  char name[128];
  char parent[128];
  int virtual_count;
  char virtual_names[GMB_MAX_VIRTUALS][128];
  void *virtual_sn[GMB_MAX_VIRTUALS]; /* StringName storages (kept) */
} GmbClassReg;
static GmbClassReg g_classes[GMB_MAX_CLASSES];
static int g_class_count = 0;
static GmbClassReg *find_class(int64_t class_id) {
  for (int i = 0; i < g_class_count; i++)
    if (g_classes[i].class_id == class_id) return &g_classes[i];
  return NULL;
}

static GDExtensionObjectPtr tramp_create(void *userdata, GDExtensionBool notify) {
  int64_t class_id = (int64_t)(intptr_t)userdata;
  GmbClassReg *reg = find_class(class_id);
  if (!reg) return NULL;
  if (!gmb_dispatch_create) return NULL;
  int64_t token = gmb_dispatch_create(class_id);
  void *cn = tmp_string_name(reg->parent, (int32_t)strlen(reg->parent));
  void *obj = g_classdb_construct_object2(cn);
  del_string_name(cn);
  if (!obj) return NULL;
  {
    void *name_sn = tmp_string_name(reg->name, (int32_t)strlen(reg->name));
    g_object_set_instance(obj, name_sn, (void *)(intptr_t)token);
    del_string_name(name_sn);
  }
  if (gmb_dispatch_bind) gmb_dispatch_bind(class_id, token, obj);
  return obj;
}
static void tramp_free(void *userdata, GDExtensionClassInstancePtr instance) {
  int64_t class_id = (int64_t)(intptr_t)userdata;
  if (gmb_dispatch_free) gmb_dispatch_free(class_id, (int64_t)(intptr_t)instance);
}
static GDExtensionClassInstancePtr tramp_recreate(void *userdata, GDExtensionObjectPtr obj) {
  int64_t class_id = (int64_t)(intptr_t)userdata;
  if (!gmb_dispatch_create) return NULL;
  int64_t token = gmb_dispatch_create(class_id);
  {
    GmbClassReg *reg2 = find_class(class_id);
    void *name_sn = tmp_string_name(reg2->name, (int32_t)strlen(reg2->name));
    g_object_set_instance(obj, name_sn, (void *)(intptr_t)token);
    del_string_name(name_sn);
  }
  if (gmb_dispatch_bind) gmb_dispatch_bind(class_id, token, obj);
  return (GDExtensionClassInstancePtr)(intptr_t)token;
}
static void tramp_notification(GDExtensionClassInstancePtr instance,
                               int32_t what, GDExtensionBool reversed) {
  /* class id resolved MoonBit-side via token registry. */
  if (gmb_dispatch_notification)
    gmb_dispatch_notification(0, (int64_t)(intptr_t)instance, what,
                              reversed ? 1 : 0);
}
static void tramp_to_string(GDExtensionClassInstancePtr instance,
                            GDExtensionBool *is_valid, GDExtensionStringPtr out) {
  int32_t ok = gmb_dispatch_to_string ? gmb_dispatch_to_string(0, (int64_t)(intptr_t)instance, out) : 0;
  *is_valid = ok ? 1 : 0;
  if (!ok) {
    /* write empty string */
    g_string_new_with_utf16(out, NULL, 0, 1);
  }
}

/* Virtual trampolines: one per virtual index. */
#define GMB_VTRAMP(N)                                                     \
  static void vtramp_##N(GDExtensionClassInstancePtr inst,                \
                         const GDExtensionConstTypePtr *args,             \
                         GDExtensionTypePtr ret) {                        \
    if (gmb_dispatch_virtual) gmb_dispatch_virtual((int64_t)(intptr_t)inst, N, (void *)args, ret);  \
  }
GMB_VTRAMP(0) GMB_VTRAMP(1) GMB_VTRAMP(2) GMB_VTRAMP(3)
GMB_VTRAMP(4) GMB_VTRAMP(5) GMB_VTRAMP(6) GMB_VTRAMP(7)
GMB_VTRAMP(8) GMB_VTRAMP(9) GMB_VTRAMP(10) GMB_VTRAMP(11)
GMB_VTRAMP(12) GMB_VTRAMP(13) GMB_VTRAMP(14) GMB_VTRAMP(15)
GMB_VTRAMP(16) GMB_VTRAMP(17) GMB_VTRAMP(18) GMB_VTRAMP(19)
GMB_VTRAMP(20) GMB_VTRAMP(21) GMB_VTRAMP(22) GMB_VTRAMP(23)
GMB_VTRAMP(24) GMB_VTRAMP(25) GMB_VTRAMP(26) GMB_VTRAMP(27)
GMB_VTRAMP(28) GMB_VTRAMP(29) GMB_VTRAMP(30) GMB_VTRAMP(31)
GMB_VTRAMP(32) GMB_VTRAMP(33) GMB_VTRAMP(34) GMB_VTRAMP(35)
GMB_VTRAMP(36) GMB_VTRAMP(37) GMB_VTRAMP(38) GMB_VTRAMP(39)
GMB_VTRAMP(40) GMB_VTRAMP(41) GMB_VTRAMP(42) GMB_VTRAMP(43)
GMB_VTRAMP(44) GMB_VTRAMP(45) GMB_VTRAMP(46) GMB_VTRAMP(47)
GMB_VTRAMP(48) GMB_VTRAMP(49) GMB_VTRAMP(50) GMB_VTRAMP(51)
GMB_VTRAMP(52) GMB_VTRAMP(53) GMB_VTRAMP(54) GMB_VTRAMP(55)
GMB_VTRAMP(56) GMB_VTRAMP(57) GMB_VTRAMP(58) GMB_VTRAMP(59)
GMB_VTRAMP(60) GMB_VTRAMP(61) GMB_VTRAMP(62) GMB_VTRAMP(63)
static GDExtensionClassCallVirtual g_vtramps[GMB_MAX_VIRTUALS] = {
  vtramp_0, vtramp_1, vtramp_2, vtramp_3, vtramp_4, vtramp_5, vtramp_6,
  vtramp_7, vtramp_8, vtramp_9, vtramp_10, vtramp_11, vtramp_12, vtramp_13,
  vtramp_14, vtramp_15, vtramp_16, vtramp_17, vtramp_18, vtramp_19,
  vtramp_20, vtramp_21, vtramp_22, vtramp_23, vtramp_24, vtramp_25,
  vtramp_26, vtramp_27, vtramp_28, vtramp_29, vtramp_30, vtramp_31,
  vtramp_32, vtramp_33, vtramp_34, vtramp_35, vtramp_36, vtramp_37,
  vtramp_38, vtramp_39, vtramp_40, vtramp_41, vtramp_42, vtramp_43,
  vtramp_44, vtramp_45, vtramp_46, vtramp_47, vtramp_48, vtramp_49,
  vtramp_50, vtramp_51, vtramp_52, vtramp_53, vtramp_54, vtramp_55,
  vtramp_56, vtramp_57, vtramp_58, vtramp_59, vtramp_60, vtramp_61,
  vtramp_62, vtramp_63,
};
static GDExtensionClassCallVirtual tramp_get_virtual(void *userdata,
                                                     GDExtensionConstStringNamePtr name,
                                                     uint32_t hash) {
  (void)hash;
  int64_t class_id = (int64_t)(intptr_t)userdata;
  GmbClassReg *reg = find_class(class_id);
  if (!reg) return NULL;
  for (int i = 0; i < reg->virtual_count; i++) {
    if (sn_equals_cstr(name, reg->virtual_names[i])) {
      if (i < 64) return g_vtramps[i];
      return NULL;
    }
  }
  return NULL;
}

int32_t gmb_register_class(int64_t class_id, moonbit_string_t name,
                           moonbit_string_t parent) {
  if (g_class_count >= GMB_MAX_CLASSES) return 0;
  GmbClassReg *reg = &g_classes[g_class_count++];
  memset(reg, 0, sizeof(*reg));
  reg->class_id = class_id;
  /* MoonBit strings are UTF-16; class names are ASCII identifiers. */
  int32_t nl = Moonbit_array_length(name);
  int32_t pl = Moonbit_array_length(parent);
  for (int32_t i = 0; i < nl && i < 127; i++) reg->name[i] = (char)name[i];
  for (int32_t i = 0; i < pl && i < 127; i++) reg->parent[i] = (char)parent[i];

  GDExtensionClassCreationInfo6 info;
  memset(&info, 0, sizeof(info));
  info.is_virtual = 0;
  info.is_abstract = 0;
  info.is_exposed = 1;
  info.is_runtime = 1;
  info.icon_path = NULL;
  info.notification_func = tramp_notification;
  info.to_string_func = tramp_to_string;
  info.create_instance_func = tramp_create;
  info.free_instance_func = tramp_free;
  info.recreate_instance_func = tramp_recreate;
  info.get_virtual_func = tramp_get_virtual;
  info.class_userdata = (void *)(intptr_t)class_id;

  void *cn = tmp_string_name(reg->name, (int32_t)strlen(reg->name));
  void *pn = tmp_string_name(reg->parent, (int32_t)strlen(reg->parent));
  g_register_class6(g_lib, cn, pn, &info);
  del_string_name(cn);
  del_string_name(pn);
  return 1;
}
int32_t gmb_register_virtual(int64_t class_id, int32_t vindex,
                             moonbit_string_t name) {
  GmbClassReg *reg = find_class(class_id);
  if (!reg || vindex < 0 || vindex >= GMB_MAX_VIRTUALS) return 0;
  int32_t nl = Moonbit_array_length(name);
  for (int32_t i = 0; i < nl && i < 127; i++)
    reg->virtual_names[vindex][i] = (char)name[i];
  reg->virtual_names[vindex][nl < 127 ? nl : 127] = '\0';
  if (vindex >= reg->virtual_count) reg->virtual_count = vindex + 1;
  return 1;
}
void gmb_unregister_class(moonbit_string_t name) {
  void *sn = sn_from_moonbit(name);
  g_unregister_class(g_lib, sn);
  del_string_name(sn);
}

/* Method trampoline userdata. */
typedef struct {
  int64_t class_id;
  int64_t method_index;
  int32_t return_type;
  int32_t arg_count;
  int32_t arg_types[32];
} GmbMethodUD;
static void method_call_tramp(void *userdata, GDExtensionClassInstancePtr inst,
                              const GDExtensionConstVariantPtr *args,
                              GDExtensionInt argc, GDExtensionVariantPtr ret,
                              GDExtensionCallError *error) {
  GmbMethodUD *ud = (GmbMethodUD *)userdata;
  if (gmb_dispatch_method) gmb_dispatch_method(ud->class_id, (int64_t)(intptr_t)inst, ud->method_index,
                      (void *)args, (int32_t)argc, ret, error);
}
static void method_ptrcall_tramp(void *userdata, GDExtensionClassInstancePtr inst,
                                 const GDExtensionConstTypePtr *args,
                                 GDExtensionTypePtr ret) {
  GmbMethodUD *ud = (GmbMethodUD *)userdata;
  /* Convert storage args to Variants, dispatch, convert back. */
  void *vargs[32];
  uint8_t vstore[32][24];
  for (int32_t i = 0; i < ud->arg_count && i < 32; i++) {
    g_get_variant_from_type_constructor((GDExtensionVariantType)ud->arg_types[i])(
        vstore[i], args[i]);
    vargs[i] = vstore[i];
  }
  uint8_t retv[24];
  g_variant_new_nil(retv);
  GDExtensionCallError err;
  err.error = GDEXTENSION_CALL_OK; err.argument = 0; err.expected = 0;
  if (gmb_dispatch_method) gmb_dispatch_method(ud->class_id, (int64_t)(intptr_t)inst, ud->method_index,
                      vargs, ud->arg_count, retv, &err);
  if (ud->return_type != 0 && ret) {
    g_get_variant_to_type_constructor((GDExtensionVariantType)ud->return_type)(ret, retv);
  }
  for (int32_t i = 0; i < ud->arg_count && i < 32; i++) g_variant_destroy(vstore[i]);
  g_variant_destroy(retv);
}
int32_t gmb_register_class_method(int64_t class_id, int64_t method_index,
                                  moonbit_string_t name, int32_t return_type,
                                  void *arg_types_array, void *arg_names_array,
                                  int32_t flags) {
  GmbClassReg *reg = find_class(class_id);
  if (!reg) return 0;
  int32_t argc = Moonbit_array_length(arg_types_array);
  if (argc > 32) return 0;
  GmbMethodUD *ud = (GmbMethodUD *)calloc(1, sizeof(GmbMethodUD));
  ud->class_id = class_id;
  ud->method_index = method_index;
  ud->return_type = return_type;
  ud->arg_count = argc;
  int32_t *atypes = (int32_t *)arg_types_array;
  moonbit_string_t *anames = (moonbit_string_t *)arg_names_array;

  GDExtensionClassMethodInfo info;
  memset(&info, 0, sizeof(info));
  void *name_sn = sn_from_moonbit(name);
  info.name = name_sn;
  info.method_userdata = ud;
  info.call_func = method_call_tramp;
  info.ptrcall_func = method_ptrcall_tramp;
  info.method_flags = (uint32_t)flags;
  GDExtensionPropertyInfo ret_info;
  memset(&ret_info, 0, sizeof(ret_info));
  ret_info.type = (GDExtensionVariantType)return_type;
  void *ret_name_sn = tmp_string_name("", 0);
  void *ret_class_sn = tmp_string_name("", 0);
  void *ret_hint_str = tmp_string_utf8("", 0);
  ret_info.name = ret_name_sn;
  ret_info.class_name = ret_class_sn;
  ret_info.hint = 0 /* PROPERTY_HINT_NONE */;
  ret_info.hint_string = ret_hint_str;
  ret_info.usage = 6 /* PROPERTY_USAGE_DEFAULT */;
  info.has_return_value = return_type != 0 ? 1 : 0;
  info.return_value_info = &ret_info;
  info.return_value_metadata = GDEXTENSION_METHOD_ARGUMENT_METADATA_NONE;

  GDExtensionPropertyInfo arg_infos[32];
  void *arg_name_sns[32];
  void *arg_class_sns[32];
  void *arg_hint_strs[32];
  GDExtensionClassMethodArgumentMetadata metas[32];
  for (int32_t i = 0; i < argc; i++) {
    ud->arg_types[i] = atypes[i];
    memset(&arg_infos[i], 0, sizeof(GDExtensionPropertyInfo));
    arg_infos[i].type = (GDExtensionVariantType)atypes[i];
    /* arg name: MoonBit string -> utf8 -> StringName */
    moonbit_string_t an = anames[i];
    int32_t l = Moonbit_array_length(an);
    char *u8 = (char *)malloc((size_t)l * 3 + 1);
    int32_t o = 0;
    for (int32_t j = 0; j < l; j++) {
      uint32_t cp = an[j];
      if (cp < 0x80) u8[o++] = (char)cp;
      else if (cp < 0x800) { u8[o++] = (char)(0xC0 | (cp >> 6)); u8[o++] = (char)(0x80 | (cp & 0x3F)); }
      else { u8[o++] = (char)(0xE0 | (cp >> 12)); u8[o++] = (char)(0x80 | ((cp >> 6) & 0x3F)); u8[o++] = (char)(0x80 | (cp & 0x3F)); }
    }
    u8[o] = '\0';
    arg_name_sns[i] = tmp_string_name(u8, o);
    free(u8);
    arg_class_sns[i] = tmp_string_name("", 0);
    arg_hint_strs[i] = tmp_string_utf8("", 0);
    arg_infos[i].name = arg_name_sns[i];
    arg_infos[i].class_name = arg_class_sns[i];
    arg_infos[i].hint = 0 /* PROPERTY_HINT_NONE */;
    arg_infos[i].hint_string = arg_hint_strs[i];
    arg_infos[i].usage = 6 /* PROPERTY_USAGE_DEFAULT */;
    metas[i] = GDEXTENSION_METHOD_ARGUMENT_METADATA_NONE;
  }
  info.argument_count = (uint32_t)argc;
  info.arguments_info = arg_infos;
  info.arguments_metadata = metas;
  info.default_argument_count = 0;
  info.default_arguments = NULL;

  void *class_sn = tmp_string_name(reg->name, (int32_t)strlen(reg->name));
  g_register_method(g_lib, class_sn, &info);
  del_string_name(class_sn);
  del_string_name(name_sn);
  del_string_name(ret_name_sn);
  del_string_name(ret_class_sn);
  del_string(ret_hint_str);
  for (int32_t i = 0; i < argc; i++) {
    del_string_name(arg_name_sns[i]);
    del_string_name(arg_class_sns[i]);
    del_string(arg_hint_strs[i]);
  }
  return 1;
}
int32_t gmb_register_class_property(int64_t class_id, moonbit_string_t name,
                                    int32_t type, int32_t hint,
                                    moonbit_string_t hint_string,
                                    int32_t usage, moonbit_string_t setter,
                                    moonbit_string_t getter) {
  GmbClassReg *reg = find_class(class_id);
  if (!reg) return 0;
  GDExtensionPropertyInfo info;
  memset(&info, 0, sizeof(info));
  info.type = (GDExtensionVariantType)type;
  void *name_sn = sn_from_moonbit(name);
  void *class_sn = tmp_string_name(reg->name, (int32_t)strlen(reg->name));
  void *empty_sn = tmp_string_name("", 0);
  /* hint_string is a Godot String built from MoonBit UTF-16. */
  void *hs = g_mem_alloc(8);
  g_string_new_with_utf16(hs, hint_string, Moonbit_array_length(hint_string), 1);
  info.name = name_sn;
  info.class_name = empty_sn;
  info.hint = (uint32_t)hint;
  info.hint_string = hs;
  info.usage = (uint32_t)usage;
  void *setter_sn = sn_from_moonbit(setter);
  void *getter_sn = sn_from_moonbit(getter);
  g_register_property(g_lib, class_sn, &info, setter_sn, getter_sn);
  del_string_name(name_sn);
  del_string_name(class_sn);
  del_string_name(empty_sn);
  del_string(hs);
  del_string_name(setter_sn);
  del_string_name(getter_sn);
  return 1;
}
int32_t gmb_register_class_signal(int64_t class_id, moonbit_string_t name,
                                  void *arg_types_array, void *arg_names_array) {
  GmbClassReg *reg = find_class(class_id);
  if (!reg) return 0;
  int32_t argc = Moonbit_array_length(arg_types_array);
  if (argc > 32) return 0;
  int32_t *atypes = (int32_t *)arg_types_array;
  moonbit_string_t *anames = (moonbit_string_t *)arg_names_array;
  GDExtensionPropertyInfo arg_infos[32];
  void *sns[32 * 2];
  void *hss[32];
  for (int32_t i = 0; i < argc; i++) {
    memset(&arg_infos[i], 0, sizeof(GDExtensionPropertyInfo));
    arg_infos[i].type = (GDExtensionVariantType)atypes[i];
    moonbit_string_t an = anames[i];
    int32_t l = Moonbit_array_length(an);
    char *u8 = (char *)malloc((size_t)l * 3 + 1);
    int32_t o = 0;
    for (int32_t j = 0; j < l; j++) {
      uint32_t cp = an[j];
      if (cp < 0x80) u8[o++] = (char)cp;
      else if (cp < 0x800) { u8[o++] = (char)(0xC0 | (cp >> 6)); u8[o++] = (char)(0x80 | (cp & 0x3F)); }
      else { u8[o++] = (char)(0xE0 | (cp >> 12)); u8[o++] = (char)(0x80 | ((cp >> 6) & 0x3F)); u8[o++] = (char)(0x80 | (cp & 0x3F)); }
    }
    u8[o] = '\0';
    sns[i * 2] = tmp_string_name(u8, o);
    free(u8);
    sns[i * 2 + 1] = tmp_string_name("", 0);
    hss[i] = tmp_string_utf8("", 0);
    arg_infos[i].name = sns[i * 2];
    arg_infos[i].class_name = sns[i * 2 + 1];
    arg_infos[i].hint = 0 /* PROPERTY_HINT_NONE */;
    arg_infos[i].hint_string = hss[i];
    arg_infos[i].usage = 6 /* PROPERTY_USAGE_DEFAULT */;
  }
  void *class_sn = tmp_string_name(reg->name, (int32_t)strlen(reg->name));
  void *sig_sn = sn_from_moonbit(name);
  g_register_signal(g_lib, class_sn, sig_sn, arg_infos, (GDExtensionInt)argc);
  del_string_name(class_sn);
  del_string_name(sig_sn);
  for (int32_t i = 0; i < argc; i++) {
    del_string_name(sns[i * 2]);
    del_string_name(sns[i * 2 + 1]);
    del_string(hss[i]);
  }
  return 1;
}

/* ---- Dispatch helpers for the MoonBit side ----------------------------- */
void *gmb_dispatch_args_variant(void *args, int32_t i) {
  return ((void **)args)[i];
}
void *gmb_dispatch_args_storage(void *args, int32_t i) {
  return ((void **)args)[i];
}
void gmb_dispatch_set_error(void *error, int32_t type, int32_t argument,
                            int32_t expected) {
  GDExtensionCallError *e = (GDExtensionCallError *)error;
  e->error = (GDExtensionCallErrorType)type;
  e->argument = argument;
  e->expected = expected;
}
void gmb_dispatch_copy_variant(void *ret, void *value) {
  g_variant_new_copy(ret, value);
}
void gmb_dispatch_write_string(void *out, moonbit_string_t s) {
  g_string_new_with_utf16(out, s, Moonbit_array_length(s), 1);
}

/* ---- Custom callable trampolines --------------------------------------- */
static void callable_tramp_call(void *userdata, const GDExtensionConstVariantPtr *args,
                                GDExtensionInt argc, GDExtensionVariantPtr ret,
                                GDExtensionCallError *error) {
  if (gmb_dispatch_callable_call) gmb_dispatch_callable_call((int64_t)(intptr_t)userdata, (void *)args,
                             (int32_t)argc, ret, error);
}
static void callable_tramp_free(void *userdata) {
  if (gmb_dispatch_callable_free) gmb_dispatch_callable_free((int64_t)(intptr_t)userdata);
}
static GDExtensionBool callable_tramp_is_valid(void *userdata) {
  (void)userdata;
  return 1;
}
static uint32_t callable_tramp_hash(void *userdata) {
  return (uint32_t)((int64_t)(intptr_t)userdata * 2654435761u);
}
static GDExtensionBool callable_tramp_equal(void *a, void *b) { return a == b; }
static GDExtensionBool callable_tramp_less(void *a, void *b) { return a < b; }
void gmb_callable_custom_new(int64_t fn_id, void *out) {
  GDExtensionCallableCustomInfo2 info;
  memset(&info, 0, sizeof(info));
  info.callable_userdata = (void *)(intptr_t)fn_id;
  info.token = g_lib;
  info.call_func = callable_tramp_call;
  info.is_valid_func = callable_tramp_is_valid;
  info.free_func = callable_tramp_free;
  info.hash_func = callable_tramp_hash;
  info.equal_func = callable_tramp_equal;
  info.less_than_func = callable_tramp_less;
  g_callable_custom_create2(out, &info);
}

/* ---- Packed array element access --------------------------------------- */
static GDExtensionInterfacePackedByteArrayOperatorIndex g_packed_byte_index;
static GDExtensionInterfacePackedInt32ArrayOperatorIndex g_packed_i32_index;
static GDExtensionInterfacePackedInt64ArrayOperatorIndex g_packed_i64_index;
static GDExtensionInterfacePackedFloat32ArrayOperatorIndex g_packed_f32_index;
static GDExtensionInterfacePackedFloat64ArrayOperatorIndex g_packed_f64_index;
static GDExtensionInterfacePackedStringArrayOperatorIndex g_packed_string_index;
static GDExtensionInterfacePackedVector2ArrayOperatorIndex g_packed_v2_index;
static GDExtensionInterfacePackedVector3ArrayOperatorIndex g_packed_v3_index;
static GDExtensionInterfacePackedVector4ArrayOperatorIndex g_packed_v4_index;
static GDExtensionInterfacePackedColorArrayOperatorIndex g_packed_color_index;
static int g_packed_loaded = 0;
static void load_packed(void) {
  if (g_packed_loaded || !g_gp) return;
  g_packed_byte_index = (GDExtensionInterfacePackedByteArrayOperatorIndex)g_gp("packed_byte_array_operator_index");
  g_packed_i32_index = (GDExtensionInterfacePackedInt32ArrayOperatorIndex)g_gp("packed_int32_array_operator_index");
  g_packed_i64_index = (GDExtensionInterfacePackedInt64ArrayOperatorIndex)g_gp("packed_int64_array_operator_index");
  g_packed_f32_index = (GDExtensionInterfacePackedFloat32ArrayOperatorIndex)g_gp("packed_float32_array_operator_index");
  g_packed_f64_index = (GDExtensionInterfacePackedFloat64ArrayOperatorIndex)g_gp("packed_float64_array_operator_index");
  g_packed_string_index = (GDExtensionInterfacePackedStringArrayOperatorIndex)g_gp("packed_string_array_operator_index");
  g_packed_v2_index = (GDExtensionInterfacePackedVector2ArrayOperatorIndex)g_gp("packed_vector2_array_operator_index");
  g_packed_v3_index = (GDExtensionInterfacePackedVector3ArrayOperatorIndex)g_gp("packed_vector3_array_operator_index");
  g_packed_v4_index = (GDExtensionInterfacePackedVector4ArrayOperatorIndex)g_gp("packed_vector4_array_operator_index");
  g_packed_color_index = (GDExtensionInterfacePackedColorArrayOperatorIndex)g_gp("packed_color_array_operator_index");
  g_packed_loaded = 1;
}
void *gmb_packed_index_ptr(int32_t type, void *storage, int64_t index) {
  load_packed();
  switch (type) {
    case 29: return g_packed_byte_index(storage, (GDExtensionInt)index);
    case 30: return g_packed_i32_index(storage, (GDExtensionInt)index);
    case 31: return g_packed_i64_index(storage, (GDExtensionInt)index);
    case 32: return g_packed_f32_index(storage, (GDExtensionInt)index);
    case 33: return g_packed_f64_index(storage, (GDExtensionInt)index);
    case 34: return g_packed_string_index(storage, (GDExtensionInt)index);
    case 35: return g_packed_v2_index(storage, (GDExtensionInt)index);
    case 36: return g_packed_v3_index(storage, (GDExtensionInt)index);
    case 38: return g_packed_v4_index(storage, (GDExtensionInt)index);
    case 37: return g_packed_color_index(storage, (GDExtensionInt)index);
    default: return NULL;
  }
}
