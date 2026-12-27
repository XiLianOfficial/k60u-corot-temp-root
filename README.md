# Redmi K60 Ultra (corot) — 临时 KernelSU Root / Temporary KernelSU Root

**简体中文**（正文在前） · [**English**](#english)

## 简体中文

**一台手机，一个固件版本，一份安全研究概念验证。**

本工具包可在 **Redmi K60 Ultra（代号 corot）** 上获取临时的 KernelSU LKM root，目标系统为原厂 **澎湃OS OS4.0.3.0.XMLCNXM（Android 17）**，内核为 **5.15.197-android13-8-00017-g6a42d5ffa908-ab15936251**。它是对 [woshigenm/CVE-2026-99491](https://github.com/woshigenm/CVE-2026-99491) 针对这一确切内核的适配版本。BL 锁保持锁定，不修改 boot 或 system 分区；root 只存在于内核内存中，完整重启后会消失。

> [!WARNING]
> **仅供安全研究。** 这是一个内核内存破坏漏洞利用。失败可能导致内核崩溃、重启或手机数据损坏。请先备份数据、保持电量充足，并且只在你自己拥有、且有能力恢复的设备上使用。本工具包不提供任何担保。

### 已验证的目标

| 项目 | 值 |
| --- | --- |
| 设备 | Redmi K60 Ultra，代号 corot |
| 系统 | 澎湃OS OS4.0.3.0.XMLCNXM，Android 17（API 37） |
| 内核 | 5.15.197-android13-8-00017-g6a42d5ffa908-ab15936251 |
| 系统指纹 | Redmi/corot/corot:17/CP2A.260605.016/OS4.0.3.0.XMLCNXM:user/release-keys |
| BL 状态 | 锁定（本工具包不修改） |
| SELinux | 运行前后均为 Enforcing |
| shell 属组 | 非 root 的 shell 带有 uhid（3011）和 readtracefs（3012） |
| 管理器 | KernelSU v3.3.2（32767-7），包名 me.weishu.kernelsu |

内核版本字符串是硬性前提。本工具包中的偏移来自该版本 boot.img 内的 vmlinux。不要用于其他手机、其他构建或 OTA 之后的新版本，即使版本号看起来很接近。

分析偏移所用的官方完整卡刷包发布于 2026-12-16：

[corot-ota_full-OS4.0.3.0.XMLCNXM-user-17.0-c4c5842cd5.zip](https://bkt-sgp-miui-ota-update-alisgp.oss-ap-southeast-1.aliyuncs.com/OS4.0.3.0.XMLCNXM/corot-ota_full-OS4.0.3.0.XMLCNXM-user-17.0-c4c5842cd5.zip)

把其中的 64 MiB boot.img 解压后，用其中包含的 ARM64 内核提取 kallsyms 并核对 BTF。具体来源和推导过程见 [docs/OFFSETS.md](docs/OFFSETS.md)。

### 文件说明

| 路径 | 说明 |
| --- | --- |
| bin/exp | 预编译的 aarch64 漏洞利用程序，177,248 字节，由 src/ 中打过补丁的源码构建 |
| bin/ksu-a13.ko | 官方 KernelSU v3.3.2 的 android13-5.15 LKM 模块 |
| bin/ksud | 从管理器 APK 的 lib/arm64-v8a/libksud.so 提取的 KernelSU 用户空间程序 |
| bin/ko-syms-5.15.197-corot.txt | 本构建的 247 个链接期内核符号；运行时会被推到手机上的 ko-syms-5.15.178.txt |
| manager/KernelSU_v3.3.2_32767-release.apk | 官方 KernelSU 管理器 v3.3.2；运行漏洞前需要安装 |
| scripts/reroot-windows.ps1 | Windows 一键脚本：校验、推送、运行、等待、验证 |
| scripts/reroot-windows.cmd | 可双击的 Windows 包装脚本 |
| scripts/reroot.sh | Linux/macOS 的一键 bash 脚本 |
| scripts/install-ksu.sh | 开发阶段使用的设备端手动用户空间安装脚本；正常流程不需要 |
| scripts/build-exp.sh | 用 Android NDK r29 或 r27c 重新构建 exp |
| src/cve-2026-99491/ | 上游 fbcf84c 提交的源码，已应用本工具包的两处修改 |
| patches/ | 相对上游基底的统一 diff |
| docs/OFFSETS.md | 符号地址、调用点偏移、BTF 核对结果及其推导方式 |
| docs/VALIDATION.md | 实际运行了什么、哪些成功、哪些还未验证、证据在哪里 |
| evidence/ | 成功运行日志与 KernelSU 管理器截图 |
| licenses/ | GPL-2.0、GPL-3.0 和 MIT 许可证全文 |
| FILE_MANIFEST.md | 逐文件的大小与用途清单 |
| SHA256SUMS | 除自身以外所有文件的 SHA-256 |

### 前提条件

- **确切**的目标构建，只能是上面列出的版本。该漏洞利用不是跨 5.15 内核通用的。
- 可用的 USB ADB 并已授权。一键脚本只走 USB ADB，不会开启无线调试。
- adb 在 PATH 中，或用 ADB 环境变量指向 adb 可执行文件。SER 可选，用于指定设备序列号。
- 手机上已安装 KernelSU 管理器 me.weishu.kernelsu。若没有，请安装 manager/KernelSU_v3.3.2_32767-release.apk 并至少打开一次。
- 非 root 的 adb shell 带有 uhid 与 readtracefs 附加组；一键脚本会检查 3011 和 3012 这两个组 ID。
- Windows 需要 PowerShell 5.1 或更新版本；Linux/macOS 需要 bash。PowerShell 脚本已通过 PowerShell 解析器语法检查，bash 脚本已通过 bash -n 语法检查。
- 一台出问题时可以干净重启的手机，以及重要数据的备份。

事前不需要 root。整个流程不涉及刷机、fastboot 或解锁 BL。

### 快速开始

1. 把 manager/ 中的 KernelSU 管理器 APK 安装到手机并打开一次。漏洞利用会用到它的用户空间库。
2. 打开 USB 调试，连接手机并在电脑上确认授权。检查设备：

~~~text
adb devices
adb shell uname -r
~~~

第二条命令必须精确输出 5.15.197-android13-8-00017-g6a42d5ffa908-ab15936251。

3. 解压发布包，并在解压出的文件夹中打开终端。
4. 运行一键脚本：

**Windows（PowerShell）：**

~~~powershell
./scripts/reroot-windows.ps1
~~~

如果 PowerShell 拦截脚本，请改用：

~~~powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ./scripts/reroot-windows.ps1
~~~

也可以双击 scripts/reroot-windows.cmd；包装脚本会在结束时暂停，方便查看结果。

**Linux/macOS：**

~~~bash
ADB=adb SER=first8characters ./scripts/reroot.sh
~~~

ADB 与 SER 都是可选的；adb 已在 PATH 中时直接运行 ./scripts/reroot.sh 即可。

5. 保持连接，不要同时启动第二份脚本。一键脚本会校验构建和 shell 属组，把文件推到 /data/local/tmp，启动 exp，最多轮询 240 秒，打印运行日志，最后检查 su。

成功时，su 检查里应出现 uid=0(root) 与 context=u:r:ksu:s0，而 getenforce 仍返回 Enforcing。接着打开 KernelSU 管理器，应显示 工作中 [越狱模式] 和 LKM。参考机截图见 [evidence/ksu_verify4.png](evidence/ksu_verify4.png)。

#### 脚本发现已有状态时

- 如果 su 已能返回 uid=0，脚本会直接退出，不再运行漏洞利用。
- 如果 /proc/modules 已有 kernelsu 但 su 仍不可用，脚本会拒绝继续。失败或只完成一部分的运行必须通过完整重启清理，不能在同一个开机周期内再跑一遍漏洞利用。
- 任何失败、部分成功或内核告警之后，都先在同一个开机周期内停止重试；完整重启后，再检查 /data/local/tmp/exp-run.log。

### 自行验证

在手机上，或通过 adb，在已有 root 的情况下运行：

~~~text
su -c 'id; getenforce; cat /proc/self/attr/current'
~~~

输出中应包含 uid=0(root)、Enforcing 与 u:r:ksu:s0。KernelSU 管理器应显示 LKM 和对应的内核版本。参考机的运行证据保存在 [evidence/exp-success-run.log](evidence/exp-success-run.log) 和 [evidence/ksu_verify4.png](evidence/ksu_verify4.png)。

### 漏洞链做了什么

完整说明见上游项目和 [docs/OFFSETS.md](docs/OFFSETS.md)。简要流程：

1. 通过 Wacom HID 越界读取泄漏 uhid worker 函数指针，绕过 KASLR。
2. 通过 tracefs 的 kmem 事件定位刚分配的 cred 对象及其 LSM blob。
3. 用 uhid/wacom 的 sibling touch input_dev UAF，配合 sk_buff spray 回收对象；伪造的 input_dev 把受控写入送进 cred 的 euid 和 capability 字段。
4. 对 AVC 节点做一次短暂写入，让当前 shell 进程获得极短时间的 permissive 窗口，用于加载打过补丁的 KernelSU LKM；随后立刻恢复 Enforcing。
5. 安装 KernelSU 用户空间并让 su 可用。

补丁只修改上游源码中的常量以及用户空间库路径回退。完整 diff 见 [patches/0001-corot-5.15.197-adaptation.patch](patches/0001-corot-5.15.197-adaptation.patch)，基底提交记录在 [patches/base-commit.txt](patches/base-commit.txt)。

### 重启、恢复与清理

- **完整重启**会移除临时内核模块与 root。要再次使用 root，请从干净的开机状态重新运行一键脚本。
- /data/local/tmp 下的文件以及 /data/adb 下的 KernelSU 数据会跨重启保留。本工具包不包含自动卸载器；若需恢复干净状态，请按 KernelSU 官方文档清理其用户空间数据。
- 如果设备意外重启或出现内核告警，先让它完成开机，不要立即重试，并先保存日志。
- 本工具包不会写入 boot 镜像、OTA 包或任何分区，也不会解锁 BL。

### 验证状态与限制

运行前请先读 [docs/VALIDATION.md](docs/VALIDATION.md)。

- **已验证路径：** 在参考机上的一次成功运行中，利用链取得 euid=0 与所需权限，加载了打过补丁的 KernelSU 模块，恢复 Enforcing，并把当前上下文变成 u:r:ksu:s0。
- **用户空间注意事项：** 在那次记录中，旧版 exp 因只查找已安装应用目录下的 lib/arm64-v8a 而没有装上 KernelSU 用户空间；之后手动补完用户空间安装，su 才可用。发布包中的 bin/exp 已包含修复（依次尝试 lib/arm64 和 lib/arm64-v8a），但这个重新构建的二进制以及随包的一键脚本**尚未**在干净冷启动下做过端到端复验。
- **脚本：** 已通过语法检查。build-exp.sh 做过冒烟构建，能从打过补丁的源码生成格式正确的二进制；冷启动完整流程尚未验证。
- **适用范围：** 仅限本设备与本构建。其他 corot 构建、其他手机以及未来 OTA 都未验证，运行后很可能崩溃。root 不具备持久性。

### 来源、致谢与许可证

- 上游漏洞利用与原始研究：[woshigenm/CVE-2026-99491](https://github.com/woshigenm/CVE-2026-99491)，基底提交 fbcf84ccb2c3e94cbe9cb5460a8e40b17c46f6ee，GPL-2.0-only。上游 README 与源码注释举例的是 5.15.178 的 Redmi K70，那些示例偏移不适用于 corot。
- KernelSU：[tiann/KernelSU](https://github.com/tiann/KernelSU)，发布版本 [v3.3.2](https://github.com/tiann/KernelSU/releases/tag/v3.3.2)，GPL-3.0。
- 本工具包中的 corot 5.15.197 适配、一键脚本与文档：与上游代码一致，采用 GPL-2.0-only。随包的 ko_patch.c 仍为 MIT。详见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) 与 [LICENSE](LICENSE)。

### 免责声明

本项目仅用于安全研究与个人设备实验。修改手机的内核状态可能影响保修、触发安全机制或造成数据丢失。请自行对设备负责，并遵守所在地法律。作者与贡献者对任何损坏或滥用不承担责任。

---

## English

**One phone. One firmware build. A research proof of concept.**

This kit gains temporary KernelSU LKM root on a **Redmi K60 Ultra (corot)** running stock **HyperOS OS4.0.3.0.XMLCNXM (Android 17)** with kernel **5.15.197-android13-8-00017-g6a42d5ffa908-ab15936251**. It is an adaptation of [woshigenm/CVE-2026-99491](https://github.com/woshigenm/CVE-2026-99491) to this exact kernel. The bootloader stays locked and no boot or system partition is modified. Root is in kernel memory and disappears after a full reboot.

> [!WARNING]
> **Security research only.** This is a kernel memory-corruption exploit. A failed run can panic, reboot, or corrupt the phone. Back up your data, keep the phone charged, and use it only on a device you own and can recover. There is no warranty.

### Verified target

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

### What is in the box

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

### Requirements

- The **exact** target build listed above. The exploit is not generic across 5.15 kernels.
- USB ADB working and authorized. The launcher uses USB ADB only and does not enable wireless debugging.
- adb on PATH, or the ADB environment variable pointing to the adb executable. SER is optional for choosing a device serial.
- The KernelSU manager package me.weishu.kernelsu installed on the phone. Install manager/KernelSU_v3.3.2_32767-release.apk if necessary and open it once.
- A non-root adb shell that carries the uhid and readtracefs supplementary groups. The launcher checks for group IDs 3011 and 3012.
- Windows with PowerShell 5.1 or newer, or Linux/macOS with bash. The bash launcher was syntax-checked; the PowerShell launcher was syntax-checked with the PowerShell parser.
- A phone that can be cleanly rebooted if something goes wrong, and a backup of anything important.

Root access is not required beforehand. Flashing, fastboot, and an unlocked bootloader are not part of the flow.

### Quick start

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

#### If the launcher finds an existing state

- If su already returns uid=0, the launcher exits without running the exploit.
- If /proc/modules already lists kernelsu but su does not work, the launcher refuses to continue. A partial or failed run must be cleared by a full reboot before trying again. Do not run the exploit twice in the same boot.
- Do not repeat the exploit in the same boot after any failure, partial success, or kernel warning. Reboot the phone first, then inspect /data/local/tmp/exp-run.log.

### Verify it yourself

On the phone, or through adb, with root available:

~~~text
su -c 'id; getenforce; cat /proc/self/attr/current'
~~~

The result should contain uid=0(root), Enforcing, and u:r:ksu:s0. The KernelSU manager should report LKM and the reference kernel version. The recorded run's evidence is in [evidence/exp-success-run.log](evidence/exp-success-run.log) and [evidence/ksu_verify4.png](evidence/ksu_verify4.png).

### What the exploit does

The chain is documented in the upstream project and in [docs/OFFSETS.md](docs/OFFSETS.md). In short:

1. A Wacom HID out-of-bounds read leaks the uhid worker function pointer and defeats KASLR.
2. tracefs kmem events are used to locate freshly allocated cred objects and their LSM blobs.
3. A uhid/wacom sibling UAF on an input_dev object is reclaimed with an sk_buff spray. A forged input_dev routes controlled writes into the cred's euid and capability fields.
4. A short write to an AVC node grants this shell's process a brief permissive window, enough to load the patched KernelSU LKM. Enforcing is restored immediately afterwards.
5. The KernelSU userspace is installed and su becomes available.

The patch only changes constants and the userspace library fallback in the upstream source. The full diff is [patches/0001-corot-5.15.197-adaptation.patch](patches/0001-corot-5.15.197-adaptation.patch). The base commit is recorded in [patches/base-commit.txt](patches/base-commit.txt).

### Reboot, recovery, and cleanup

- A **full reboot** removes the temporary kernel module and root. To use root again, rerun the launcher from a clean boot.
- Files under /data/local/tmp and KernelSU data under /data/adb persist across a reboot. This kit does not include an automated uninstaller. Clean KernelSU userspace according to KernelSU's own documentation if you need a pristine device.
- If the device reboots unexpectedly or shows kernel warnings, let it finish booting and do not retry immediately. Capture the logs first.
- This kit never writes a boot image, an OTA package, or a partition. It also does not unlock the bootloader.

### Validation status and limitations

Please read [docs/VALIDATION.md](docs/VALIDATION.md) before running anything.

- **Recorded working path:** one successful exploit run on the reference phone reached euid=0 with the required capabilities, loaded the patched KernelSU module, restored Enforcing, and ended in context u:r:ksu:s0.
- **Userspace caveat:** in that recorded run, the *old* exp failed to install KernelSU userspace because it looked only under lib/arm64-v8a in the installed app directory. The userspace step was then completed manually, after which su worked. The bundled bin/exp contains the fix (it tries lib/arm64 and then lib/arm64-v8a), but that rebuilt binary and the bundled launchers have **not** been re-validated end-to-end on a clean boot.
- **Launchers:** syntax-checked. build-exp.sh was smoke-tested and produced a working-format binary from the patched sources. Their arm's-length cold-boot flow is unverified.
- **Scope:** only this device and build. Other corot builds, other phones, and future OTAs are untested and likely to crash. Root is not persistent.

### Credits, source, and license

- Upstream exploit and original research: [woshigenm/CVE-2026-99491](https://github.com/woshigenm/CVE-2026-99491), base commit fbcf84ccb2c3e94cbe9cb5460a8e40b17c46f6ee, GPL-2.0-only. The upstream README and source comments refer to a Redmi K70 on 5.15.178; those example offsets are not valid for corot.
- KernelSU: [tiann/KernelSU](https://github.com/tiann/KernelSU), release [v3.3.2](https://github.com/tiann/KernelSU/releases/tag/v3.3.2), GPL-3.0.
- The corot 5.15.197 adaptation, launchers, and documentation in this kit: GPL-2.0-only, matching the upstream code. The bundled ko_patch.c remains MIT. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) and [LICENSE](LICENSE).

### Disclaimer

This project is provided for security research and personal device experimentation. Modifying a phone's kernel state can void warranties, trip security mechanisms, or cause data loss. You are responsible for your device and for following the laws that apply to you. The authors and contributors accept no liability for damage or misuse.
