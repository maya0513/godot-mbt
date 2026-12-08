/* godot-mbt host: thin C entry point for the GDExtension.
 *
 * The shared library links the MoonBit foreign_library static archive
 * (bridge package). On initialize we run moonbit_init() once, hand the
 * GDExtension interface pointers to the raw layer, and forward the
 * initialization levels to MoonBit.
 */
#include "gdextension_interface.h"

#include <stdint.h>
#include <stdio.h>

/* Provided by the raw layer (raw_stub.c). */
extern void gmb_set_interface(void *get_proc_address, void *library);

#if defined(_WIN32)
/* MSVC has no weak externs, so on Windows the host hands the bridge
 * package's dispatch entry points to the raw layer explicitly. */
extern void gmb_set_dispatchers(void *create, void *free_fn,
                                void *notification, void *virtual_fn,
                                void *method, void *to_string, void *bind,
                                void *callable_call, void *callable_free);
extern int64_t gmb_dispatch_create(int64_t class_id);
extern void gmb_dispatch_free(int64_t class_id, int64_t token);
extern void gmb_dispatch_notification(int64_t class_id, int64_t token,
                                      int32_t what, int32_t reversed);
extern void gmb_dispatch_virtual(int64_t token, int32_t vindex,
                                 void *args, void *ret);
extern void gmb_dispatch_method(int64_t class_id, int64_t token,
                                int64_t method_index, void *args,
                                int32_t argc, void *ret, void *error);
extern int32_t gmb_dispatch_to_string(int64_t class_id, int64_t token,
                                      void *ret_string_storage);
extern void gmb_dispatch_bind(int64_t class_id, int64_t token, void *obj);
extern void gmb_dispatch_callable_call(int64_t fn_id, void *args,
                                       int32_t argc, void *ret,
                                       void *error);
extern void gmb_dispatch_callable_free(int64_t fn_id);
#define GMB_EXPORT __declspec(dllexport)
#else
#define GMB_EXPORT
#endif

/* Provided by the MoonBit runtime (linked from the bridge archive). */
extern void moonbit_init(void);

/* Provided by the MoonBit bridge package. */
extern void godot_mbt_on_initialize(int32_t level);
extern void godot_mbt_on_deinitialize(int32_t level);

static GDExtensionInterfaceGetProcAddress g_gp;
static GDExtensionClassLibraryPtr g_lib;
static int g_moonbit_started = 0;

static void gmb_initialize(void *userdata,
                           GDExtensionInitializationLevel level) {
  (void)userdata;
  if (!g_moonbit_started) {
    g_moonbit_started = 1;
#if defined(_WIN32)
    gmb_set_dispatchers(
        (void *)gmb_dispatch_create, (void *)gmb_dispatch_free,
        (void *)gmb_dispatch_notification, (void *)gmb_dispatch_virtual,
        (void *)gmb_dispatch_method, (void *)gmb_dispatch_to_string,
        (void *)gmb_dispatch_bind, (void *)gmb_dispatch_callable_call,
        (void *)gmb_dispatch_callable_free);
#endif
    moonbit_init();
    gmb_set_interface((void *)g_gp, (void *)g_lib);
    fprintf(stderr, "[godot-mbt host] moonbit_init done\n");
  }
  godot_mbt_on_initialize((int32_t)level);
}

static void gmb_deinitialize(void *userdata,
                             GDExtensionInitializationLevel level) {
  (void)userdata;
  godot_mbt_on_deinitialize((int32_t)level);
}

GMB_EXPORT GDExtensionBool godot_mbt_init(
    GDExtensionInterfaceGetProcAddress get_proc_address,
    GDExtensionClassLibraryPtr library,
    GDExtensionInitialization *initialization) {
  g_gp = get_proc_address;
  g_lib = library;
  initialization->minimum_initialization_level =
      GDEXTENSION_INITIALIZATION_CORE;
  initialization->userdata = NULL;
  initialization->initialize = gmb_initialize;
  initialization->deinitialize = gmb_deinitialize;
  return 1;
}
