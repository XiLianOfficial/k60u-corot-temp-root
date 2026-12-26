# Offsets and derivation — corot / 5.15.197

This document records where the constants in exp.c came from, so the adaptation can be reviewed and repeated. The authoritative source is the patched source in src/cve-2026-99491/ and the diff in patches/0001-corot-5.15.197-adaptation.patch.

## English

### Target

- Device: Redmi K60 Ultra, codename corot, model family 23078RKD5C.
- System: HyperOS OS4.0.3.0.XMLCNXM, Android 17, build fingerprint Redmi/corot/corot:17/CP2A.260605.016/OS4.0.3.0.XMLCNXM:user/release-keys.
- Kernel: 5.15.197-android13-8-00017-g6a42d5ffa908-ab15936251.
- Bootloader: locked during the recorded run. SELinux: Enforcing.

### Analysis inputs

The official OTA full package used for analysis was published on 2026-12-16:

https://bkt-sgp-miui-ota-update-alisgp.oss-ap-southeast-1.aliyuncs.com/OS4.0.3.0.XMLCNXM/corot-ota_full-OS4.0.3.0.XMLCNXM-user-17.0-c4c5842cd5.zip

The boot.img inside that package is 67,108,864 bytes (header version 4, page size 4096). Its kernel is 25,080,198 bytes, stored at file offset 4096 as LZ4 legacy blocks. Decompression produced the raw ARM64 Image used for analysis (47,643,136 bytes). The kernel link base is 0xffffffc008000000.

- kallsyms data was extracted from the decompressed vmlinux to resolve the needed kernel symbols.
- BTF was parsed from the vmlinux to check structure layout. It starts at file offset 0x22f656c in this image.
- Call-site return addresses were found by scanning BL instructions and checking the surrounding disassembly.

### Symbols and link-time addresses

| Macro in exp.c | Link-time address | Symbol | Used by bundled exp? |
| --- | --- | --- | --- |
| SYM_UHID_WORKER | 0xffffffc009776cc0 | uhid_device_add_worker.cfi_jt | Yes — KASLR anchor |
| SYM_EVDEV_EVENTS | 0xffffffc008f32ef4 | evdev_events | Defined; not referenced |
| SYM_EVDEV_EVENTS_JT | 0xffffffc00974b508 | evdev_events.cfi_jt | Defined; not referenced |
| SYM_SELINUX_BLOB_SIZES | 0xffffffc00a17cab0 | selinux_blob_sizes | Defined; not referenced |
| SYM_SELINUX_STATE | 0xffffffc00adcad88 | selinux_state | Defined; not referenced |

The KASLR calculation in exp uses only the uhid worker anchor: slide = runtime worker.func address minus SYM_UHID_WORKER. In the recorded run, the leaked worker.func was 0xffffffde40b76cc0, giving slide 0x1e37400000. The four unused macros are filled in with this kernel's correct link-time addresses for reference and future porting; they are not part of the active path in this version.

### Call-site low-21-bit fingerprints

The tracefs kmem records used to locate cred and LSM-blob allocations filter on the low 21 bits of the allocation call-site, which is the return address after the BL instruction. The three constants were derived by disassembling each function in the corot vmlinux:

| Function | Function link address | Allocation call | Return address | Macro value |
| --- | --- | --- | --- | --- |
| prepare_creds | 0xffffffc00818adf0 | BL kmem_cache_alloc at +0x20 (target 0xffffffc0084fb374) | 0xffffffc00818ae14 | CRED_SITE_LOW21 = 0x18ae14 |
| security_prepare_creds | 0xffffffc0088ac35c | BL __kmalloc at +0x40 (target 0xffffffc0084fbef0) | 0xffffffc0088ac3a0 | BLOB_SITE_LOW21 = 0xac3a0 |
| avc_alloc_node | 0xffffffc0088b40a4 | BL kmem_cache_alloc at +0x24 (target 0xffffffc0084fb374) | 0xffffffc0088b40cc | AVC_SITE_LOW21 = 0xb40cc |

For each row, the macro value equals the return address masked with 0x1fffff. These are the values patched into src/exp.c.

### Structure offsets checked against BTF

All structure offsets hard-coded by the upstream exp matched this kernel's BTF, so no structure layout changes were needed. The checked values were:

