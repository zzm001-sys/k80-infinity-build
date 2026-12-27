#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# API
PRODUCT_SHIPPING_API_LEVEL := 35

# Camera
$(call inherit-product-if-exists, device/xiaomi/zorn-miuicamera/device.mk)

# Display
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/displayconfig/display_id_4630946540531149187.xml:$(TARGET_COPY_OUT_VENDOR)/etc/displayconfig/display_id_4630946540531149187.xml

# HIDL
PRODUCT_HIDL_ENABLED := true

PRODUCT_PACKAGES += \
    android.hidl.allocator@1.0-service \
    hwservicemanager

# Init
PRODUCT_PACKAGES += \
    init.zorn.rc

# Keymint
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/hal_uuid_map.xml:$(TARGET_COPY_OUT_VENDOR)/etc/hal_uuid_map_zorn.xml

PRODUCT_PACKAGES += \
    android.hardware.security.keymint3-service.strongbox.nxp

PRODUCT_SOONG_NAMESPACES += \
    hardware/nxp/keymint/generic

# Overlays
PRODUCT_PACKAGES += \
    ApertureOverlayZorn \
    FrameworkOverlayZorn \
    NfcOverlayZorn \
    SettingsOverlayZorn \
    SettingsProviderOverlayZornPOCO \
    SettingsProviderOverlayZornRedmi \
    SystemUIOverlayZorn \
    WifiOverlayZorn \
    WifiOverlayZornPOCO \
    WifiOverlayZornRedmi

# SKU
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/properties/odm_CN.prop:$(TARGET_COPY_OUT_ODM)/etc/odm_CN.prop \
    $(LOCAL_PATH)/properties/odm_GL.prop:$(TARGET_COPY_OUT_ODM)/etc/odm_GL.prop

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH)

# Inherit from the common OEM chipset makefile.
$(call inherit-product, device/xiaomi/sm8650-common/common.mk)

# Vibrator
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/vibrator/primitive_effect_0.bin:$(TARGET_COPY_OUT_VENDOR)/etc/vibrator/primitive_effect_0.bin \
    vendor/qcom/opensource/vibrator/excluded-input-devices.xml:$(TARGET_COPY_OUT_VENDOR)/etc/excluded-input-devices.xml

$(call soong_config_set,qti_vibrator,effect_lib,libqtivibratoreffect.xiaomi)
$(call soong_config_set_bool,qti_vibrator,use_effect_stream,true)

# Inherit from the proprietary files makefile.
$(call inherit-product, vendor/xiaomi/zorn/zorn-vendor.mk)

# Dolby Atmos (crdroid android_hardware_dolby stack)
# 注：已存在的 Dolby 库/服务/dax-default.xml 已在 vendor/xiaomi/sm8650-common 的 blobs 里替换为 crdroid 版本；
# 这里补的是原来不存在的文件 + odm 的 audio_effects.xml
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/dolby/vendor/lib64/soundfx/libswdap.so:$(TARGET_COPY_OUT_VENDOR)/lib64/soundfx/libswdap.so \
    $(LOCAL_PATH)/dolby/vendor/etc/audio_effects.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_effects.xml \
    $(LOCAL_PATH)/dolby/odm/etc/audio_effects.xml:$(TARGET_COPY_OUT_ODM)/etc/audio_effects.xml

# libcodec2_soft_dolby 由 vendor/xiaomi/sm8650-common/Android.bp 的 prebuilt 模块安装
PRODUCT_PACKAGES += libcodec2_soft_dolby

# VINTF: micharge HAL compatibility matrix fragment
DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE += device/xiaomi/zorn/vintf_compatibility_matrix_micharge.xml
