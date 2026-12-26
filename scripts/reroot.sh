#!/usr/bin/env bash
# K60U (corot) temporary KernelSU root - Linux / macOS / Git Bash launcher.
# Target kernel: 5.15.197-android13-8-00017-g6a42d5ffa908-ab15936251
# Usage: ADB=/path/to/adb SER=optional-serial bash scripts/reroot.sh
ADB="${ADB:-adb}"
SER="${SER:-}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
BIN="$ROOT/bin"
EXPECTED_KERNEL="5.15.197-android13-8-00017-g6a42d5ffa908-ab15936251"

if ! command -v "$ADB" >/dev/null 2>&1; then
    echo "[!] adb not found: $ADB"
    echo "    Put adb on PATH or set ADB to the full path of adb."
    exit 1
fi

adb_run() {
    if [ -n "$SER" ]; then
        "$ADB" -s "$SER" "$@"
    else
        "$ADB" "$@"
    fi
}

echo "[*] Waiting for the device (connect over USB, unlock it, keep USB debugging enabled)..."
if ! adb_run wait-for-device; then
    echo "[!] adb wait-for-device failed"
    exit 1
fi

root_out="$(adb_run shell "su -c id 2>/dev/null" 2>/dev/null)"
if printf '%s\n' "$root_out" | grep -q 'uid=0'; then
    echo "[+] Temporary root is already active (su returned uid=0). Nothing to do."
    exit 0
fi

module_state="$(adb_run shell "grep -q '^kernelsu ' /proc/modules 2>/dev/null && echo yes || echo no" 2>/dev/null | tr -d '\r')"
if [ "$module_state" = "yes" ]; then
    echo "[!] The kernelsu module is already loaded, but su did not return uid=0."
    echo "    Do NOT run EXP again on this boot. Fully reboot the phone (not a soft reboot), then rerun this script."
    exit 1
fi

kernel="$(adb_run shell "uname -r" 2>/dev/null | tr -d '\r')"
if [ "$kernel" != "$EXPECTED_KERNEL" ]; then
    echo "[!] Unsupported kernel: $kernel"
    echo "    This package only supports: $EXPECTED_KERNEL"
    echo "    Running the exploit on another kernel can crash or panic the device. Aborting."
    exit 1
fi

device="$(adb_run shell "getprop ro.product.device" 2>/dev/null | tr -d '\r')"
if [ "$device" != "corot" ]; then
    echo "[!] Unexpected device codename: $device (expected corot). Aborting."
    exit 1
fi

enforce="$(adb_run shell "getenforce" 2>/dev/null | tr -d '\r')"
if [ "$enforce" != "Enforcing" ]; then
    echo "[!] SELinux state is '$enforce' (expected Enforcing). Aborting."
    exit 1
fi

shell_id="$(adb_run shell "id" 2>/dev/null | tr -d '\r')"
if ! printf '%s\n' "$shell_id" | grep -Eq '(^|[^0-9])3011([^0-9]|$)'; then
    echo "[!] The adb shell user lacks group 3011 (uhid). Aborting."
    echo "    Got: $shell_id"
    exit 1
fi
if ! printf '%s\n' "$shell_id" | grep -Eq '(^|[^0-9])3012([^0-9]|$)'; then
    echo "[!] The adb shell user lacks group 3012 (readtracefs). Aborting."
    echo "    Got: $shell_id"
    exit 1
fi

pm_out="$(adb_run shell "pm path me.weishu.kernelsu" 2>/dev/null || true)"
if ! printf '%s\n' "$pm_out" | grep -q 'package:'; then
    apk="$ROOT/manager/KernelSU_v3.3.2_32767-release.apk"
    echo "[!] KernelSU manager (me.weishu.kernelsu) is not installed."
    printf '    Install it first: adb install "%s"\n' "$apk"
    echo "    Then rerun this script."
    exit 1
fi

for f in "$BIN/exp" "$BIN/ko-syms-5.15.197-corot.txt" "$BIN/ksu-a13.ko" "$BIN/ksud"; do
    if [ ! -f "$f" ]; then
        echo "[!] Missing release file: $f"
        exit 1
    fi
done

push_file() {
    if ! adb_run push "$1" "$2" >/dev/null; then
        echo "[!] adb push failed: $1"
        exit 1
    fi
}

echo "[*] Pushing binaries and the corot symbol table..."
push_file "$BIN/exp" "/data/local/tmp/exp"
push_file "$BIN/ko-syms-5.15.197-corot.txt" "/data/local/tmp/ko-syms-5.15.178.txt"
push_file "$BIN/ksu-a13.ko" "/data/local/tmp/ksu-a13.ko"
push_file "$BIN/ksud" "/data/local/tmp/ksud"

if ! adb_run shell "chmod 755 /data/local/tmp/exp /data/local/tmp/ksud && chmod 644 /data/local/tmp/ksu-a13.ko /data/local/tmp/ko-syms-5.15.178.txt"; then
    echo "[!] adb chmod failed"
    exit 1
fi

echo "[*] Starting EXP. This usually takes 1-3 minutes; keep USB connected and the screen on."
if ! adb_run shell 'rm -f /data/local/tmp/exp-run.log /data/local/tmp/go.flag /data/local/tmp/ksu.cfg /data/local/tmp/cve99491.out /data/local/tmp/cve99491.exec.out /data/local/tmp/cve99491.sh.out /data/local/tmp/cve99491.ksu.out; cd /data/local/tmp && (nohup ./exp > /data/local/tmp/exp-run.log 2>&1 < /dev/null &); sleep 1; pidof exp || true'; then
    echo "[!] Failed to launch EXP"
    exit 1
fi

still=1
i=0
while [ "$i" -lt 120 ]; do
    i=$((i + 1))
    sleep 2
    pids="$(adb_run shell "pidof exp 2>/dev/null" 2>/dev/null | tr -d '\r')"
    if [ -z "$(printf '%s' "$pids" | tr -d '[:space:]')" ]; then
        state="$(adb_run get-state 2>/dev/null | tr -d '\r')"
        if [ "$state" != "device" ]; then
            echo "[!] The device is no longer reachable. EXP may have caused a reboot or panic."
            echo "    Reconnect the phone, wait for it to boot, and check its state before trying again."
            exit 1
        fi
        still=0
        break
    fi
    if [ $((i % 15)) -eq 0 ]; then
        echo "    ...EXP still running ($((i * 2)) s)"
    fi
done

if [ "$still" -eq 1 ]; then
    echo "[!] EXP is still running after 240 seconds. Showing the log so far; do not start another copy."
fi

echo
echo "[*] EXP log (/data/local/tmp/exp-run.log):"
adb_run shell "cat /data/local/tmp/exp-run.log 2>/dev/null || echo '(no log file)'"

echo
echo "[*] Verifying temporary root:"
verify="$(adb_run shell "su -c 'id; getenforce; cat /proc/self/attr/current'" 2>/dev/null || true)"
printf '%s\n' "$verify"
if ! printf '%s\n' "$verify" | grep -q 'uid=0'; then
    echo "[!] Verification failed: su did not return uid=0. Do not run EXP again on this boot."
    echo "    Save the log above and see docs/VALIDATION.md for the known failure states."
    exit 1
fi

echo
echo "[+] Success: temporary root is active."
echo "    Expected: uid=0(root), Enforcing, context u:r:ksu:s0."
exit 0