| Structure | Fields checked |
| --- | --- |
| uhid_device (size 9264) | input_buf at 80; waitq at 4464; qlock at 4488; head at 4492; tail at 4493; outq at 4496; worker at 9216 |
| input_dev (size 1608) | evbit at 40; swbit at 200; sw at 464; event at 496; grab at 504; event_lock at 512; h_list at 1488; num_vals at 1520; max_vals at 1524; vals at 1528; timestamps at 1544 and 1552; inhibited at 1568 |
| cred (size 176) | usage at 0; uid at 4; gid at 8; suid at 12; sgid at 16; euid at 20; egid at 24; fsuid at 28; fsgid at 32; securebits at 36; cap_inheritable at 40; cap_permitted at 48; cap_effective at 56; cap_bset at 64; cap_ambient at 72; security at 120; user at 128; user_ns at 136; ucounts at 144; group_info at 152 |
| avc_node (size 72) | avd.allowed at 12; auditallow at 16; auditdeny at 20; seqno at 24; flags at 28; xp_node at 32; hash at 40; rhead at 56 |

The worker function pointer used for the KASLR anchor sits 24 bytes into the work_struct at uhid_device + 9216, hence the runtime value is read at offset 9240. The leak is read back through evdev as an EV_MSC/MSC_SERIAL event.

### Symbol table

bin/ko-syms-5.15.197-corot.txt contains 247 entries in the format "symbol link_address". They were produced by matching the undefined symbols of bin/ksu-a13.ko against the corot kernel's kallsyms. The recorded run patched the module with PATCHED=247 and MISSING=0. exp expects this file at /data/local/tmp/ko-syms-5.15.178.txt, which is why the launch scripts rename it on the device.

### Upstream example values are not valid here

Upstream README.md, README.zh-CN.md, docs/exp.md, and comments in exp.c describe a Redmi K70 (vermeer) on 5.15.178. Those addresses and call sites are different from corot. Do not use them. The active constants in src/exp.c and the tables above are the corot values. The file src/cve-2026-99491/src/ko_syms_5.15.178.txt is the upstream K70 reference table and is not used by the launchers.

### Repeating the derivation

1. Obtain the exact OS4.0.3.0.XMLCNXM full package and extract boot.img.
2. Decompress the LZ4 legacy kernel stream and locate the kernel base.
3. Parse kallsyms for uhid_device_add_worker.cfi_jt, evdev_events, evdev_events.cfi_jt, selinux_blob_sizes, selinux_state, and the call functions above.
4. Parse BTF and check the structure offsets listed above.
5. Disassemble prepare_creds, security_prepare_creds, and avc_alloc_node to confirm the BL return addresses.
6. Match bin/ksu-a13.ko's undefined symbols against kallsyms to rebuild the 247-entry table.
7. Apply the constants to src/exp.c and rebuild using scripts/build-exp.sh with a compatible Android NDK. Do not change only the binary; keep source and patch consistent.

## 中文

### 目标

- 设备：Redmi K60 Ultra，代号 corot，型号系列 23078RKD5C。
- 系统：澎湃OS OS4.0.3.0.XMLCNXM，Android 17，构建指纹 Redmi/corot/corot:17/CP2A.260605.016/OS4.0.3.0.XMLCNXM:user/release-keys。
- 内核：5.15.197-android13-8-00017-g6a42d5ffa908-ab15936251。
- 记录运行时 BL 为锁定，SELinux 为 Enforcing。

### 分析输入

分析所用官方完整卡刷包发布于 2026-12-16：

https://bkt-sgp-miui-ota-update-alisgp.oss-ap-southeast-1.aliyuncs.com/OS4.0.3.0.XMLCNXM/corot-ota_full-OS4.0.3.0.XMLCNXM-user-17.0-c4c5842cd5.zip

包内 boot.img 为 67,108,864 字节（header version 4，页大小 4096），内核为 25,080,198 字节，从文件偏移 4096 处开始，以 LZ4 legacy 块存放。解压后得到用于分析的原始 ARM64 Image，大小 47,643,136 字节；内核链接基址为 0xffffffc008000000。

- 从解压后的 vmlinux 提取 kallsyms，解析所需内核符号。
- 解析 vmlinux 内的 BTF，核对结构布局；本镜像中 BTF 从文件偏移 0x22f656c 开始。
- 扫描 BL 指令并核对周边反汇编，得到调用点返回地址。

### 符号与链接期地址

| exp.c 中的宏 | 链接期地址 | 符号 | 随包 exp 是否使用 |
| --- | --- | --- | --- |
| SYM_UHID_WORKER | 0xffffffc009776cc0 | uhid_device_add_worker.cfi_jt | 使用，作为 KASLR 锚点 |
| SYM_EVDEV_EVENTS | 0xffffffc008f32ef4 | evdev_events | 仅定义，未被引用 |
| SYM_EVDEV_EVENTS_JT | 0xffffffc00974b508 | evdev_events.cfi_jt | 仅定义，未被引用 |
| SYM_SELINUX_BLOB_SIZES | 0xffffffc00a17cab0 | selinux_blob_sizes | 仅定义，未被引用 |
| SYM_SELINUX_STATE | 0xffffffc00adcad88 | selinux_state | 仅定义，未被引用 |

