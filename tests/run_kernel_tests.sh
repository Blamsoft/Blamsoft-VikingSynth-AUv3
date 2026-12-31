#!/bin/sh
# Compile and run the host-free Viking DSP kernel tests.
# Works on Linux (g++) and macOS (clang++). AddressSanitizer checks leaks
# and writes past the end of an output block.
set -eu
ROOT="$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

CXX="${CXX:-g++}"
if ! command -v "$CXX" >/dev/null 2>&1; then
    CXX=clang++
fi

"$CXX" -std=c++17 -DKERNEL_TEST \
    -fsanitize=address,undefined -fno-omit-frame-pointer -g \
    -include cmath \
    -I"$ROOT/tests/shim" \
    -I"$ROOT/VK1/iOSAUInstrument/VikingFramework" \
    -x c++ "$ROOT/tests/kernel_block_test.cpp" \
    -x c++ "$ROOT/VK1/iOSAUInstrument/VikingFramework/dsp.cpp" \
    -x c++ "$ROOT/VK1/iOSAUInstrument/VikingFramework/circular.cpp" \
    -x c++ "$ROOT/VK1/iOSAUInstrument/VikingFramework/DSPKernel.mm" \
    -lm \
    -o /tmp/viking_kernel_block_test

/tmp/viking_kernel_block_test
