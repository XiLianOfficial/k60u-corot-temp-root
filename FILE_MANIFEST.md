# File manifest / 文件清单

Per-file inventory for `k60u-corot-temp-root-v1.0.0`. Sizes are in bytes. `FILE_MANIFEST.md` and the root `SHA256SUMS` are generated files and do not list themselves; the root `SHA256SUMS` covers this manifest and every other listed file.

本发布包逐文件清单，大小单位为字节。`FILE_MANIFEST.md` 与根目录 `SHA256SUMS` 为生成文件，不在此表内；根目录 `SHA256SUMS` 覆盖本清单及其他所有列出文件。

Total listed files: 45 / 共列出文件：45；total bytes / 总字节数：21690021

| Path | Bytes | Purpose (English) | 用途（中文） |
| --- | ---: | --- | --- |
| `LICENSE` | 18011 | GPL-2.0-only license text for this package | 本发布包的 GPL-2.0-only 许可证正文 |
| `README.md` | 21663 | Bilingual overview (Chinese first, then English), quick start, verification, limits and file guide | 中英双语总览（中文在前、英文在后）、快速开始、验证、限制与文件说明 |
| `README.zh-CN.md` | 10580 | 中文总览、快速开始、验证、限制与文件说明 | 中文总览、快速开始、验证、限制与文件说明 |
| `RELEASE_NOTES.md` | 8670 | GitHub Release body (Chinese first, then English) | GitHub 发布页正文（中文在前、英文在后） |
| `THIRD_PARTY_NOTICES.md` | 4339 | Component sources, versions and license mapping | 组件来源、版本与许可证对应关系 |
| `bin/exp` | 177248 | Reference arm64 exploit binary built from the adapted source | 由适配后源码构建的 arm64 参考 exploit 可执行文件 |
| `bin/ko-syms-5.15.197-corot.txt` | 8795 | Corot symbol table for ko_patch; pushed as ko-syms-5.15.178.txt on the device | ko_patch 使用的 corot 符号表；在设备上推送为 ko-syms-5.15.178.txt |
| `bin/ksu-a13.ko` | 481176 | KernelSU LKM for android13-5.15 (official v3.3.2 asset) | KernelSU android13-5.15 LKM（官方 v3.3.2 资产） |
| `bin/ksud` | 5427408 | KernelSU userspace binary (libksud.so from the v3.3.2 manager APK) | KernelSU 用户空间程序（取自 v3.3.2 管理器 APK 的 libksud.so） |
| `docs/OFFSETS.md` | 11983 | Symbols, BTF layouts, call sites and adaptation notes (bilingual) | 符号、BTF 布局、调用点与适配说明（中英） |
| `docs/VALIDATION.md` | 12474 | Recorded run, verification status and unverified items (bilingual) | 实测记录、验证状态与未验证项（中英） |
| `evidence/exp-success-run.log` | 2505 | Raw log of the recorded run (before the libksud path fix; see VALIDATION) | 记录运行的原始日志（libksud 路径修复前；见 VALIDATION） |
| `evidence/ksu_verify4.png` | 286493 | KernelSU manager screenshot after the manual userspace install | 手动安装用户空间后的 KernelSU 管理器截图 |
| `licenses/GPL-2.0.txt` | 18011 | GPL-2.0 full text | GPL-2.0 全文 |
| `licenses/GPL-3.0.txt` | 35149 | GPL-3.0 full text (KernelSU components) | GPL-3.0 全文（KernelSU 组件） |
| `licenses/MIT-ko_patch.txt` | 1066 | MIT notice for the ko_patch.c origin | ko_patch.c 来源的 MIT 声明 |
| `manager/KernelSU_v3.3.2_32767-release.apk` | 14877611 | KernelSU manager v3.3.2 (32767) APK from the official release | KernelSU 管理器 v3.3.2 (32767) 官方发布 APK |
| `patches/0001-corot-5.15.197-adaptation.patch` | 3429 | Unified diff of the corot adaptation against the base commit | 相对基线提交的 corot 适配 unified diff |
| `patches/base-commit.txt` | 42 | Upstream commit the patch applies to | 补丁所基于的上游提交 |
| `scripts/build-exp.sh` | 2027 | Rebuild bin/exp from the bundled source with an Android NDK | 使用 Android NDK 从随包源码重建 bin/exp |
| `scripts/install-ksu.sh` | 913 | Manual device-side KernelSU userspace fallback (root shell) | 设备端手动安装 KernelSU 用户空间的兜底脚本（root shell） |
| `scripts/reroot-windows.cmd` | 170 | Windows double-click wrapper for the PowerShell launcher | Windows 双击入口，调用 PowerShell 启动器 |
| `scripts/reroot-windows.ps1` | 6523 | Windows: checks, push, run EXP, poll, validate su | Windows：前置检查、推送、运行 EXP、轮询、验证 su |
| `scripts/reroot.sh` | 5834 | Linux/macOS Bash launcher with the same flow | Linux/macOS Bash 启动脚本，流程相同 |
| `src/cve-2026-99491/.editorconfig` | 229 | Upstream repository file (unmodified) | 上游仓库文件（未修改） |
| `src/cve-2026-99491/.gitignore` | 480 | Upstream repository file (unmodified) | 上游仓库文件（未修改） |
| `src/cve-2026-99491/LICENSE` | 18011 | Upstream GPL-2.0 license text | 上游 GPL-2.0 许可证正文 |
| `src/cve-2026-99491/Makefile` | 3988 | Upstream build configuration (K70 5.15.178 reference defaults) | 上游构建配置（默认参考 K70 5.15.178） |
| `src/cve-2026-99491/README.md` | 9840 | Upstream README (K70 5.15.178 reference; use this kit's README for corot) | 上游 README（K70 5.15.178 参考；corot 请看本发布包 README） |
| `src/cve-2026-99491/README.zh-CN.md` | 9411 | Upstream Chinese README (K70 5.15.178 reference) | 上游中文 README（K70 5.15.178 参考） |
| `src/cve-2026-99491/THIRD_PARTY_NOTICES.md` | 1567 | Upstream third-party notices (historical; root notice supersedes) | 上游第三方声明（历史；以根目录声明为准） |
| `src/cve-2026-99491/app/README.md` | 809 | Upstream app directory notes | 上游 app 目录说明 |
| `src/cve-2026-99491/assets/donate.jpg` | 64513 | Upstream donation image (reference only; not installed on device) | 上游捐赠图片（仅供参考；不会安装到设备） |
| `src/cve-2026-99491/docs/exp.md` | 7229 | Upstream exploit notes (K70 5.15.178 reference) | 上游 exploit 说明（K70 5.15.178 参考） |
| `src/cve-2026-99491/scripts/leak/README.md` | 4239 | Upstream KASLR leak helper documentation | 上游 KASLR 泄漏辅助工具说明 |
| `src/cve-2026-99491/scripts/leak/gen_rdesc.py` | 2969 | Upstream leak helper | 上游泄漏辅助脚本 |
| `src/cve-2026-99491/scripts/leak/leakgen.c` | 6481 | Upstream leak helper source | 上游泄漏辅助工具源码 |
| `src/cve-2026-99491/scripts/leak/run-leak.sh` | 1015 | Upstream leak helper runner | 上游泄漏辅助工具运行脚本 |
| `src/cve-2026-99491/src/exp.c` | 60744 | Main exploit source, adapted for corot 5.15.197 (modified) | 主 exploit 源码，已适配 corot 5.15.197（已修改） |
| `src/cve-2026-99491/src/ko_patch.c` | 28374 | ELF/module patcher (unmodified; MIT; see licenses/MIT-ko_patch.txt) | ELF/模块补丁器（未修改；MIT；见 licenses/MIT-ko_patch.txt） |
| `src/cve-2026-99491/src/ko_syms_5.15.178.txt` | 7932 | Upstream K70 symbol table; not used for corot | 上游 K70 符号表；corot 不使用 |
| `src/cve-2026-99491/src/ksu_boot.c` | 15406 | KernelSU bootstrap source, adapted for the corot libksud path (modified) | KernelSU 引导源码，已适配 corot 的 libksud 路径（已修改） |
| `src/cve-2026-99491/src/ksu_boot.h` | 1041 | Upstream header (unmodified) | 上游头文件（未修改） |
| `src/cve-2026-99491/src/poc.c` | 17542 | Upstream proof-of-concept source; not used by the launcher | 上游 PoC 源码；启动脚本不使用 |
| `src/cve-2026-99491/src/vuln_precheck.h` | 6081 | Upstream precheck header (unmodified; not referenced by exp.c) | 上游预检查头文件（未修改；exp.c 未引用） |