exp 的 KASLR 计算只使用 uhid worker 锚点：slide = 运行时泄漏的 worker.func 地址减去 SYM_UHID_WORKER。记录运行中泄漏到的 worker.func 为 0xffffffde40b76cc0，由此得到 slide 0x1e37400000。另外四个未使用宏已填入本内核的正确链接期地址，供参考和以后移植，在当前版本中不参与实际路径。

### 调用点低 21 位指纹

用于定位 cred 和 LSM blob 分配的 tracefs kmem 记录，会按分配调用点的低 21 位过滤；该调用点就是 BL 指令之后的返回地址。三个常量由 corot vmlinux 中对应函数的反汇编得到：

| 函数 | 函数链接地址 | 分配调用 | 返回地址 | 宏值 |
| --- | --- | --- | --- | --- |
| prepare_creds | 0xffffffc00818adf0 | +0x20 处 BL kmem_cache_alloc（目标 0xffffffc0084fb374） | 0xffffffc00818ae14 | CRED_SITE_LOW21 = 0x18ae14 |
| security_prepare_creds | 0xffffffc0088ac35c | +0x40 处 BL __kmalloc（目标 0xffffffc0084fbef0） | 0xffffffc0088ac3a0 | BLOB_SITE_LOW21 = 0xac3a0 |
| avc_alloc_node | 0xffffffc0088b40a4 | +0x24 处 BL kmem_cache_alloc（目标 0xffffffc0084fb374） | 0xffffffc0088b40cc | AVC_SITE_LOW21 = 0xb40cc |

每行的宏值等于返回地址与 0x1fffff 的按位与。这些值已写入 src/exp.c。

### 用 BTF 核对的结构偏移

上游 exp 硬编码的所有结构偏移都与本内核 BTF 一致，因此不需要修改结构布局。核对过的值如下：

| 结构 | 已核对字段 |
| --- | --- |
| uhid_device（大小 9264） | input_buf 80；waitq 4464；qlock 4488；head 4492；tail 4493；outq 4496；worker 9216 |
| input_dev（大小 1608） | evbit 40；swbit 200；sw 464；event 496；grab 504；event_lock 512；h_list 1488；num_vals 1520；max_vals 1524；vals 1528；timestamp 1544 与 1552；inhibited 1568 |
| cred（大小 176） | usage 0；uid 4；gid 8；suid 12；sgid 16；euid 20；egid 24；fsuid 28；fsgid 32；securebits 36；cap_inheritable 40；cap_permitted 48；cap_effective 56；cap_bset 64；cap_ambient 72；security 120；user 128；user_ns 136；ucounts 144；group_info 152 |
| avc_node（大小 72） | avd.allowed 12；auditallow 16；auditdeny 20；seqno 24；flags 28；xp_node 32；hash 40；rhead 56 |

KASLR 锚点使用的 worker 函数指针位于 uhid_device + 9216 的 work_struct 内、再偏移 24 字节，即运行时从 9240 处读出。该泄漏值通过 evdev 的 EV_MSC/MSC_SERIAL 事件读回。

### 符号表

bin/ko-syms-5.15.197-corot.txt 包含 247 条“符号 链接地址”记录，由 bin/ksu-a13.ko 的未定义符号与 corot 内核 kallsyms 匹配得到。记录运行中的模块补丁结果为 PATCHED=247、MISSING=0。exp 默认从 /data/local/tmp/ko-syms-5.15.178.txt 读取该表，一键脚本因此会在设备上改成这个文件名。

### 上游示例值不适用于本机

上游 README.md、README.zh-CN.md、docs/exp.md 以及 exp.c 的注释，描述的是 5.15.178 的 Redmi K70（vermeer），地址和调用点均与 corot 不同，不能直接使用。有效常量以 src/exp.c 和本页表格为准。src/cve-2026-99491/src/ko_syms_5.15.178.txt 是上游 K70 参考符号表，一键脚本不会使用它。

### 复现推导

1. 取得确切的 OS4.0.3.0.XMLCNXM 完整包并解出 boot.img。
2. 解压 LZ4 legacy 内核流并确定内核基址。
3. 从 kallsyms 解析 uhid_device_add_worker.cfi_jt、evdev_events、evdev_events.cfi_jt、selinux_blob_sizes、selinux_state，以及上面的调用函数。
4. 解析 BTF，核对本页列出的结构偏移。
5. 反汇编 prepare_creds、security_prepare_creds 和 avc_alloc_node，确认 BL 返回地址。
6. 把 bin/ksu-a13.ko 的未定义符号与 kallsyms 匹配，重建 247 条符号表。
7. 把常量写回 src/exp.c，用兼容的 Android NDK 执行 scripts/build-exp.sh。不要只替换二进制，需保持源码与补丁一致。
