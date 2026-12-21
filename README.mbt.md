# godot-mbt

MoonBit language bindings for the Godot game engine (Godot 4.8, GDExtension).

`maya0513/godot-mbt` lets you write Godot game logic in MoonBit.
The extension is a native shared library: a thin C host exposes the
GDExtension entry point, and MoonBit code (native target) is linked
into it.

- Repository: https://github.com/maya0513/godot-mbt
- Platforms: Linux x86_64, Windows x86_64, macOS arm64
- Godot version: 4.8 (pinned)

Versioning follows semver; a change of the targeted Godot version is
treated as a breaking change (a minor bump while in 0.x).

| godot-mbt | Godot |
|---|---|
| 0.2.0 | 4.8 |
| 0.1.0 | 4.7.2 |

Layers (dependencies flow one way, api -> core -> raw):

- `raw/` — 1:1 low-level layer over the GDExtension C interface.
  This is the only package where FFI may live.
- `core/` — safe foundation: Variant, String, math and collection
  types, Object lifetime management.
- `api/` — generated class wrappers for all Godot classes, plus
  user-class registration (contract traits + a declarative builder).
- `bindgen/` — generator producing the bindings from
  `extension_api.json`.

To use the bindings in a game you also need a bridge package and
the C host in your own project; the repository's `host/`, `bridge/`,
`scripts/build_ext.py` and the `demo/` / `sample/` projects are the
working template. See the repository README and docs/api-guide.md.
