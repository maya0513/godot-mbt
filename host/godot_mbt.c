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

GDExtensionBool godot_mbt_init(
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
