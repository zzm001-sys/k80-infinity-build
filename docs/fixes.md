# 已修问题记录（每条：现象 → 根因 → 做法）

## 1. 熄屏后再也唤不亮（冷启动正常）
- **现象**：开机正常，一熄屏再点亮则黑屏，adb 正常，screencap 有画面。
- **根因**：`dsi-panel-o11-42-02-0a-dsc-cmd.dtsi` 里窗口初始化最后的 `05 00 00 00 00 00 02 29 00`（DCS 0x29 Display On）被注释掉，冷启动靠 bootloader 点亮所以看不出来。
- **做法**：取消注释（3 处）→ `m dtboimage` → 刷 dtbo。

## 2. 外放/麦克风无声
- **现象**：audio HAL 正常运行，但扬声器无声。
- **根因**：smartpa（SIA9187）需要 `/odm/firmware/sipa.bin`，自编 odm 里缺该文件，`sia91xx_smartpa_start` 反复 -6。
- **做法**：把官方 `sipa.bin` 放进 `vendor/xiaomi/zorn/proprietary/odm/firmware/`，在 `zorn-vendor.mk` 加 `PRODUCT_COPY_FILES`，重编 odm。

## 3. SystemUI 卡在"手机正在启动"（FallbackHome）
- **根因**：`pm disable-user com.android.systemui` 在 `package-restrictions.xml` 留下 DISABLED_USER，enable 也改不回来。
- **做法**：root 删除 `/data/system/users/0/package-restrictions.xml` 与 `.reservecopy`，重启。**以后不要禁用 SystemUI**。

## 4. QS 里 Wi-Fi/移动数据拆成两个磁贴
- **做法**：`device_config put systemui qs_split_internet_tile_rw false`（要重启 SystemUI）；默认值需改源码。

## 5. 小米私有 HAL（micharge）不自启
- **根因**：缺 sepolicy（init 报 no domain transition），且 VINTF 声明未进 FCM 导致 `check_vintf_all` 失败。
- **做法**：补 `sepolicy/vendor/hal_micharge_default.te` + `file_contexts` + `service_contexts`；把 micharge 的 vintf manifest 清成空壳（HAL 仍由 init 拉起，只是不声明 VINTF）；重编 vendor + odm（运行策略在 odm 的 precompiled_sepolicy）。

## 6. 连上 Wi-Fi 却提示"无法连接互联网"
- **根因**：AOSP 默认用 `connectivitycheck.gstatic.com/generate_204` 验证，国内不通。
- **做法**（运行时）：`settings put global captive_portal_http_url http://connect.rom.miui.com/generate_204`，https 用 `https://connectivitycheck.platform.hicloud.com/generate_204`，再 `svc wifi disable/enable`。长期做法是改 ROM 默认值。

## 7. Dolby Atmos UI
- 官方 A17 的 Dolby 是纯 vendor 实现（IDms HIDL + DAX 引擎），**不支持 AudioEffect 控制**；`ec7178ec` 是 A17 的 `EFFECT_TYPE_NULL` 常量，不是 Dolby UUID（DAP 是 `9d4921da`）。
- 做法：整套替换成 crdroid `android_hardware_dolby` 的库（libdapparamstorage / libdlbdsservice / libdlbpreg / dms.so / dms-impl / service / libswdap / libdlbvol / libdeccfg / libcodec2_soft_* / libspatializerparamstorage），删 `libswgamedap.so` 腾空间，写 `/vendor/etc/audio_effects.xml`（`dap_sw` → `libswdap.so`，uuid `9d4921da`），用 `debugfs ea_set` 补 SELinux xattr。
- 注意：**必须整套换**，只换单个库会因 `DapParamStore::getDeviceParamCache` 的 ABI 不匹配导致 libdeccfg/codec2 崩溃循环。

## 8. 内核三个坑（详见 kernel/patches）
- **卡第一屏**：开了 SYSVIPC 让 `task_struct` 变大 → 厂商 vendor 模块偏移错位。做法：把 sysvsem/sysvshm 塞进空 ANDROID_KABI 槽。
- **闪屏**：6.1.176 新增 `drm_atomic_check_valid_clones()`，厂商 msm_drm 没填 `possible_clones` → atomic commit EINVAL。做法：停用该校验。
- **WiFi 坏**：DT 的 `qcom,pcie` 节点缺 `device_type`，被 `of/address.c` 按 default-flags 解析成未知资源 → BAR 分配失败、cnss 读 ID 0xffff。做法：让 `of_node_is_pcie` 也匹配名字含 pcie 的节点。

## 9. 属性超长（待办）
- `ro.build.fingerprint` 95 字节 > Android 属性上限 92，`__system_property_get()` 读空，部分 SDK（如支付宝）会静默失败。
- 做法：缩短 `ro.build.version.incremental`（去掉 `.QCPEGL.S` 之类后缀），并把 description/id/flavor 与官方 OS4 对齐。
