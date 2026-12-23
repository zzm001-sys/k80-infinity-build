# Dolby Atmos 构建接入（4.3 起，已入树）

目标：把 crdroid `android_hardware_dolby` 的 Dolby 栈真正编进 4.3 的 vendor/odm 镜像（不再依赖离线改镜像）。

## 1. 需要替换的 vendor blobs（`vendor/xiaomi/sm8650-common/proprietary/vendor/`）

源目录：`/home/zzm/下载/cdx-dolby/proprietary/vendor/`（crdroid 仓库）。

覆盖以下 13 个文件：

```
lib64/libdeccfg.so
lib64/libcodec2_soft_ddpdec.so
lib64/libcodec2_soft_ac4dec.so
lib64/libcodec2_store_dolby.so
lib64/libspatializerparamstorage.so
lib64/libdapparamstorage.so
lib64/libdlbdsservice.so
lib64/libdlbpreg.so
lib64/vendor.dolby.hardware.dms@2.0.so
lib64/vendor.dolby.hardware.dms@2.0-impl.so
lib64/soundfx/libdlbvol.so
bin/hw/vendor.dolby.hardware.dms@2.0-service
bin/hw/vendor.dolby.media.c2@1.0-service
etc/dolby/dax-default.xml
```

```bash
R=/home/zzm/下载/cdx-dolby/proprietary/vendor
V=vendor/xiaomi/sm8650-common/proprietary/vendor
for f in lib64/libdeccfg.so lib64/libcodec2_soft_ddpdec.so lib64/libcodec2_soft_ac4dec.so \
         lib64/libcodec2_store_dolby.so lib64/libspatializerparamstorage.so \
         lib64/libdapparamstorage.so lib64/libdlbdsservice.so lib64/libdlbpreg.so \
         "lib64/vendor.dolby.hardware.dms@2.0.so" "lib64/vendor.dolby.hardware.dms@2.0-impl.so" \
         lib64/soundfx/libdlbvol.so \
         "bin/hw/vendor.dolby.hardware.dms@2.0-service" "bin/hw/vendor.dolby.media.c2@1.0-service"; do
  cp -a $R/"$f" $V/"$f"
done
cp -a /home/zzm/下载/cdx-dolby/configs/dax/dax-default.xml $V/etc/dolby/dax-default.xml
```

注意：这些文件在 vendor 树里是 **soong prebuilt 模块**（Android.bp），不要用 PRODUCT_COPY_FILES 覆盖，要直接改源文件；`git status` 里一大堆 modified 是 git-lfs 指针 vs 实体，正常。

## 2. Android.bp 的改动（`vendor/xiaomi/sm8650-common/Android.bp`，见 `docs/vendor-androidbp.diff`）

1. 新增模块 `libcodec2_soft_dolby`（`cc_prebuilt_library_shared`，srcs = `proprietary/vendor/lib64/libcodec2_soft_dolby.so`，shared_libs 按 readelf NEEDED 填）；
2. `libcodec2_soft_ddpdec`、`libcodec2_soft_ac4dec` 的 shared_libs 各加 `libcodec2_soft_dolby`；
3. `vendor.dolby.hardware.dms@2.0-service` 的 shared_libs 加 `libstagefright_foundation-v33`；
4. 旧 Xiaomi DAP 库 `libhwdap`、`libswgamedap`、`libswspatializer`、`libswspatializer_ext`、`libswvqe` 加 `check_elf_files: false`（它们按旧 ABI 的 `libdapparamstorage` 链接，符号对不上；新配置 `/vendor/etc/audio_effects.xml` 不加载它们）。

## 3. device 树新增（本仓库 `device-tree/zorn/dolby/`）

vendor 树里原本没有的 3 个文件 + odm 的 audio_effects：

```
dolby/vendor/lib64/soundfx/libswdap.so
dolby/vendor/etc/audio_effects.xml
dolby/odm/etc/audio_effects.xml
```

`device.mk` 里：

```make
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/dolby/vendor/lib64/soundfx/libswdap.so:$(TARGET_COPY_OUT_VENDOR)/lib64/soundfx/libswdap.so \
    $(LOCAL_PATH)/dolby/vendor/etc/audio_effects.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_effects.xml \
    $(LOCAL_PATH)/dolby/odm/etc/audio_effects.xml:$(TARGET_COPY_OUT_ODM)/etc/audio_effects.xml
PRODUCT_PACKAGES += libcodec2_soft_dolby
```

（`libcodec2_soft_dolby.so` 本身放在 vendor 树里，走上面的 Android.bp 模块安装，不要用 COPY_FILES。）

## 4. 验证

刷完后：
```bash
adb shell "dumpsys media.audio_flinger | grep -A3 'Effect ID'"   # 应见 Effect ID 11
adb shell "ps -A | grep dolby"                                    # dms 服务、c2 服务都在
```
4.3 实测结果：Effect ID 11 注册成功、Dolby Atmos UI 正常（Use Dolby Atmos On / Game 档）。

## 5. 注意事项

- `/vendor/etc/audio/sku_pineapple/audio_effects.xml` 里仍引用旧 libswgamedap/libhwdap 等，但实际生效的是 `/vendor/etc/audio_effects.xml`（dap_sw→libswdap），旧那份不加载；
- `/vendor` 分区空间很紧，改镜像/复制大文件前先看 free blocks；
- 如果以后上游 4.4+ 又改了 vendor 的 Dolby 模块，按 `docs/vendor-androidbp.diff` 的方式重打一遍。
