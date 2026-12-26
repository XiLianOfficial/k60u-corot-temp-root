# Validation and limitations — corot / 5.15.197

## English

### Environment of the recorded run

| Item | Value |
| --- | --- |
| Date | 2026-12-27 (local time, UTC+08:00, early morning) |
| Device | Redmi K60 Ultra, corot, bootloader locked |
| System | HyperOS OS4.0.3.0.XMLCNXM, Android 17 |
| Kernel | 5.15.197-android13-8-00017-g6a42d5ffa908-ab15936251 |
| SELinux during run | Enforcing, temporarily switched to permissive only around module load |
| ADB shell | uid=2000(shell); groups include 3011(uhid) and 3012(readtracefs) |
| KernelSU on phone | v3.3.2 (32767-7), package me.weishu.kernelsu |
| Transport | USB ADB; wireless debugging was not used for the exploit |

### Recorded result

The exploit was run from a non-root adb shell on the reference phone. The recorded log is evidence/exp-success-run.log. Key results from that run:

- KASLR: the leaked worker.func was 0xffffffde40b76cc0 and slide was 0x1e37400000.
- tracefs: 8 cred/LSM-blob pairs were found.
- The euid oracle identified a live cred at 0xffffff8006b43480 and confirmed euid=0.
- Capabilities: cap_effective=0x5000e0005000e and cap_bnd=0xe.
- Module patch: PATCHED=247, MISSING=0, with vermagic 5.15.197-android13-8-00017-g6a42d5ffa908-ab15936251 SMP preempt mod_unload modversions aarch64.
- AVC: the permissive transition was reached on the first round in the logged run; enforce was 0 before finit_module and restored to 1 immediately after.
- Module load: finit_module=0, errno=0; the kernelsu module appeared in /proc/modules as live.
- Context: u:r:ksu:s0; the child proof recorded uid=2000, euid=0, CapEff 0005000e0005000e, CapBnd 000000000000000e, and exec_status=0.
- The child shell proof recorded the expected shell groups and context u:r:ksu:s0 with Enforcing.

Excerpts from evidence/exp-success-run.log:

~~~text
[*] trace pairs=8
[+] worker.func = 0xffffffde40b76cc0  slide = 0x1e37400000
[*] cap_effective=0x5000e0005000e cap_bnd=0xe
PATCHED=247 MISSING=0 VERMAGIC=5.15.197-android13-8-00017-g6a42d5ffa908-ab15936251 SMP preempt mod_unload modversions aarch64
[ksu] finit_module=0 errno=0 enforce=1
[ksu] enforcing restored after finit_module: 1
[ksu] module live
[-] ksu: /data/app/~~lKNqESKJIIHMeK3ZqwE4mg==/me.weishu.kernelsu-KOAz7hEnVKwFRNh1zc-cpQ==/lib/arm64-v8a/libksud.so missing
KSU_DONE rc=-1
~~~

Important: the final lines show that the automatic userspace install failed in this recorded run. The old exp looked for libksud.so under lib/arm64-v8a in the installed app directory; that path was missing on the device. The userspace was then installed manually using the sequence preserved in scripts/install-ksu.sh, after which su worked. The manager screenshot evidence/ksu_verify4.png shows v3.3.2 (32767-7), Working in [Jailbreak] mode, LKM, this kernel, and SELinux Enforcing. The su verification returned uid=0(root) with context u:r:ksu:s0 while SELinux was Enforcing.

### What was changed after the recorded run

src/ksu_boot.c ensure_ksud() was changed to try /lib/arm64/libksud.so first, then /lib/arm64-v8a/libksud.so, relative to the installed manager directory. The manager APK bundles lib/arm64-v8a/libksud.so; on the installed app the native library directory observed in the failure was lib/arm64. The bundled bin/exp was rebuilt with this change (177,248 bytes, SHA-256 27355ab693b1627460d062fa813f952f45aa808028e7f9418c41f3ff15ab1f4c). The rebuilt binary was not run again on the device. The pass in this evidence is therefore a pass for the exploit chain, module load, Enforcing restore, and manual userspace bring-up; it is not a clean-boot validation of the bundled binary's automatic userspace install.

The launchers and build script were added after the run. They passed bash -n or the PowerShell parser. scripts/build-exp.sh was smoke-tested and compiled the patched sources with NDK r27c into a binary of the expected format (the smoke-test hash was 181e9d57... because of different DWARF paths; the reference binary was built from the original checkout path). The cold-boot end-to-end flow through scripts/reroot-windows.ps1 or scripts/reroot.sh has not been run on a device.

### Artifact checksums

