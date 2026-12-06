# godot-mbt

MoonBit language bindings for the Godot game engine (Godot 4.7.2, GDExtension).

`maya0513/godot-mbt` lets you write Godot game logic in MoonBit.
The extension is a native shared library: a thin C host exposes the
GDExtension entry point, and MoonBit code (native target) is linked
into it.

Status: Phase 0 — project skeleton only. The empty extension loads
into Godot; no Godot classes or Variant support yet.

Layers (dependencies flow one way, api -> core -> raw):

- `raw/` — generated 1:1 bindings to the GDExtension C interface.
  This is the only package where FFI may live.
- `core/` — safe foundation: Variant, String, Object lifetime.
- `api/` — user-facing class wrappers and class registration.
- `bindgen/` — generator producing `raw/` from `extension_api.json`.
