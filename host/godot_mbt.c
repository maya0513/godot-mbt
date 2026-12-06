/* godot-mbt: minimal GDExtension host (Phase 0).
 *
 * This thin C host is the shared library Godot loads. It only exposes
 * the GDExtension entry point and registers empty initialize /
 * deinitialize callbacks; no classes are registered yet.
 * Linking the MoonBit static archive and calling moonbit_init()
 * is Phase 1 work.
 */
#include "gdextension_interface.h"

#include <stddef.h>

static void godot_mbt_initialize(void *userdata,
                                 GDExtensionInitializationLevel level) {
    (void)userdata;
    (void)level;
}

static void godot_mbt_deinitialize(void *userdata,
                                   GDExtensionInitializationLevel level) {
    (void)userdata;
    (void)level;
}

GDExtensionBool __attribute__((visibility("default")))
godot_mbt_init(GDExtensionInterfaceGetProcAddress p_get_proc_address,
               GDExtensionClassLibraryPtr p_library,
               GDExtensionInitialization *r_initialization) {
    (void)p_get_proc_address;
    (void)p_library;

    r_initialization->minimum_initialization_level =
        GDEXTENSION_INITIALIZATION_SCENE;
    r_initialization->userdata = NULL;
    r_initialization->initialize = godot_mbt_initialize;
    r_initialization->deinitialize = godot_mbt_deinitialize;
    return 1;
}
