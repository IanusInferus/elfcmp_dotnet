#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

gcc -O2 -Wall -Wextra -fPIC -shared \
    -Wl,-soname,libcompat.so \
    "$SCRIPT_DIR/memfd_create_compat.c" \
    -o "$SCRIPT_DIR/libcompat.so"