| File | SHA-256 |
| --- | --- |
| bin/exp | 27355ab693b1627460d062fa813f952f45aa808028e7f9418c41f3ff15ab1f4c |
| bin/ksu-a13.ko | c4a306b5296aea1224b279e20497cd31066827dcfc512bfd1e57f86570fff749 |
| bin/ksud | 08f891d2a58e530458d9ee0554734a351449a9b9b5929fe30287fc728b133bc4 |
| bin/ko-syms-5.15.197-corot.txt | 29e20a1b75e1c7cf902e436135f1e37014fedf330296b71325b4dfb7d88cc2b0 |
| manager/KernelSU_v3.3.2_32767-release.apk | 6ec8cf9be90b88328e9298702b43be42c1d12f8843c34dddf8de6bee38115790 |
| evidence/exp-success-run.log | e668742af80a2e189bbb499c67eb3ec8c346dc1f340bb92e4d5083c80931762b |
| evidence/ksu_verify4.png | 52ad9e9d9551541aba886ea3b031cdb4be26f4ad87c096256ec8ab7ca593d26d |

The complete list is in SHA256SUMS. The log's hash identifies the recorded pre-fix run; the 247-symbol table and module are the ones used in that run.

### Not verified

- Re-running the bundled bin/exp end-to-end on a fresh boot, with automatic userspace installation and su verification.
- Running scripts/reroot-windows.ps1, scripts/reroot-windows.cmd, or scripts/reroot.sh against a device from a clean boot.
- Any other phone, any other corot build, or any kernel after an OTA.
- Persistence of root across a full reboot (expected to disappear; not retested as part of this validation).
- A supported uninstall or cleanup procedure.
- Stability under long-running use, other apps, or repeated exploit attempts.

### Recovery rules used during development

- Do not run the exploit twice in the same boot after a failure or partial result. A full reboot is required to clear loaded kernel state before another attempt.
- If /proc/modules still lists kernelsu but su fails, the launcher refuses to continue. Reboot first.
- Capture /data/local/tmp/exp-run.log and the proof files before rebooting when diagnosing a failure.
- The manual userspace script scripts/install-ksu.sh needs a root shell and /data/local/tmp/ksud. It was a development bring-up aid, not a guaranteed recovery path.

### Upstream reference

The upstream project reports a clean-boot run reaching KSU_DONE rc=0 on a Redmi K70 on 5.15.178. That result does not transfer to corot. This bundle's recorded run, with its userspace caveat, is the only corot result claimed here.

## 中文

### 记录运行的环境

| 项目 | 值 |
| --- | --- |
| 日期 | 2026-12-27（本地时间 UTC+08:00，凌晨） |
| 设备 | Redmi K60 Ultra，corot，BL 锁定 |
| 系统 | 澎湃OS OS4.0.3.0.XMLCNXM，Android 17 |
| 内核 | 5.15.197-android13-8-00017-g6a42d5ffa908-ab15936251 |
| 运行时 SELinux | Enforcing；仅在加载模块前后短暂切到 permissive |
| ADB shell | uid=2000(shell)；附加组包含 3011(uhid) 与 3012(readtracefs) |
| 手机上的 KernelSU | v3.3.2（32767-7），包名 me.weishu.kernelsu |
| 连接方式 | USB ADB；漏洞利用未使用无线调试 |

### 记录结果

漏洞利用在参考机上从非 root 的 adb shell 启动。记录日志在 evidence/exp-success-run.log。该次运行的关键结果：

- KASLR：泄漏到的 worker.func 为 0xffffffde40b76cc0，slide 为 0x1e37400000。
- tracefs：找到 8 对 cred/LSM blob。
- euid oracle 定位到 0xffffff8006b43480 处的活跃 cred，确认 euid=0。
- 能力位：cap_effective=0x5000e0005000e，cap_bnd=0xe。
- 模块补丁：PATCHED=247、MISSING=0，vermagic 为 5.15.197-android13-8-00017-g6a42d5ffa908-ab15936251 SMP preempt mod_unload modversions aarch64。
- AVC：记录中第一轮就进入 permissive 窗口；finit_module 前 enforce 为 0，加载后立刻恢复为 1。
- 模块加载：finit_module=0、errno=0；kernelsu 模块随后出现在 /proc/modules 中并为 live。
- 上下文：u:r:ksu:s0；子进程证明文件记录 uid=2000、euid=0、CapEff 0005000e0005000e、CapBnd 000000000000000e、exec_status=0。
- 子进程的 shell 证明记录了预期属组、u:r:ksu:s0 上下文与 Enforcing。

evidence/exp-success-run.log 的原文摘录：

~~~text
[*] trace pairs=8
[+] worker.func = 0xffffffde40b76cc0  slide = 0x1e37400000
[*] cap_effective=0x5000e0005000e cap_bnd=0xe
PATCHED=247 MISSING=0 VERMAGIC=5.15.197-android13-8-00017-g6a42d5ffa908-ab15936251 SMP preempt mod_unload modversions aarch64
[ksu] finit_module=0 errno=0 enforce=1
[ksu] enforcing restored after finit_module: 1
[ksu] module live
[-] ksu: /data/app/~~lKNqESKJIIHMeK3ZqwE4mg==/me.weishu.kernelsu-KOAz7hEnVKwFRNh1zc-cpQ==/lib/arm64-v8a/libksud.so missing
KSU_DONE rc=-1
~~~

