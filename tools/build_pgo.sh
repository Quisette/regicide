#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
. ./env.sh

export CC="$PWD/tools/clang-rocketlake"
export BLOOD_CC="$PWD/tools/clang-rocketlake"
PROFDATA="$(command -v llvm-profdata || echo "$HOME/.local/llvm-19/bin/llvm-profdata")"
PGO_DIR="$(mktemp -d /tmp/regicide_pgo.XXXXXX)"
trap 'rm -rf "$PGO_DIR" ./regicide_pgo_gen' EXIT

echo "=== [1/4] Building PGO-instrumented binary (rocketlake + LTO) ==="
blood build regicide.main -o ./regicide_pgo_gen --opt=3 --lto=full --pgo=generate="$PGO_DIR"

echo "=== [2/4] Collecting PGO profiles (NNUE bench + MultiPV/searchmoves UCI) ==="
./regicide_pgo_gen --eval-file data/regicide.rnue --bench 12 1 > /dev/null
printf 'uci\nsetoption name Hash value 64\nsetoption name MultiPV value 4\nposition startpos\ngo depth 10\nposition fen r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1\ngo depth 9 searchmoves d5e6 e2a6 f3f6\n' | ./regicide_pgo_gen --eval-file data/regicide.rnue > /dev/null
"$PROFDATA" merge -o "$PGO_DIR/merged.profdata" "$PGO_DIR"/*.profraw

echo "=== [3/4] Building final Rocketlake + LTO + PGO ./regicide ==="
blood build regicide.main -o ./regicide --opt=3 --lto=full --pgo=use="$PGO_DIR/merged.profdata"

echo "=== [4/4] Building ./regicide_match ==="
blood build harness.main -o ./regicide_match --opt=3 --lto=full

echo "=== Done! ==="
