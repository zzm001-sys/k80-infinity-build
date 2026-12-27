# Redmi K80 (zorn) — Unofficial Infinity-X for Android 17 with BakaSU and SUSFS

[简体中文](README.md) · **English**

[Download 4.3](https://github.com/zzm001-sys/k80-infinity-release/releases/tag/k80-20261224) · [Known limitations (Chinese)](docs/limits.md) · [Telegram](https://t.me/zzm001k80build) · [Report an issue](https://github.com/zzm001-sys/k80-infinity-build/issues)

I maintain this build for my own **Redmi K80 (zorn, SM8650, Chinese model 24117RK2CC)**. This repository contains my device tree changes, kernel patches, build and flashing scripts, and notes on the problems I ran into along the way.

This is my first public project on GitHub. As a high school student in China, I'm excited to share something I've spent so much time working on. I'd love to hear how it works for you. I read issues as time allows, so replies may take a while.

I used AI agents, including DeepSeek Harness, for development, debugging, and documentation. I make the project decisions, test on my own device, and handle releases.

> **License note** — The original work covered by PolyForm Noncommercial is for noncommercial use only. Other components retain their respective licenses.

## Current status (December 2026)

| Component | Details |
| --- | --- |
| ROM | Project Infinity-X **4.3** (Android 17, SDK 37), signed with the AOSP test key, A/B OTA, **2026-12-01** security patch |
| Kernel | 6.1.176 with built-in BakaSU (a KernelSU fork), commit `477ae3f9`, driver **35346** |
| SUSFS | v2.4.0, all 10 features enabled, including `sus_path` for `/data/adb`, uname spoofing and AVC log spoofing |
| Fixed | Wake failures after screen-off, missing audio, SystemUI hanging at startup, the Internet tile in Quick Settings, micharge HAL startup, false “No internet” warnings in China, and the Dolby Atmos UI |
| Known limitations | Only the BASIC Play Integrity verdict passes. Alipay face verification is unavailable. Fast charging tops out at about 25 W. |

## Downloads

I publish all updates on GitHub Releases in [k80-infinity-release](https://github.com/zzm001-sys/k80-infinity-release/releases).

- **4.3 (latest)** · [release k80-20261224](https://github.com/zzm001-sys/k80-infinity-release/releases/tag/k80-20261224)
  - Full ROM, split into two parts (about 3.55 GB total). Download both files into the same directory and run the commands below.
  - Boot image with BakaSU 35346 and SUSFS 2.4.0 — `boot_zorn_6.1.176_bakasu35346_susfs240.img`
  - Instructions, release notes and checksums — `README-flash.md`, `RELEASE_NOTES.md`, `SHA256SUMS.txt`
- **4.2 (previous)** · [release k80-20261214](https://github.com/zzm001-sys/k80-infinity-release/releases/tag/k80-20261214) includes my Shizuku build and a rollback boot image.

```bash
cat zorn-4.3-23.12.2026.zip.part-00 zorn-4.3-23.12.2026.zip.part-01 > rom.zip
sha256sum rom.zip
```

The SHA-256 of the **merged 4.3 ZIP** should be `afe74b5dfe9c9e07d1f6f83239ddb6674dcc3b6dc6e5ad89645b565a4d2deae6`. Stop if it differs.

> **Before flashing**, read [docs/limits.md](docs/limits.md) and the release's `README-flash.md` (in Chinese). **Never flash bootloader partitions** such as `abl`, `xbl`, `tz` or `uefi`. Doing so may relock the bootloader.

## Repository layout

| Path | Contents |
| --- | --- |
| [device-tree/zorn/](device-tree/zorn/) | Full `device/xiaomi/zorn` working tree, including Chinese model identifiers, micharge and kdump SELinux policies, and Dolby prebuilt integration |
| [kernel/configs/](kernel/configs/) | `zorn_GKI.config` with SUSFS, KSU and other options |
| [kernel/patches/](kernel/patches/) | Full diff against the kernel tree's HEAD, covering SUSFS, KSU, charging enumeration, qcom_scm debugging and pstore kernel logs |
| [scripts/](scripts/) | `check-bakasu.sh` and `patch-updater-url.py` |
| [docs/](docs/) | [Build guide](docs/build.md), [fixes](docs/fixes.md) and known limitations, in Chinese |
| [manifests/](manifests/) | Manifest snapshot (`657f87c`) and `zorn.xml` for reproducing the build after upstream rebases |

## Quick start

### 1. Sync the source (100 GB or more)

```bash
# Recommended for reproducible builds. All 1,252 projects are pinned to specific commits.
repo init -u https://github.com/zzm001-sys/k80-infinity-build -b main \
          -m manifests/pinned.xml --git-lfs
repo sync -j8 --force-sync --no-clone-bundle

# Alternative manifest snapshot (657f87c). Projects tracking lineage-24.0 move with upstream.
# repo init -u https://github.com/zzm001-sys/k80-infinity-build -b main \
#           -m manifests/default.xml --git-lfs
# cp manifests/local_manifests/zorn.xml .repo/local_manifests/
# Overlay device-tree/zorn from this repository onto device/xiaomi/zorn.
# Extract vendor blobs from stock firmware. See docs/build.md.
```

### 2. Build the ROM

```bash
export SOONG_NINJA=ninja
source build/envsetup.sh
lunch infinity_zorn-user
mka bacon -j16        # About 45–60 minutes on my machine, limited by I/O
```

### 3. Build the kernel with Ninja

Apply the patch from the kernel source root. Run Ninja from the Android source root so it can use the build system's toolchain and flags. Avoid `mka` for this step.

```bash
# From the kernel source root
git apply /path/to/kernel/patches/0001-k80-kernel-changes.patch

# From the Android source root
prebuilts/build-tools/linux-x86/bin/ninja -f out/combined-infinity_zorn.ninja \
  -j16 out/target/product/zorn/boot.img
```

After pulling a new BakaSU commit, remove the cached driver objects with `rm -rf out/target/product/zorn/obj/KERNEL_OBJ/drivers/kernelsu` from the Android source root before rebuilding. The driver version is a compile-time macro.

### 4. Flash or roll back

See the final section of [docs/build.md](docs/build.md) (Chinese). Back up your current boot image with `dd` first. Flash only the partitions specified in the instructions, such as `boot`, `dtbo`, `vendor_boot` and `super`. **Never flash bootloader partitions.**

## Disclaimer

- You assume the risks of flashing, including data loss, an unbootable device or a relocked bootloader.
- This source repository does not distribute proprietary vendor or ODM blobs. Extract them from stock firmware.
- The Dolby libraries come from crDroid's `android_hardware_dolby` and are subject to the applicable licenses. This integration is for personal use.
- Notes on device fingerprint spoofing and app detection are provided for documentation only. Follow each app's terms of service.

## Licensing

See [LICENSE](LICENSE) for the terms that apply to each part of this repository.

| Component | License |
| --- | --- |
| `docs/`, `scripts/` and my original device tree changes | **PolyForm Noncommercial 1.0.0**. You may study, test, modify and share this work for noncommercial purposes. |
| `kernel/patches/` | **GPL-2.0-only**. These Linux kernel derivatives permit commercial use and carry no additional noncommercial restriction. See [LICENSE-NOTE](kernel/patches/LICENSE-NOTE.md). |
| Third-party components, including susfs4ksu, BakaSU, KernelSU, LineageOS device trees, the crDroid Dolby stack and Shizuku | Each component retains its upstream license. |

## Credits

My work brings together many people's contributions to get this build running on the K80. Thanks to the following projects and developers.

### ROM

- [Project Infinity-X](https://github.com/ProjectInfinity-X) — ROM and build framework
- [AOSP](https://source.android.com) — Android Open Source Project
- [LineageOS](https://github.com/LineageOS) — shared components and the default manifest revision, `lineage-24.0`

### Device trees and vendor files

- [zorn-trees](https://github.com/zorn-trees) — `device/xiaomi/zorn`, `sm8650-common`, `hardware/xiaomi` and the three kernel repositories
- [SnowyQuest](https://gitlab.com/SnowyQuest) — vendor blob repositories including `vendor/xiaomi/zorn`

### Kernel and root

- [LineageOS kernel_xiaomi_sm8650](https://github.com/zorn-trees/android_kernel_xiaomi_sm8650) — 6.1.176 kernel tree
- [KernelSU](https://github.com/tiann/KernelSU) by tiann — kernel-based root
- [BakaSU](https://github.com/Baka-SU/BakaSU) — the KernelSU fork used in this build
- [susfs4ksu](https://gitlab.com/simonpunk/susfs4ksu) by simonpunk — SUSFS v2.4.0

### Audio and Dolby

- [crdroidandroid/android_hardware_dolby](https://github.com/crdroidandroid/android_hardware_dolby) — Dolby libraries, `dax-default.xml` and the DMS service
- LunarisDolby (`org.lunaris.dolby`) — Dolby controls from the Android 16 build of Infinity-X 3.12

Dolby Laboratories owns the Dolby binaries and trademarks. My changes are for compatibility on my personal device.

### Tools and apps

- [Shizuku](https://github.com/RikkaApps/Shizuku) by RikkaApps — Android permission management. My build also includes upstream [PR #2721](https://github.com/RikkaApps/Shizuku/pull/2721) to fix app enumeration on Android 17.
- [payload_dumper](https://github.com/vm03/payload_dumper) — extracts partition images from stock OTA packages
- AOSP build tools including `mkbootimg`, `avbtool` and `mkdtimg`

Thanks to everyone who contributes code, writes documentation or answers questions in the Android community. This project wouldn't exist without you.
