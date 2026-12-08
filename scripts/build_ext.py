#!/usr/bin/env python3
"""Build the godot-mbt GDExtension shared library for the host OS.

Runs `moon build --target native --release bridge`, links the thin C
host with the resulting MoonBit static archive, and copies the shared
library into demo/bin, sample/bin and bench/bin under the OS-specific
name (godot_mbt.so / .dll / .dylib).
"""
import os
import platform
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PROJECTS = ("demo", "sample", "bench")


def run(cmd, env=None):
    print("+", " ".join(str(c) for c in cmd), flush=True)
    if platform.system() == "Windows":
        # CreateProcess cannot execute extensionless mise shims that
        # bash resolves fine; go through the shell instead.
        subprocess.run(" ".join(f'"{c}"' if " " in str(c) else str(c)
                                for c in cmd),
                       check=True, env=env, cwd=ROOT, shell=True)
    else:
        subprocess.run([str(c) for c in cmd], check=True, env=env, cwd=ROOT)


def main():
    system = platform.system()
    env = dict(os.environ)
    if system != "Windows":
        # Force -fPIC so the archive can be linked into a shared library.
        env["MOON_CC_WRAPPER"] = str(ROOT / "scripts" / "ccwrap-pic.sh")
    run(["moon", "build", "--target", "native", "--release", "bridge"], env=env)

    bridge_dir = ROOT / "_build" / "native" / "release" / "build" / "bridge"
    archives = sorted(bridge_dir.glob("*.a")) + sorted(bridge_dir.glob("*.lib"))
    if not archives:
        sys.exit(f"no static archive found in {bridge_dir}")
    archive = archives[0]
    host_c = ROOT / "host" / "godot_mbt.c"

    if system == "Windows":
        out_name = "godot_mbt.dll"
    elif system == "Darwin":
        out_name = "godot_mbt.dylib"
    else:
        out_name = "godot_mbt.so"
    out = ROOT / "demo" / "bin" / out_name
    out.parent.mkdir(parents=True, exist_ok=True)

    if system == "Windows":
        # moon compiles with MSVC on Windows, so prefer cl and match
        # its /MT runtime; a mingw/clang link would clash with the
        # MSVC-format archive.
        cl = shutil.which("cl")
        gcc = (shutil.which("clang") or shutil.which("gcc")
               or shutil.which("cc"))
        if cl:
            run([cl, "/LD", "/MT", "/Ihost", host_c, archive,
                 "/Fe:" + str(out)])
        elif gcc:
            run([gcc, "-shared", "-Ihost", host_c, archive, "-o", out])
        else:
            sys.exit("no C compiler found (need cl, clang, gcc or cc)")
    else:
        run(["cc", "-fPIC", "-shared", "-Ihost", host_c, archive,
             "-o", out, "-lm"])

    for proj in PROJECTS[1:]:
        dest = ROOT / proj / "bin" / out_name
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(out, dest)

    if system == "Darwin":
        # Ad-hoc sign every copy so macOS allows dlopen without a
        # developer certificate. This is for local / CI verification
        # only; distribution needs real signing and notarization.
        for proj in PROJECTS:
            run(["codesign", "--force", "--sign", "-",
                 ROOT / proj / "bin" / out_name])

    print(f"built {out_name} -> demo/bin, sample/bin, bench/bin")


if __name__ == "__main__":
    main()
