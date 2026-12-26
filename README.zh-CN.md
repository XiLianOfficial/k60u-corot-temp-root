# Redmi K60 Ultra（corot）临时 KernelSU Root

**一台手机，一个固件版本，一份安全研究概念验证。**

本工具包可在 **Redmi K60 Ultra（代号 corot）** 上获取临时的 KernelSU LKM root，目标系统为原厂 **澎湃OS OS4.0.3.0.XMLCNXM（Android 17）**，内核为 **5.15.197-android13-8-00017-g6a42d5ffa908-ab15936251**。它是对 [woshigenm/CVE-2026-99491](https://github.com/woshigenm/CVE-2026-99491) 针对这一确切内核的适配版本。BL 锁保持锁定，不修改 boot 或 system 分区；root 只存在于内核内存中，完整重启后会消失。

> [!WARNING]
> **仅供安全研究。** 这是一个内核内存破坏漏洞利用。失败可能导致内核崩溃、重启或手机数据损坏。请先备份数据、保持电量充足，并且只在你自己拥有、且有能力恢复的设备上使用。本工具包不提供任何担保。

## 已验证的目标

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

## 文件说明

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

## 前提条件

- **确切**的目标构建，只能是上面列出的版本。该漏洞利用不是跨 5.15 内核通用的。
- 可用的 USB ADB 并已授权。一键脚本只走 USB ADB，不会开启无线调试。
- adb 在 PATH 中，或用 ADB 环境变量指向 adb 可执行文件。SER 可选，用于指定设备序列号。
- 手机上已安装 KernelSU 管理器 me.weishu.kernelsu。若没有，请安装 manager/KernelSU_v3.3.2_32767-release.apk 并至少打开一次。
- 非 root 的 adb shell 带有 uhid 与 readtracefs 附加组；一键脚本会检查 3011 和 3012 这两个组 ID。
- Windows 需要 PowerShell 5.1 或更新版本；Linux/macOS 需要 bash。PowerShell 脚本已通过 PowerShell 解析器语法检查，bash 脚本已通过 bash -n 语法检查。
- 一台出问题时可以干净重启的手机，以及重要数据的备份。

事前不需要 root。整个流程不涉及刷机、fastboot 或解锁 BL。

## 快速开始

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

### 脚本发现已有状态时

- 如果 su 已能返回 uid=0，脚本会直接退出，不再运行漏洞利用。
- 如果 /proc/modules 已有 kernelsu 但 su 仍不可用，脚本会拒绝继续。失败或只完成一部分的运行必须通过完整重启清理，不能在同一个开机周期内再跑一遍漏洞利用。
- 任何失败、部分成功或内核告警之后，都先在同一个开机周期内停止重试；完整重启后，再检查 /data/local/tmp/exp-run.log。

## 自行验证

在手机上，或通过 adb，在已有 root 的情况下运行：

~~~text
su -c 'id; getenforce; cat /proc/self/attr/current'
~~~

输出中应包含 uid=0(root)、Enforcing 与 u:r:ksu:s0。KernelSU 管理器应显示 LKM 和对应的内核版本。参考机的运行证据保存在 [evidence/exp-success-run.log](evidence/exp-success-run.log) 和 [evidence/ksu_verify4.png](evidence/ksu_verify4.png)。

## 漏洞链做了什么

完整说明见上游项目和 [docs/OFFSETS.md](docs/OFFSETS.md)。简要流程：

1. 通过 Wacom HID 越界读取泄漏 uhid worker 函数指针，绕过 KASLR。
2. 通过 tracefs 的 kmem 事件定位刚分配的 cred 对象及其 LSM blob。
3. 用 uhid/wacom 的 sibling touch input_dev UAF，配合 sk_buff spray 回收对象；伪造的 input_dev 把受控写入送进 cred 的 euid 和 capability 字段。
4. 对 AVC 节点做一次短暂写入，让当前 shell 进程获得极短时间的 permissive 窗口，用于加载打过补丁的 KernelSU LKM；随后立刻恢复 Enforcing。
5. 安装 KernelSU 用户空间并让 su 可用。

补丁只修改上游源码中的常量以及用户空间库路径回退。完整 diff 见 [patches/0001-corot-5.15.197-adaptation.patch](patches/0001-corot-5.15.197-adaptation.patch)，基底提交记录在 [patches/base-commit.txt](patches/base-commit.txt)。

## 重启、恢复与清理

- **完整重启**会移除临时内核模块与 root。要再次使用 root，请从干净的开机状态重新运行一键脚本。
- /data/local/tmp 下的文件以及 /data/adb 下的 KernelSU 数据会跨重启保留。本工具包不包含自动卸载器；若需恢复干净状态，请按 KernelSU 官方文档清理其用户空间数据。
- 如果设备意外重启或出现内核告警，先让它完成开机，不要立即重试，并先保存日志。
- 本工具包不会写入 boot 镜像、OTA 包或任何分区，也不会解锁 BL。

## 验证状态与限制

运行前请先读 [docs/VALIDATION.md](docs/VALIDATION.md)。

- **已验证路径：** 在参考机上的一次成功运行中，利用链取得 euid=0 与所需权限，加载了打过补丁的 KernelSU 模块，恢复 Enforcing，并把当前上下文变成 u:r:ksu:s0。
- **用户空间注意事项：** 在那次记录中，旧版 exp 因只查找已安装应用目录下的 lib/arm64-v8a 而没有装上 KernelSU 用户空间；之后手动补完用户空间安装，su 才可用。发布包中的 bin/exp 已包含修复（依次尝试 lib/arm64 和 lib/arm64-v8a），但这个重新构建的二进制以及随包的一键脚本**尚未**在干净冷启动下做过端到端复验。
- **脚本：** 已通过语法检查。build-exp.sh 做过冒烟构建，能从打过补丁的源码生成格式正确的二进制；冷启动完整流程尚未验证。
- **适用范围：** 仅限本设备与本构建。其他 corot 构建、其他手机以及未来 OTA 都未验证，运行后很可能崩溃。root 不具备持久性。

## 来源、致谢与许可证

- 上游漏洞利用与原始研究：[woshigenm/CVE-2026-99491](https://github.com/woshigenm/CVE-2026-99491)，基底提交 fbcf84ccb2c3e94cbe9cb5460a8e40b17c46f6ee，GPL-2.0-only。上游 README 与源码注释举例的是 5.15.178 的 Redmi K70，那些示例偏移不适用于 corot。
- KernelSU：[tiann/KernelSU](https://github.com/tiann/KernelSU)，发布版本 [v3.3.2](https://github.com/tiann/KernelSU/releases/tag/v3.3.2)，GPL-3.0。
- 本工具包中的 corot 5.15.197 适配、一键脚本与文档：与上游代码一致，采用 GPL-2.0-only。随包的 ko_patch.c 仍为 MIT。详见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) 与 [LICENSE](LICENSE)。

## 免责声明

本项目仅用于安全研究与个人设备实验。修改手机的内核状态可能影响保修、触发安全机制或造成数据丢失。请自行对设备负责，并遵守所在地法律。作者与贡献者对任何损坏或滥用不承担责任。
