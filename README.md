# Redmi K80 (zorn) — 自维护 Infinity-X 17 + BakaSU/SUSFS 内核

**简体中文** · [English](README.en.md)

⚠️ 本项目中采用 PolyForm Noncommercial 许可的原创部分禁止商业使用，其余部分遵循各自的上游许可证。
## 💬 交流与讨论 / Discussion

[Telegram](https://t.me/zzm001k80build)

欢迎交流使用体验、反馈问题及提出建议。
Feel free to share your experience, report bugs,
and make suggestions.

所有版本更新均通过 GitHub Releases 发布。
All updates are published via GitHub Releases.
> 个人自用项目，非官方发布。包含我为了让这台 **Redmi K80（zorn / SM8650 / 国行 24117RK2CC）** 长期可用而做的
> ROM 设备树改动、内核补丁、构建与刷机脚本，以及踩坑记录。
> 哈哈，这是我第一次在 GitHub 上公开自己的项目。作为一名来自中国的普通高中生，能把自己折腾了这么久的东西分享出来，我真的很兴奋。欢迎大家多多指教！我也没想着怎么样，每一条issue我有时间和精力我会认真看的。（不要嫌我回复太慢哈）
> 本项目在开发、调试及文档整理过程中使用了 AI Agent（DeepSeek Harness 等）辅助。项目方向、实际设备测试及最终发布由本人负责。
## 当前状态（2026-12）

| 项 | 值 |
|---|---|
| ROM | 自编 Project Infinity-X **4.3**（Android 17 / SDK 37），AOSP testkey 签名，A/B OTA；安全补丁 **2026-12-01** |
| 内核 | 6.1.176 + 内置 BakaSU（KernelSU 分支）`477ae3f9` / driver **35346** / Built-in |
| SUSFS | v2.4.0，10 项 feature 全开（sus_path 隐藏 `/data/adb`、uname 伪装、AVC 日志欺骗等） |
| 已修复 | 熄屏唤不亮、无声、SystemUI 卡启动、QS Internet 磁贴、micharge HAL 自启、国内"无互联网"误判、Dolby Atmos UI |
| 已知限制 | Play Integrity 只过 BASIC；支付宝刷脸不可用；快充约 25W（详见 `docs/limits.md`） |

## 下载（Release）

成品都在 [k80-infinity-release](https://github.com/zzm001-sys/k80-infinity-release/releases)，最新是 **4.3**：

- **最新 4.3**：[release k80-20261224](https://github.com/zzm001-sys/k80-infinity-release/releases/tag/k80-20261224)
  - 完整 ROM：`zorn-4.3-23.12.2026.zip.part-00` + `part-01`（3.55G 分卷，合并：`cat zorn-4.3-23.12.2026.zip.part-* > rom.zip`，sha256 `afe74b5d…`）
  - 内核 boot：`boot_zorn_6.1.176_bakasu35346_susfs240.img`（BakaSU 35346 + SUSFS 2.4.0）
  - 说明：`README-flash.md` / `RELEASE_NOTES.md` / `SHA256SUMS.txt`
- **旧版 4.2**：[release k80-20261214](https://github.com/zzm001-sys/k80-infinity-release/releases/tag/k80-20261214)（含自编 Shizuku APK、回滚 boot）

刷机前务必读 [docs/limits.md](docs/limits.md)；只刷 boot/dtbo/vendor_boot/super 等分区，**不要刷 bootloader 分区**。

## 目录结构

```
device-tree/zorn/            # device/xiaomi/zorn 完整工作树（含国行标识、micharge/kdump sepolicy、Dolby 预编译位）
kernel/configs/              # zorn_GKI.config（SUSFS/KSU 等开关）
kernel/patches/              # 相对内核树 HEAD 的完整 diff（SUSFS、KSU、充电枚举、qcom_scm 调试、pstore klog 等）
scripts/                     # check-bakasu.sh / patch-updater-url.py
docs/                        # 构建、已修问题、已知限制
manifests/                   # 构建时用的 manifest 快照（657f87c）+ zorn.xml（上游已 rebase，靠它复现）
```

## 快速开始

### 1. 同步源码（约 100G+）

```bash
# 精确复现（推荐）：所有 1252 个项目都钉在具体 commit
repo init -u https://github.com/zzm001-sys/k80-infinity-build -b main \
          -m manifests/pinned.xml --git-lfs
repo sync -j8 --force-sync --no-clone-bundle

# 或：用 default.xml（657f87c 的 manifest 快照，但跟 lineage-24.0 分支的项目会随上游前进）
# repo init -u https://github.com/zzm001-sys/k80-infinity-build -b main \
#           -m manifests/default.xml --git-lfs
# cp manifests/local_manifests/zorn.xml .repo/local_manifests/
# 把本仓库 device-tree/zorn 覆盖到 device/xiaomi/zorn，
# vendor blobs 用你从官方固件提取的（本仓库不提供 blob，见 docs/build.md）
```

### 2. 构建 ROM

```bash
export SOONG_NINJA=ninja
source build/envsetup.sh
lunch infinity_zorn-user
mka bacon -j16        # 约 45-60 分钟（IO 瓶颈）
```

### 3. 构建内核（不要用 mka）

```bash
# 应用内核补丁（在内核树根）
git apply /path/to/kernel/patches/0001-k80-kernel-changes.patch

# 编译 boot.img（工具链/参数由 ninja 注入）
prebuilts/build-tools/linux-x86/bin/ninja -f out/combined-infinity_zorn.ninja \
  -j16 out/target/product/zorn/boot.img
```

> 拉了新的 BakaSU 提交后，必须 `rm -rf out/target/product/zorn/obj/KERNEL_OBJ/drivers/kernelsu`
> 才会更新驱动版本号（版本号是编译期宏）。

### 4. 刷入与回滚

见 `docs/build.md` 末节。要点：只刷 boot / dtbo / vendor_boot / super 等分区，
**绝对不要刷 bootloader 分区**（abl/xbl/tz/uefi…），并用 `dd` 先备份当前 boot。

## 免责声明

- 刷机有风险，变砖/丢数据/失去 BL 解锁状态请自行承担；
- 本项目**不包含**任何厂商闭源 blob（vendor/odm 等），请自行从官方固件提取；
- Dolby 相关库来自 crdroid `android_hardware_dolby`（GPL/相应许可），仅作个人使用；
- 设备指纹伪装/检测对抗相关内容仅为记录，请遵守各应用服务条款。

## 许可证

本项目各部分许可是分开的（见 [LICENSE](LICENSE)）：

⚠️ 本项目中采用 PolyForm Noncommercial 许可的原创部分禁止商业使用，其余部分遵循各自的上游许可证。
| 内容 | 许可 |
|---|---|
| `docs/`、`scripts/`、自己编写的设备树改动 | **PolyForm Noncommercial 1.0.0**（禁止商业使用） |
| `kernel/patches/` | **GPL-2.0-only**（Linux 内核衍生物，不能附加"禁止商用"限制，见 [LICENSE-NOTE](kernel/patches/LICENSE-NOTE.md)） |
| 第三方组件（susfs4ksu、BakaSU/KernelSU、LineageOS 设备树、crdroid Dolby 栈、Shizuku） | 各自上游许可 |

> 说明：PolyForm Noncommercial 允许个人学习、测试、修改与分享，**不允许商业用途**。
> 内核补丁部分因为是 GPL 衍生作品，GPL-2.0 本身允许商业使用，这一部分无法额外限制。

## 致谢（Credits）

这个项目在我看来，主要是把很多人的工作拼起来，使其能在 K80 上运行。感谢以下项目与开发者：

### ROM 基础
- [Project Infinity-X](https://github.com/ProjectInfinity-X) — ROM 本体与构建框架
- [AOSP](https://source.android.com) — Android 开源项目
- [LineageOS](https://github.com/LineageOS) — manifest 默认 revision `lineage-24.0`，大量公共组件来自此处

### 设备树与 Vendor
- [zorn-trees](https://github.com/zorn-trees) — `device/xiaomi/zorn`、`sm8650-common`、`hardware/xiaomi` 与内核三件套
- [SnowyQuest](https://gitlab.com/SnowyQuest) — `vendor/xiaomi/zorn` 等闭源 blobs 仓库

### 内核与 Root
- [LineageOS kernel_xiaomi_sm8650](https://github.com/zorn-trees/android_kernel_xiaomi_sm8650) — 6.1.176 内核树
- [KernelSU](https://github.com/tiann/KernelSU)（tiann）— 内核级 root 方案
- [BakaSU](https://github.com/Baka-SU/BakaSU) — 实际使用的 KernelSU 分支
- [susfs4ksu](https://gitlab.com/simonpunk/susfs4ksu)（simonpunk）— SUSFS 隐藏方案（v2.4.0）

### 音频 / Dolby
- [crdroidandroid/android_hardware_dolby](https://github.com/crdroidandroid/android_hardware_dolby) — Dolby 库、`dax-default.xml` 与 DMS 服务
- LunarisDolby（`org.lunaris.dolby`）— Dolby 控制 UI，来自 A16 时代的 Infinity-X 3.12 ROM
- *Dolby 相关二进制与商标版权归 Dolby Laboratories，本项目仅作个人设备上的兼容性适配。*

### 工具与应用
- [Shizuku](https://github.com/RikkaApps/Shizuku)（RikkaApps）— Android 权限管理框架；本项目自编译版本额外合入了上游 [PR #2721](https://github.com/RikkaApps/Shizuku/pull/2721)（修复 Android 17 上的应用枚举问题）
- [payload_dumper](https://github.com/vm03/payload_dumper) — 从官方 OTA 中提取分区镜像
- AOSP 的 `mkbootimg` / `avbtool` / `mkdtimg` 等构建工具

### 最后
感谢所有为 Android 开源社区贡献代码、文档和答疑的人。
没有你们的工作，就没有这个项目。
