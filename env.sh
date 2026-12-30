#!/usr/bin/env bash
export PATH="$HOME/.blood/bin:$PATH"
if [ -x "$HOME/.local/llvm-19/bin/clang" ]; then
    export PATH="$HOME/.local/llvm-19/bin:$PATH"
    export BLOOD_CC="$HOME/.local/llvm-19/bin/clang"
fi
