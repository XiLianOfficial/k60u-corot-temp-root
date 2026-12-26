#!/system/bin/sh
# Manual KernelSU userspace install fallback (device-side).
# This mirrors the manual bring-up steps used after the recorded EXP run failed
# to find libksud.so at lib/arm64-v8a. With the fixed bin/exp this is normally
# NOT needed. It requires an existing uid-0 root shell; do not run it as shell.
if [ "$(id -u)" != "0" ]; then
    echo "[-] This script must run as uid 0 (a root shell)."
    exit 1
fi
if [ ! -f /data/local/tmp/ksud ]; then
    echo "[-] /data/local/tmp/ksud is missing. Push bin/ksud there first."
    exit 1
fi
mkdir -p /data/adb/ksu/bin /data/adb/modules || exit 1
cp /data/local/tmp/ksud /data/adb/ksud || exit 1
chmod 755 /data/adb/ksud || exit 1
chcon u:object_r:ksu_file:s0 /data/adb/ksud || exit 1
ln -sf /data/adb/ksud /data/adb/ksu/bin/su || exit 1
ln -sf /data/adb/ksud /data/adb/ksu/bin/ksud || exit 1
/data/adb/ksud install
rc=$?
echo "INSTALL_RC=$rc"
id
exit $rc