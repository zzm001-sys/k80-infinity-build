# 构建指南（zorn / Infinity-X 17）

## 0. 环境

- Ubuntu 24.04+（我用 26.10），JDK 21，`repo`，`ccache`
- 内存 ≥ 21G + swap ≥ 50G（soong 解析峰值可达 18G）
- 源码放 ext4 磁盘（USB 移动硬盘可以，但会掉挂载，`udisksctl mount -b /dev/sda1` 重挂）
- **out 必须是源码树内真实目录**，不能软链或 OUT_DIR 外置

```bash
sudo apt install -y openjdk-21-jdk ccache ccache git-lfs python3
mkdir -p ~/bin && curl -s https://storage.googleapis.com/git-repo-downloads/repo > ~/bin/repo && chmod +x ~/bin/repo
```

## 1. 同步源码

```bash
mkdir -p ~/k80/a17-src && cd ~/k80/a17-src
repo init -u https://github.com/zzm001-sys/k80-infinity-build -b main \
          -m manifests/pinned.xml --git-lfs
repo sync -j8 --force-sync --no-clone-bundle --retry-fetches 10
# pinned.xml 把所有 1252 个项目钉在具体 commit，能精确复现这套 4.2
#（想要 657f87c 那份 manifest 的“活”版本用 manifests/default.xml，branch 项目会随上游走）
#（想跟上游最新 4.3 就换回 ProjectInfinity-X/manifest -b 17，但设备树保留本仓库版本）
```

> 本网络下 `android.googlesource.com` 常超时，重试即可；国内镜像 TLS 握手失败，别用。

## 2. 放入设备树与 blobs

```bash
# 设备树：用本仓库 device-tree/zorn 覆盖
rm -rf device/xiaomi/zorn && cp -a /path/to/k80-infinity-build/device-tree/zorn device/xiaomi/
```

**vendor blobs 不随本仓库分发**（小米闭源，体积 3G+）。从官方固件提取：

```bash
# 官方固件（zorn，OS4.x，Android 17）解包 payload.bin
pip install protobuf bsdiff4 brotli zstandard
python3 payload_dumper.py payload.bin --images vendor product system_ext odm vendor_dlkm
# 用 extract-files 或手动把文件放进 vendor/xiaomi/zorn/proprietary/
```

> 至少需要：`vendor/xiaomi/zorn/proprietary/{vendor,product,system_ext,odm,vendor_dlkm}`，
> 以及 `system_ext/priv-app/LunarisDolby`、`odm/firmware/sipa.bin`、micharge 四件套。

## 3. 构建 ROM

```bash
export SOONG_NINJA=ninja            # 绕过 siso 沙箱问题
source build/envsetup.sh
lunch infinity_zorn-user
mka bacon -j16                      # 45-60 分钟，日志看 e2fsdroid/delta_generator 进度
```

产物：`out/target/product/zorn/Project_Infinity-X-*.zip`（A/B OTA，testkey 签名）。

## 4. 构建内核（带 BakaSU + SUSFS）

```bash
cd kernel/xiaomi/sm8650
git apply /path/to/0001-k80-kernel-changes.patch   # SUSFS/KSU/枚举修复等

cd ../../..
# 若更新了 BakaSU 源码（drivers/kernelsu 软链到 BakaSU/kernel），先清对象：
rm -rf out/target/product/zorn/obj/KERNEL_OBJ/drivers/kernelsu
prebuilts/build-tools/linux-x86/bin/ninja -f out/combined-infinity_zorn.ninja \
  -j16 out/target/product/zorn/boot.img
```

验证内核真的编进去了：

```bash
strings out/target/product/zorn/obj/KERNEL_OBJ/vmlinux | grep -m1 '4.2.0-rc3'
# 应看到 v4.2.0-rc3-<BakaSU commit 短哈希>
```

## 5. 刷入

```bash
# 方式 A：fastboot（推荐，需要进 bootloader）
fastboot getvar current-slot
fastboot flash boot_b boot.img && fastboot reboot

# 方式 B：root adb 直接 dd（免 reboot bootloader）
adb shell "dd if=/dev/block/by-name/boot_b of=/data/local/tmp/boot_backup.img"
adb push boot.img /data/local/tmp/boot_new.img
adb shell "dd if=/data/local/tmp/boot_new.img of=/dev/block/by-name/boot_b"
adb shell "sync; md5sum /dev/block/by-name/boot_b"
adb reboot
```

**红线**：不要刷 `abl/xbl/tz/uefi/xbl_config/keymaster/...` 等 bootloader 分区。

## 6. 回滚

- 保留 `dd` 备份的旧 boot；
- A/B 机型可 `fastboot --set-active=a` 切到旧槽（若另一槽未动）；
- 本仓库 release 里有本次可用的 boot.img 与回滚镜像。

## 7. OTA 自托管（可选）

ROM 的 Updater 已改成优先读系统属性 `persist.infinity.ota.url`：

```bash
adb shell setprop persist.infinity.ota.url "https://example.com/zorn.json"
```

JSON 格式：

```json
{"response":[{"filename":"xxx.zip","download":"https://.../xxx.zip",
  "timestamp":1764000000,"md5":"...","size":3400000000,"version":"4.2"}]}
```
