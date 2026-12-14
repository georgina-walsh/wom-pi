#!/usr/bin/env bash

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

export LIBGL_ALWAYS_SOFTWARE=1

exec godot \
    --path "$PROJECT_ROOT/frontend" \
    --rendering-method gl_compatibility \
    --display-server wayland