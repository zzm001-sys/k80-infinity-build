# Redmi K80 (zorn) — 自维护 Infinity-X 17 + BakaSU/SUSFS 内核

> 个人自用项目，非官方发布。包含我为了让这台 **Redmi K80（zorn / SM8650 / 国行 24117RK2CC）** 长期可用而做的
> ROM 设备树改动、内核补丁、构建与刷机脚本，以及踩坑记录。
> 哈哈，这是我第一次在 GitHub 上公开自己的项目。作为一名来自中国的普通高中生，能把自己折腾了这么久的东西分享出来，我真的很兴奋。欢迎大家多多指教！我也没想着怎么样，每一条issue我有时间和精力我会认真看的。（不要嫌我回复太慢哈）
> 本项目在开发、调试及文档整理过程中使用了 AI Agent（DeepSeek Harness 等）辅助。项目方向、实际设备测试及最终发布由本人负责。
## 当前状态（2026-12）

| 项 | 值 |
|---|---|
| ROM | 自编 Project Infinity-X 4.2（Android 17 / SDK 37），AOSP testkey 签名，A/B OTA |
| 内核 | 6.1.176 + 内置 BakaSU（KernelSU 分支）`dca70aef` / driver **35307** / Built-in |
| SUSFS | v2.4.0，10 项 feature 全开（sus_path 隐藏 `/data/adb`、uname 伪装、AVC 日志欺骗等） |
| 已修复 | 熄屏唤不亮、无声、SystemUI 卡启动、QS Internet 磁贴、micharge HAL 自启、国内"无互联网"误判、Dolby Atmos UI |
| 已知限制 | Play Integrity 只过 BASIC；支付宝刷脸不可用；快充约 25W（详见 `docs/limits.md`） |

## 下载（Release）

成品都在 [k80-infinity-release](https://github.com/zzm001-sys/k80-infinity-release/releases)：

- **完整 ROM**：`zorn-4.2-28.11.2026.zip.part-00` + `part-01`（3.4G 分卷，合并：`cat part-* > rom.zip`，sha256 `780b3368…`）
- **内核 boot**：`boot_zorn_6.1.176_bakasu35307_susfs240.img`（BakaSU 35307 + SUSFS 2.4.0）与回滚镜像
- **自编 Shizuku**：`shizuku-v13.6.0-patched-arm64.apk`

刷机前务必读 [docs/limits.md](docs/limits.md)；只刷 boot/dtbo/vendor_boot/super 等分区，**不要刷 bootloader 分区**。

## 目录结构

```
device-tree/zorn/            # device/xiaomi/zorn 完整工作树（含国行标识、micharge/kdump sepolicy、Dolby 预编译位）
kernel/configs/              # zorn_GKI.config（SUSFS/KSU 等开关）
kernel/patches/              # 相对内核树 HEAD 的完整 diff（SUSFS、KSU、充电枚举、qcom_scm 调试、pstore klog 等）
scripts/                     # check-bakasu.sh / patch-updater-url.py
docs/                        # 构建、已修问题、已知限制
```

## 快速开始

### 1. 同步源码（约 100G+）

```bash
repo init -u https://github.com/ProjectInfinity-X/manifest -b 17 --git-lfs
repo sync -j8 --force-sync --no-clone-bundle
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

| 内容 | 许可 |
|---|---|
| `docs/`、`scripts/`、自己编写的设备树改动 | **PolyForm Noncommercial 1.0.0**（禁止商业使用） |
| `kernel/patches/` | **GPL-2.0-only**（Linux 内核衍生物，不能附加"禁止商用"限制，见 [LICENSE-NOTE](kernel/patches/LICENSE-NOTE.md)） |
| 第三方组件（susfs4ksu、BakaSU/KernelSU、LineageOS 设备树、crdroid Dolby 栈、Shizuku） | 各自上游许可 |

> 说明：PolyForm Noncommercial 允许个人学习、测试、修改与分享，**不允许商业用途**。
> 内核补丁部分因为是 GPL 衍生作品，GPL-2.0 本身允许商业使用，这一部分无法额外限制。

## 致谢

susfs4ksu（simonpunk）、BakaSU、LineageOS/zorn-trees、crdroid android_hardware_dolby、Shizuku。
