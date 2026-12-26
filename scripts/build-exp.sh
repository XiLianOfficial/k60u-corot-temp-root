#!/usr/bin/env bash
# Rebuild the adapted EXP from the included source tree.
# Tested with Android NDK r27c (clang 18.0.3), target aarch64-linux-android24.
# Usage: NDK=/path/to/android-ndk-r27c bash scripts/build-exp.sh
set -u
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SRC="$ROOT/src/cve-2026-99491"
OUT="${OUT:-$ROOT/bin/exp.rebuilt}"
NDK="${NDK:-}"

if [ -z "$NDK" ]; then
    for candidate in /opt/android-ndk-r29 /opt/android-ndk-r27c "$HOME/android-ndk-r29" "$HOME/android-ndk-r27c"; do
        if [ -d "$candidate" ]; then
            NDK="$candidate"
            break
        fi
    done
fi
if [ -z "$NDK" ] || [ ! -d "$NDK" ]; then
    echo "[!] Android NDK not found. Set NDK to an extracted NDK directory (tested with r27c)."
    exit 1
fi

case "$(uname -s)" in
    Linux*) HOST_TAG=linux-x86_64 ;;
    Darwin*) HOST_TAG=darwin-x86_64 ;;
    MINGW*|MSYS*|CYGWIN*) HOST_TAG=windows-x86_64 ;;
    *) echo "[!] Unsupported host: $(uname -s)"; exit 1 ;;
esac

CLANG="$NDK/toolchains/llvm/prebuilt/$HOST_TAG/bin/aarch64-linux-android24-clang"
if [ -f "$CLANG.cmd" ]; then
    CLANG="$CLANG.cmd"
fi
if [ ! -e "$CLANG" ]; then
    echo "[!] Compiler not found: $CLANG"
    exit 1
fi

mkdir -p "$(dirname "$OUT")"
echo "[*] Building $OUT"
if ! "$CLANG" -O2 -g -Wall -Wextra -Wno-unused-parameter -fPIE -fstack-protector-strong -pie -o "$OUT" "$SRC/src/exp.c" "$SRC/src/ko_patch.c" "$SRC/src/ksu_boot.c"; then
    echo "[!] Build failed."
    exit 1
fi

if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$OUT"
elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$OUT"
else
    echo "(sha256sum/shasum not available; hash not printed)"
fi

echo
echo "Reference binary: $ROOT/bin/exp"
echo "  sha256 27355ab693b1627460d062fa813f952f45aa808028e7f9418c41f3ff15ab1f4c"
echo "The reference binary was reproduced byte-identically from the original checkout path with NDK r27c."
echo "A build from a different directory can differ because -g embeds DWARF paths."
exit 0