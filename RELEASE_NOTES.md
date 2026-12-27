# Redmi K60 Ultra (corot) — 临时 KernelSU Root / Temporary KernelSU Root — v1.0.0

**简体中文**（正文在前） · [**English**](#english)

## 简体中文

**安全研究概念验证**：仅面向一个确切版本 —— Redmi K60 Ultra（corot）、澎湃OS OS4.0.3.0.XMLCNXM、Android 17、内核 5.15.197-android13-8-00017-g6a42d5ffa908-ab15936251。不修改 BL，不修改分区，完整重启后 root 消失。

> **预发布版本，仅供研究使用。** 本工具会修改内核内存；运行失败可能导致内核崩溃或手机重启。请只在你自己拥有、且有能力恢复的设备上使用。

### 下载的资源

- k60u-corot-temp-root-v1.0.0.zip —— 完整工具包（zip）
- k60u-corot-temp-root-v1.0.0.tar.gz —— 完整工具包（tar.gz）
- SHA256SUMS.txt —— 两个压缩包和截图的 SHA-256
- ksu_verify4.png —— 参考机成功运行后的 KernelSU 管理器截图

解压后请先阅读 README.md（中英双语：中文在前，英文在后）或 README.zh-CN.md（纯中文）。

### 包内内容

工具包包含打过补丁的漏洞利用源码、预编译 aarch64 exp、corot 5.15.197 符号表、KernelSU v3.3.2 制品、启动与构建脚本、偏移和验证说明、成功运行日志以及许可证。漏洞利用是把 woshigenm/CVE-2026-99491 适配到 corot 5.15.197 内核；相对上游只修改了两个文件：src/exp.c 的常量和 src/ksu_boot.c 的用户空间库查找逻辑。

主要文件：

- bin/exp —— 177,248 字节的 aarch64 漏洞利用程序
- bin/ksu-a13.ko —— 官方 KernelSU v3.3.2 的 android13-5.15 LKM
- bin/ksud —— 从管理器 APK 中提取的 KernelSU 用户空间程序
- bin/ko-syms-5.15.197-corot.txt —— 本构建的 247 个符号
- manager/KernelSU_v3.3.2_32767-release.apk —— 官方管理器
- scripts/reroot-windows.ps1、scripts/reroot-windows.cmd、scripts/reroot.sh —— 校验、推送、运行、验证
- docs/OFFSETS.md —— 符号与调用点推导
- docs/VALIDATION.md —— 证据与限制

### 前提

- 必须是上面列出的确切构建与内核。
- USB ADB 已授权；adb 在 PATH 中或通过 ADB 环境变量指定。
- 手机已安装 KernelSU 管理器并打开过一次。
- 非 root shell 带有 uhid（3011）和 readtracefs（3012）附加组。
- 已备份数据、电量充足、设备可恢复。

### 快速开始

1. 在手机上安装 manager/KernelSU_v3.3.2_32767-release.apk，并打开一次。
2. 连接 USB、授权 ADB，确认 adb shell uname -r 输出的是上面那串完整内核版本。
3. 解压后在目录中运行：
   - Windows PowerShell：./scripts/reroot-windows.ps1（或双击 scripts/reroot-windows.cmd）
   - Linux/macOS：./scripts/reroot.sh
4. 不要同时启动第二份脚本。脚本会校验设备、把文件推到 /data/local/tmp、运行 exp、最多等待 240 秒、打印日志并检查 su。
5. 打开 KernelSU 管理器：应显示 工作中 [越狱模式]、LKM、对应内核版本和 SELinux 强制执行。

如果运行失败或只完成一部分，不要在同一个开机周期内重试；先完整重启。

### 已验证与未验证事项

参考机上的一次记录运行已证实：利用链取得 euid=0 和所需权限，加载打过补丁的 KernelSU LKM，恢复 Enforcing，并得到上下文 u:r:ksu:s0。

重要提醒：那次记录使用的是旧版 exp，它在安装目录中只查找 lib/arm64-v8a 下的用户空间库，因而失败；之后手动安装用户空间，su 才可用。随包的 bin/exp 已改为依次尝试 lib/arm64 和 lib/arm64-v8a，但这个重新构建的二进制和随包启动脚本尚未在全新启动下端到端复验。脚本通过了语法检查，构建脚本做过冒烟构建。

未验证：其他手机、其他 corot 构建、OTA 后的内核、持久 root、跨重启稳定性、自动清理。偏移仅适用于本构建。详见 docs/VALIDATION.md。

### 致谢与许可证

- 上游：woshigenm/CVE-2026-99491，提交 fbcf84ccb2c3e94cbe9cb5460a8e40b17c46f6ee，GPL-2.0-only。
- KernelSU v3.3.2：tiann/KernelSU，GPL-3.0。
- 上游 README 与源码注释中的 Redmi K70 / 5.15.178 偏移示例不适用于 corot。
- 本适配、脚本与文档：GPL-2.0-only；ko_patch.c 为 MIT，KernelSU 制品为 GPL-3.0。完整许可证与声明在压缩包内。

不提供任何担保。仅供安全研究与个人设备实验。

---

## English

A research proof of concept for temporary KernelSU LKM root on one exact build: Redmi K60 Ultra (corot), HyperOS OS4.0.3.0.XMLCNXM, Android 17, kernel 5.15.197-android13-8-00017-g6a42d5ffa908-ab15936251. Bootloader unchanged, no partitions modified, root lost on full reboot.

> **Pre-release, research use only.** This modifies kernel memory. A failed run can panic or reboot the phone. Only use it on a device you own and can recover.

### Download assets

- k60u-corot-temp-root-v1.0.0.zip — complete kit (zip)
- k60u-corot-temp-root-v1.0.0.tar.gz — complete kit (tar.gz)
- SHA256SUMS.txt — SHA-256 for the two archives and the screenshot
- ksu_verify4.png — KernelSU manager screenshot from the recorded run

Unzip or untar the archive and read README.md (bilingual: 简体中文 first, then English) or README.zh-CN.md (Chinese only) before doing anything.

### What it contains

The kit bundles the patched exploit source, the prebuilt aarch64 exploit, the corot 5.15.197 symbol table, KernelSU v3.3.2 artifacts, launch/build scripts, offset and validation notes, the recorded success log, and the licenses. The exploit is an adaptation of woshigenm/CVE-2026-99491 to the corot 5.15.197 kernel. Only two files were changed relative to upstream: src/exp.c constants and src/ksu_boot.c userspace library lookup.

Key artifacts:

- bin/exp — 177,248-byte aarch64 exploit
- bin/ksu-a13.ko — official KernelSU v3.3.2 android13-5.15 LKM
- bin/ksud — KernelSU userspace binary from the manager APK
- bin/ko-syms-5.15.197-corot.txt — 247 symbols for this build
- manager/KernelSU_v3.3.2_32767-release.apk — official manager
- scripts/reroot-windows.ps1, scripts/reroot-windows.cmd, scripts/reroot.sh — launch, push, run, verify
- docs/OFFSETS.md — symbol and call-site derivation
- docs/VALIDATION.md — evidence and limitations

### Requirements

- Exact target build and kernel listed above.
- USB ADB authorized; adb on PATH or ADB environment variable.
- KernelSU manager installed and opened once.
- Non-root shell with supplementary groups uhid (3011) and readtracefs (3012).
- Backup, charged battery, and a recoverable device.

### Quick start

1. Install manager/KernelSU_v3.3.2_32767-release.apk on the phone, open it once.
2. Connect USB, authorize ADB, and confirm adb shell uname -r returns the exact kernel string.
3. Extract the archive and run the launcher:
   - Windows PowerShell: ./scripts/reroot-windows.ps1 (or double-click scripts/reroot-windows.cmd)
   - Linux/macOS: ./scripts/reroot.sh
4. Do not start a second copy. The launcher validates the target, pushes to /data/local/tmp, runs exp, waits up to 240 seconds, prints the log, and checks su.
5. Open KernelSU manager: Working in [Jailbreak] mode, LKM, kernel version, SELinux Enforcing.

If a run fails or partially succeeds, do not retry in the same boot. Fully reboot first.

### Verified and not verified

Verified on the reference device in the recorded run: the exploit reached euid=0 with the required capabilities, loaded the patched KernelSU LKM, restored Enforcing, and produced context u:r:ksu:s0.

Important caveat: the recorded run used the old exp, whose userspace lookup looked only under lib/arm64-v8a in the installed app directory and failed; userspace was then installed manually and su worked. The bundled bin/exp now tries lib/arm64 and lib/arm64-v8a, but that rebuilt binary and the bundled launchers have not been re-run end-to-end on a fresh boot. They passed syntax checks, and the build script was smoke-tested.

Not verified: any other phone, another corot build, post-OTA kernels, persistent root, stability across reboots, or automated cleanup. Offsets are specific to this build. See docs/VALIDATION.md.

### Credits and license

- Upstream: woshigenm/CVE-2026-99491, commit fbcf84ccb2c3e94cbe9cb5460a8e40b17c46f6ee, GPL-2.0-only.
- KernelSU v3.3.2: tiann/KernelSU, GPL-3.0.
- Upstream README and source comments use Redmi K70 / 5.15.178 examples; those offsets are not valid for corot.
- This adaptation, scripts, and docs: GPL-2.0-only, except the MIT ko_patch.c and GPL-3.0 KernelSU artifacts. Full texts and notices are inside the archive.

No warranty. Security research and personal device experimentation only.
