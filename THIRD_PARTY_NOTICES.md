# Third-Party Notices

This file describes the third-party components actually included in the k60u-corot-temp-root-v1.0.0 bundle. The file src/cve-2026-99491/THIRD_PARTY_NOTICES.md is the upstream notice at the base commit and is retained for provenance; where the two differ, this root-level notice is the authoritative one for this bundle.

No affiliation with Xiaomi, Redmi, KernelSU, or the upstream authors is claimed.

## Component summary

| Component | Files in this bundle | Source / version | License | Notes |
| --- | --- | --- | --- | --- |
| CVE-2026-99491 upstream source | src/cve-2026-99491/** | https://github.com/woshigenm/CVE-2026-99491 at fbcf84ccb2c3e94cbe9cb5460a8e40b17c46f6ee | GPL-2.0-only | Two files modified for corot: src/exp.c and src/ksu_boot.c |
| ko_patch.c | src/cve-2026-99491/src/ko_patch.c | Upstream CVE-2026-99491; upstream attributes the file to CVE-2026-98260 | MIT, copyright (c) 2026 woshigenm | Unmodified in this bundle; see licenses/MIT-ko_patch.txt |
| K70 5.15.178 symbol table (reference only) | src/cve-2026-99491/src/ko_syms_5.15.178.txt | Upstream CVE-2026-99491 | GPL-2.0 (as distributed upstream) | Not used for corot; included only because it is part of the upstream source |
| Corot 5.15.197 symbol table | bin/ko-syms-5.15.197-corot.txt | Derived from the corot kernel image named in README.md | GPL-2.0-only | 247 symbols; loaded by exp as ko-syms-5.15.178.txt on the device |
| KernelSU LKM | bin/ksu-a13.ko | https://github.com/tiann/KernelSU/releases/tag/v3.3.2, asset lkm-aarch64-android13-5.15_kernelsu.ko | GPL-3.0 | SHA-256 c4a306b5296aea1224b279e20497cd31066827dcfc512bfd1e57f86570fff749; unmodified official asset |
| KernelSU manager APK | manager/KernelSU_v3.3.2_32767-release.apk | https://github.com/tiann/KernelSU/releases/tag/v3.3.2, asset KernelSU_v3.3.2_32767-release.apk | GPL-3.0 | SHA-256 6ec8cf9be90b88328e9298702b43be42c1d12f8843c34dddf8de6bee38115790; unmodified official asset |
| KernelSU userspace binary | bin/ksud | Extracted from the manager APK entry lib/arm64-v8a/libksud.so | GPL-3.0 | SHA-256 08f891d2a58e530458d9ee0554734a351449a9b9b5929fe30287fc728b133bc4; not the separate standalone ksud asset |
| Corot adaptation, launchers, build script, docs | bin/exp, scripts/**, patches/**, docs/**, README*, RELEASE_NOTES.md, THIRD_PARTY_NOTICES.md, FILE_MANIFEST.md | This bundle | GPL-2.0-only | The patch is provided as patches/0001-corot-5.15.197-adaptation.patch |

## GPL-2.0-only components

The upstream CVE-2026-99491 project is distributed under GPL-2.0-only (its LICENSE file contains the GNU GPL v2 text and its README states GPL-2.0-only). The upstream repository, corresponding sources, and license are available at:

https://github.com/woshigenm/CVE-2026-99491

The complete modified source tree is included in src/cve-2026-99491/. The corot changes are also provided as a patch against commit fbcf84ccb2c3e94cbe9cb5460a8e40b17c46f6ee in patches/. The license text is in LICENSE and licenses/GPL-2.0.txt.

## MIT component

src/cve-2026-99491/src/ko_patch.c is distributed under the MIT license, copyright (c) 2026 woshigenm, according to the upstream THIRD_PARTY_NOTICES.md. The license text is in licenses/MIT-ko_patch.txt.

## GPL-3.0 components (KernelSU)

KernelSU is distributed under GPL-3.0. The manager APK and the LKM are unmodified assets from the official v3.3.2 release; bin/ksud is a byte-for-byte extraction of the manager APK's lib/arm64-v8a/libksud.so. Corresponding source, license, and release artifacts are available at:

https://github.com/tiann/KernelSU/releases/tag/v3.3.2

The GPL-3.0 license text is in licenses/GPL-3.0.txt. The unmodified manager APK may contain additional third-party components under their own licenses; see the KernelSU project and the app's own notices for those components.

## Kernel symbol table

The symbol table for corot is generated from kallsyms data in the kernel image of the exact target build. Kernel symbol names and link-time addresses are factual build data. It is distributed with this GPL-2.0-only project for use with the bundled exploit. The upstream K70 symbol table in the source tree remains under its upstream license and is not used for corot.

## No warranty

All components are provided without warranty. See the GPL texts for the applicable warranty disclaimers.