重要：最后几行说明，这次记录中的自动用户空间安装失败了。旧版 exp 在已安装应用目录下查找 lib/arm64-v8a 里的 libksud.so，而该路径在设备上不存在。之后用 scripts/install-ksu.sh 中保留的流程手动安装用户空间，su 才可用。管理器截图 evidence/ksu_verify4.png 显示 v3.3.2（32767-7）、工作中 [越狱模式]、LKM、对应内核和 SELinux 强制执行。su 验证返回 uid=0(root)，上下文为 u:r:ksu:s0，同时 SELinux 保持 Enforcing。

### 记录运行之后做过的修改

src/ksu_boot.c 的 ensure_ksud() 改为先尝试已安装管理器目录下的 /lib/arm64/libksud.so，再尝试 /lib/arm64-v8a/libksud.so。管理器 APK 内打包的是 lib/arm64-v8a/libksud.so，但失败记录显示已安装应用的原生库目录是 lib/arm64。随包 bin/exp 已包含这一改动并重新构建（177,248 字节，SHA-256 27355ab693b1627460d062fa813f952f45aa808028e7f9418c41f3ff15ab1f4c），但重新构建后的二进制没有再次在手机上运行。因此本证据证明的是：漏洞利用链、模块加载、Enforcing 恢复和手动用户空间安装在该次运行中成功；它并不构成对随包二进制自动安装用户空间的冷启动验证。

一键脚本与构建脚本是在这次运行之后加入的。它们通过了 bash -n 或 PowerShell 解析器检查。scripts/build-exp.sh 做过冒烟构建，用 NDK r27c 把打过补丁的源码编译成格式正确的二进制（因为 DWARF 路径不同，冒烟构建的 SHA-256 是 181e9d57...；参考二进制是从原 checkout 路径构建的）。scripts/reroot-windows.ps1 或 scripts/reroot.sh 的冷启动端到端流程尚未在设备上执行。

### 制品校验值

| 文件 | SHA-256 |
| --- | --- |
| bin/exp | 27355ab693b1627460d062fa813f952f45aa808028e7f9418c41f3ff15ab1f4c |
| bin/ksu-a13.ko | c4a306b5296aea1224b279e20497cd31066827dcfc512bfd1e57f86570fff749 |
| bin/ksud | 08f891d2a58e530458d9ee0554734a351449a9b9b5929fe30287fc728b133bc4 |
| bin/ko-syms-5.15.197-corot.txt | 29e20a1b75e1c7cf902e436135f1e37014fedf330296b71325b4dfb7d88cc2b0 |
| manager/KernelSU_v3.3.2_32767-release.apk | 6ec8cf9be90b88328e9298702b43be42c1d12f8843c34dddf8de6bee38115790 |
| evidence/exp-success-run.log | e668742af80a2e189bbb499c67eb3ec8c346dc1f340bb92e4d5083c80931762b |
| evidence/ksu_verify4.png | 52ad9e9d9551541aba886ea3b031cdb4be26f4ad87c096256ec8ab7ca593d26d |

完整列表见 SHA256SUMS。日志哈希对应的是修复前的那次记录运行；符号表和模块就是该次运行使用的版本。

### 未验证事项

- 随包 bin/exp 在全新启动下自动完成用户空间安装并通过 su 验证的端到端重跑。
- 从干净开机状态通过 scripts/reroot-windows.ps1、scripts/reroot-windows.cmd 或 scripts/reroot.sh 实际运行。
- 任何其他手机、其他 corot 构建或 OTA 之后的内核。
- root 跨完整重启的持久性（预期会消失；本次验证未做重测）。
- 受支持的卸载或清理流程。
- 长时间使用、其他应用存在或重复尝试下的稳定性。

### 开发阶段采用的恢复规则

- 失败或只完成一部分后，不要在同一个开机周期内再次运行漏洞利用；必须完整重启，清除已加载的内核状态后再试。
- 如果 /proc/modules 仍有 kernelsu 但 su 不可用，一键脚本会拒绝继续；请先重启。
- 排查失败时，先在重启前保存 /data/local/tmp/exp-run.log 与各个证明文件。
- 手动用户空间脚本 scripts/install-ksu.sh 需要 root shell 和 /data/local/tmp/ksud，只是开发阶段的辅助工具，不是必然可用的恢复通道。

### 上游参考

上游项目报告在 5.15.178 的 Redmi K70 上干净启动运行到 KSU_DONE rc=0。该结果不适用于 corot。本发布包唯一声称的 corot 结果，就是上述带用户空间注意事项的记录运行。
