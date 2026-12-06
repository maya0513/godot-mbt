#!/bin/sh
# MOON_CC_WRAPPER: force -fPIC on every C compile moon performs
# (runtime, generated C, stubs) so the foreign_library archive can be
# linked into the GDExtension shared library.
comp="$1"; shift
exec "$comp" -fPIC "$@"
