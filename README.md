# Redmi K60 Ultra (corot) — Temporary KernelSU Root

**One phone. One firmware build. A research proof of concept.**

This kit gains temporary KernelSU LKM root on a **Redmi K60 Ultra (corot)** running stock **HyperOS OS4.0.3.0.XMLCNXM (Android 17)** with kernel **5.15.197-android13-8-00017-g6a42d5ffa908-ab15936251**. It is an adaptation of [woshigenm/CVE-2026-99491](https://github.com/woshigenm/CVE-2026-99491) to this exact kernel. The bootloader stays locked and no boot or system partition is modified. Root is in kernel memory and disappears after a full reboot.

> [!WARNING]
> **Security research only.** This is a kernel memory-corruption exploit. A failed run can panic, reboot, or corrupt the phone. Back up your data, keep the phone charged, and use it only on a device you own and can recover. There is no warranty.

## Verified target

| Item | Value |
| --- | --- |
| Device | Redmi K60 Ultra, codename corot |
| System | HyperOS OS4.0.3.0.XMLCNXM, Android 17 (API 37) |
| Kernel | 5.15.197-android13-8-00017-g6a42d5ffa908-ab15936251 |
| Build fingerprint | Redmi/corot/corot:17/CP2A.260605.016/OS4.0.3.0.XMLCNXM:user/release-keys |
| Bootloader | Locked (not modified by this kit) |
| SELinux | Enforcing before and after the run |
| Shell groups | uhid (3011) and readtracefs (3012) among a non-root shell |
| Manager | KernelSU v3.3.2 (32767-7), package me.weishu.kernelsu |

The exact kernel release string is a hard requirement. The offsets in this kit were derived from the vmlinux of this build. Do not use it on another phone, another build, or after an OTA, even if the version number looks similar.

The official full OTA package used for offset analysis was published on 2026-12-16:

[corot-ota_full-OS4.0.3.0.XMLCNXM-user-17.0-c4c5842cd5.zip](https://bkt-sgp-miui-ota-update-alisgp.oss-ap-southeast-1.aliyuncs.com/OS4.0.3.0.XMLCNXM/corot-ota_full-OS4.0.3.0.XMLCNXM-user-17.0-c4c5842cd5.zip)

The 64 MiB boot image was decompressed and its ARM64 kernel was used for kallsyms extraction and BTF verification. The microarchitecture details are in [docs/OFFSETS.md](docs/OFFSETS.md).

## What is in the box

| Path | What it is |
| --- | --- |
| bin/exp | Prebuilt aarch64 exploit, 177,248 bytes, built from the patched source in src/ |
| bin/ksu-a13.ko | Official KernelSU v3.3.2 LKM for android13-5.15 |
| bin/ksud | KernelSU userspace binary taken from the manager APK entry lib/arm64-v8a/libksud.so |
| bin/ko-syms-5.15.197-corot.txt | 247 link-time kernel symbols for this build; pushed to the phone as ko-syms-5.15.178.txt |
| manager/KernelSU_v3.3.2_32767-release.apk | Official KernelSU manager v3.3.2; install this before running the exploit |
| scripts/reroot-windows.ps1 | One-shot Windows launcher: validate, push, run, wait, verify |
| scripts/reroot-windows.cmd | Double-click wrapper for the Windows launcher |
| scripts/reroot.sh | One-shot bash launcher for Linux/macOS |
| scripts/install-ksu.sh | Device-side manual userspace bootstrap used during development; not needed in the normal flow |
| scripts/build-exp.sh | Rebuild exp with the Android NDK r29 or r27c toolchain |
| src/cve-2026-99491/ | Upstream source at commit fbcf84c, with this kit's two edits applied |
| patches/ | Unified diff against the upstream base commit |
| docs/OFFSETS.md | Symbol addresses, call-site offsets, BTF checks, and how they were derived |
| docs/VALIDATION.md | What was run, what worked, what remains untested, and the evidence |
| evidence/ | Successful-run log and KernelSU manager screenshot |
| licenses/ | Full GPL-2.0, GPL-3.0, and MIT texts |
| FILE_MANIFEST.md | Per-file size and description list |
| SHA256SUMS | SHA-256 for every file except itself |

## Requirements

- The **exact** target build listed above. The exploit is not generic across 5.15 kernels.
- USB ADB working and authorized. The launcher uses USB ADB only and does not enable wireless debugging.
- adb on PATH, or the ADB environment variable pointing to the adb executable. SER is optional for choosing a device serial.
- The KernelSU manager package me.weishu.kernelsu installed on the phone. Install manager/KernelSU_v3.3.2_32767-release.apk if necessary and open it once.
- A non-root adb shell that carries the uhid and readtracefs supplementary groups. The launcher checks for group IDs 3011 and 3012.
- Windows with PowerShell 5.1 or newer, or Linux/macOS with bash. The bash launcher was syntax-checked; the PowerShell launcher was syntax-checked with the PowerShell parser.
- A phone that can be cleanly rebooted if something goes wrong, and a backup of anything important.

Root access is not required beforehand. Flashing, fastboot, and an unlocked bootloader are not part of the flow.

## Quick start

1. Install the KernelSU manager APK from manager/ on the phone and open it once. The exploit uses its userspace library.
2. Enable USB debugging, connect the phone, and approve the computer. Check that the device appears:

~~~text
adb devices
adb shell uname -r
~~~

The second command must print exactly 5.15.197-android13-8-00017-g6a42d5ffa908-ab15936251.

3. Extract the release archive and open a terminal in the extracted folder.
4. Run the launcher:

**Windows (PowerShell):**

~~~powershell
./scripts/reroot-windows.ps1
~~~

If PowerShell blocks the script, run:

~~~powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ./scripts/reroot-windows.ps1
~~~

You can also double-click scripts/reroot-windows.cmd. The cmd wrapper pauses at the end so you can read the result.

**Linux/macOS:**

~~~bash
ADB=adb SER=first8characters ./scripts/reroot.sh
~~~

ADB and SER are optional. With adb on PATH, run plain ./scripts/reroot.sh.

5. Keep the phone connected and do not start a second copy. The launcher verifies the build and shell groups, pushes the files to /data/local/tmp, starts exp, polls for up to 240 seconds, prints the run log, and finally checks su.

Expected success markers include uid=0(root) and context=u:r:ksu:s0 in the su check, with getenforce still returning Enforcing. Then open the KernelSU manager: it should show Working in [Jailbreak] mode with LKM. See [evidence/ksu_verify4.png](evidence/ksu_verify4.png) for the screenshot from the reference device.

### If the launcher finds an existing state

- If su already returns uid=0, the launcher exits without running the exploit.
- If /proc/modules already lists kernelsu but su does not work, the launcher refuses to continue. A partial or failed run must be cleared by a full reboot before trying again. Do not run the exploit twice in the same boot.
- Do not repeat the exploit in the same boot after any failure, partial success, or kernel warning. Reboot the phone first, then inspect /data/local/tmp/exp-run.log.

## Verify it yourself

On the phone, or through adb, with root available:

~~~text
su -c 'id; getenforce; cat /proc/self/attr/current'
~~~

The result should contain uid=0(root), Enforcing, and u:r:ksu:s0. The KernelSU manager should report LKM and the reference kernel version. The recorded run's evidence is in [evidence/exp-success-run.log](evidence/exp-success-run.log) and [evidence/ksu_verify4.png](evidence/ksu_verify4.png).

## What the exploit does

The chain is documented in the upstream project and in [docs/OFFSETS.md](docs/OFFSETS.md). In short:

1. A Wacom HID out-of-bounds read leaks the uhid worker function pointer and defeats KASLR.
2. tracefs kmem events are used to locate freshly allocated cred objects and their LSM blobs.
3. A uhid/wacom sibling UAF on an input_dev object is reclaimed with an sk_buff spray. A forged input_dev routes controlled writes into the cred's euid and capability fields.
4. A short write to an AVC node grants this shell's process a brief permissive window, enough to load the patched KernelSU LKM. Enforcing is restored immediately afterwards.
5. The KernelSU userspace is installed and su becomes available.

The patch only changes constants and the userspace library fallback in the upstream source. The full diff is [patches/0001-corot-5.15.197-adaptation.patch](patches/0001-corot-5.15.197-adaptation.patch). The base commit is recorded in [patches/base-commit.txt](patches/base-commit.txt).

## Reboot, recovery, and cleanup

- A **full reboot** removes the temporary kernel module and root. To use root again, rerun the launcher from a clean boot.
- Files under /data/local/tmp and KernelSU data under /data/adb persist across a reboot. This kit does not include an automated uninstaller. Clean KernelSU userspace according to KernelSU's own documentation if you need a pristine device.
- If the device reboots unexpectedly or shows kernel warnings, let it finish booting and do not retry immediately. Capture the logs first.
- This kit never writes a boot image, an OTA package, or a partition. It also does not unlock the bootloader.

## Validation status and limitations

Please read [docs/VALIDATION.md](docs/VALIDATION.md) before running anything.

- **Recorded working path:** one successful exploit run on the reference phone reached euid=0 with the required capabilities, loaded the patched KernelSU module, restored Enforcing, and ended in context u:r:ksu:s0.
- **Userspace caveat:** in that recorded run, the *old* exp failed to install KernelSU userspace because it looked only under lib/arm64-v8a in the installed app directory. The userspace step was then completed manually, after which su worked. The bundled bin/exp contains the fix (it tries lib/arm64 and then lib/arm64-v8a), but that rebuilt binary and the bundled launchers have **not** been re-validated end-to-end on a clean boot.
- **Launchers:** syntax-checked. build-exp.sh was smoke-tested and produced a working-format binary from the patched sources. Their arm's-length cold-boot flow is unverified.
- **Scope:** only this device and build. Other corot builds, other phones, and future OTAs are untested and likely to crash. Root is not persistent.

## Credits, source, and license

- Upstream exploit and original research: [woshigenm/CVE-2026-99491](https://github.com/woshigenm/CVE-2026-99491), base commit fbcf84ccb2c3e94cbe9cb5460a8e40b17c46f6ee, GPL-2.0-only. The upstream README and source comments refer to a Redmi K70 on 5.15.178; those example offsets are not valid for corot.
- KernelSU: [tiann/KernelSU](https://github.com/tiann/KernelSU), release [v3.3.2](https://github.com/tiann/KernelSU/releases/tag/v3.3.2), GPL-3.0.
- The corot 5.15.197 adaptation, launchers, and documentation in this kit: GPL-2.0-only, matching the upstream code. The bundled ko_patch.c remains MIT. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) and [LICENSE](LICENSE).

## Disclaimer

This project is provided for security research and personal device experimentation. Modifying a phone's kernel state can void warranties, trip security mechanisms, or cause data loss. You are responsible for your device and for following the laws that apply to you. The authors and contributors accept no liability for damage or misuse.
