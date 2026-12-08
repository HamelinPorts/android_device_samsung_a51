#
# Copyright (C) 2023 The LineageOS Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

DEVICE_PATH := device/samsung/a51

# Inherit common device configuration
$(call inherit-product, device/samsung/universal9611-common/common.mk)
# Inherit A51 blobs
$(call inherit-product, vendor/samsung/a51/a51-vendor.mk)

DEVICE_PACKAGE_OVERLAYS += $(DEVICE_PATH)/overlay

# Wi-Fi resources for the A51 only, on top of the common WifiOverlay
PRODUCT_PACKAGES += \
    WifiOverlayA51

# Screen H/W
TARGET_SCREEN_HEIGHT := 2400
TARGET_SCREEN_WIDTH := 1080

# Dynamic Partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Init.rc
PRODUCT_PACKAGES += \
    fingerprint_common.rc \
    init.a51.boot_confirm.rc \
    init.wlbt_auto_recovery.rc

# Device-node permissions that must not leak to the other universal9611
# devices. /system/etc/ueventd.rc imports this after /vendor/etc/ueventd.rc.
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/init/ueventd.rc:$(TARGET_COPY_OUT_ODM)/etc/ueventd.rc

# Recovery keeps panics in recovery (an OTA install resumes from the BCB). Its
# init parses /system/etc/init in the recovery ramdisk, so no import is needed.
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/init/init.recovery.a51.rc:$(TARGET_COPY_OUT_RECOVERY)/root/system/etc/init/init.recovery.a51.rc

# Fingerprint
PRODUCT_PACKAGES += \
    android.hardware.biometrics.fingerprint-service.a51 \
    sensors.samsung

PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/sensors/hals.conf:$(TARGET_COPY_OUT_VENDOR)/etc/sensors/hals.conf

# Face unlock. The feature flag gates SystemServer's FaceService startup; the
# HAL itself is a vendor blob declared by its own VINTF fragment.
#
# No config_biometric_sensors overlay: AuthService feeds that array to
# addHidlConfigs(), which mints a second, HIDL "defaultHIDL" provider next to
# the real AIDL one and flips resetLockoutRequiresChallenge, and
# FaceService.filterAvailableHalInstances() then picks between the two by
# HashMap iteration order. The AIDL sensor reports its own strength from
# getSensorProps() instead, and this HAL reports SensorStrength.WEAK.
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.biometrics.face.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.biometrics.face.xml

# Interposes AHandler for libFaceService.so, which was built against a shorter
# AHandler and keeps its own members where that class now holds mLock. Both the
# face service binary and the library name this library in place of
# libstagefright_foundation.so; see extract-files.py for why both are needed.
PRODUCT_PACKAGES += \
    libsecfr_ahandler_compat

# Audio configs
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/audio/mixer_gains.xml:$(TARGET_COPY_OUT_VENDOR)/etc/mixer_gains.xml \
    $(DEVICE_PATH)/configs/audio/mixer_gains_ti.xml:$(TARGET_COPY_OUT_VENDOR)/etc/mixer_gains_ti.xml \
    $(DEVICE_PATH)/configs/audio/mixer_paths.xml:$(TARGET_COPY_OUT_VENDOR)/etc/mixer_paths.xml \
    $(DEVICE_PATH)/configs/audio/mixer_paths_ti.xml:$(TARGET_COPY_OUT_VENDOR)/etc/mixer_paths_ti.xml \
    $(DEVICE_PATH)/configs/audio/dax-default.xml:$(TARGET_COPY_OUT_VENDOR)/etc/dolby/dax-default.xml

# NFC
PRODUCT_PACKAGES += \
    init.nfc_sku.rc

PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/nfc/libnfc-nxp.conf:$(TARGET_COPY_OUT_VENDOR)/etc/libnfc-nxp.conf \
    $(DEVICE_PATH)/configs/nfc/libnfc-nxp_RF.conf:$(TARGET_COPY_OUT_VENDOR)/etc/nfc/libnfc-nxp_RF.conf \
    $(DEVICE_PATH)/configs/nfc/libnfc-nci.conf:$(TARGET_COPY_OUT_VENDOR)/etc/libnfc-nci.conf

PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.nfc.hce.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/sku_hce/android.hardware.nfc.hce.xml \
    frameworks/native/data/etc/android.hardware.nfc.hcef.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/sku_hce/android.hardware.nfc.hcef.xml \
    frameworks/native/data/etc/android.hardware.nfc.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/sku_hce/android.hardware.nfc.xml \
    frameworks/native/data/etc/android.hardware.nfc.ese.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/sku_hceese/android.hardware.nfc.ese.xml \
    frameworks/native/data/etc/android.hardware.nfc.hce.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/sku_hceese/android.hardware.nfc.hce.xml \
    frameworks/native/data/etc/android.hardware.nfc.hcef.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/sku_hceese/android.hardware.nfc.hcef.xml \
    frameworks/native/data/etc/android.hardware.nfc.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/sku_hceese/android.hardware.nfc.xml \
    frameworks/native/data/etc/android.hardware.nfc.hce.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/sku_hcesim/android.hardware.nfc.hce.xml \
    frameworks/native/data/etc/android.hardware.nfc.hcef.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/sku_hcesim/android.hardware.nfc.hcef.xml \
    frameworks/native/data/etc/android.hardware.nfc.uicc.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/sku_hcesim/android.hardware.nfc.uicc.xml \
    frameworks/native/data/etc/android.hardware.nfc.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/sku_hcesim/android.hardware.nfc.xml \
    frameworks/native/data/etc/android.hardware.nfc.ese.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/sku_hcesimese/android.hardware.nfc.ese.xml \
    frameworks/native/data/etc/android.hardware.nfc.hce.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/sku_hcesimese/android.hardware.nfc.hce.xml \
    frameworks/native/data/etc/android.hardware.nfc.hcef.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/sku_hcesimese/android.hardware.nfc.hcef.xml \
    frameworks/native/data/etc/android.hardware.nfc.uicc.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/sku_hcesimese/android.hardware.nfc.uicc.xml \
    frameworks/native/data/etc/android.hardware.nfc.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/sku_hcesimese/android.hardware.nfc.xml \
    frameworks/native/data/etc/com.nxp.mifare.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/sku_hceese/com.nxp.mifare.xml \
    frameworks/native/data/etc/com.nxp.mifare.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/sku_hcesimese/com.nxp.mifare.xml \
    frameworks/native/data/etc/com.nxp.mifare.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/sku_hcesim/com.nxp.mifare.xml \
    frameworks/native/data/etc/com.nxp.mifare.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/sku_hce/com.nxp.mifare.xml

# IMS — HamelinPortsImsService (carrier-agnostic core) + IRadioIms shim
# (vendor RIL lacks IRadioIms on this device) + per-device Samsung-Shannon
# modem bridge for IMS-state notification to the EPC.
$(call inherit-product, packages/apps/HamelinPortsImsService/hamelinports-ims.mk)
$(call inherit-product, packages/apps/HamelinPortsImsService/radio-ims-shim/hamelinports-ims-shim.mk)
$(call inherit-product, device/samsung/a51/SamsungImsModemBridge/samsung-ims-bridge.mk)

# Quick-settings tile that surfaces VoLTE / Wi-Fi Calling / VoNR /
# CS-only state. AOSP/Lineage SystemUI ships no IMS status-bar icon
# on this branch; the tile gives users a glanceable indicator.
PRODUCT_PACKAGES += \
    HamelinPortsImsStatus

# Samsung native daemon: hosts the ISehRadioChannel/imsd vendor binder that
# SamsungImsModemBridge talks to.
PRODUCT_PACKAGES += imsd

# Crash routing. Family builds restart into Android after a kernel panic or
# hang; the panic is read from pstore on that boot. A debug build with
#   A51_CRASH_TO_RECOVERY=true mka ...
# sends crashes to recovery instead: BoardConfig.mk adds the kernel fragment,
# and panic_to_recovery (an init-triggered helper that reboots to recovery
# when sys.boot.reason starts with kernel_panic) catches the panics that
# still reach Android.
ifeq ($(A51_CRASH_TO_RECOVERY),true)
PRODUCT_PACKAGES += panic_to_recovery
endif

# Force VoLTE/VT/WFC platform availability flags on. The A14 AIDL RIL on this
# device under-reports LteVopsSupportInfo.mVopsSupport=NOT_SUPPORTED on cells
# where VoLTE actually works, which gates ImsManager.isVolteEnabledByPlatform().
# These overrides bypass that check; the companion frameworks/opt/telephony
# patch keeps NET_CAPABILITY_MMTEL on the data network.
PRODUCT_SYSTEM_PROPERTIES += persist.dbg.volte_avail_ovr=1
PRODUCT_SYSTEM_PROPERTIES += persist.dbg.vt_avail_ovr=1
PRODUCT_SYSTEM_PROPERTIES += persist.dbg.wfc_avail_ovr=1

# Wi-Fi calling: IKE dead peer detection every 600 s instead of the IMS app's
# 300 s. The WLBT firmware sends the NAT-T keepalives, so DPD only checks
# that the ePDG is alive; a silently lost ePDG is noticed after up to 10 min.
# Read by HamelinPortsImsService; takes effect at the next tunnel bring-up.
# System build.prop: the properties below have a platform label, which
# vendor_init may not set from vendor.prop.
PRODUCT_SYSTEM_PROPERTIES += persist.lineage.ims.dpd.sec=600

# Wi-Fi calling: when the IWLAN data path fails while the tunnel looks up
# (e.g. the home router reconnecting its WAN), report it so QNS moves IMS
# to LTE for 30 min, longer than such an outage. Read once per boot.
PRODUCT_SYSTEM_PROPERTIES += persist.lineage.ims.iwlan_fallback.sec=1800

# Push the IMS carrier-config override again once the SIM is loaded, so
# Telephony saves it and QNS finds the fallback rules at its first load.
PRODUCT_SYSTEM_PROPERTIES += persist.lineage.ims.cc_repush=1

# MO SMS over IMS: an RP-ERROR whose cause the carrier lists for fallback
# (e.g. 10 "call barred", seen on LTE) makes the framework resend over CS.
PRODUCT_SYSTEM_PROPERTIES += persist.lineage.ims.sms_rp_fallback=1

# GWP-ASan heap-corruptor hunt on system_server (task #41, transient diagnostic).
# A DebugStore abort in free() is a canary for an external heap overflow in
# system_server's address space; arming GWP-ASan traps the overflow at write
# time (alloc + fault stacks name the real writer). Enabled by default while the
# hunt is active; disable per-build with
#   A51_GWP_ASAN_SYSTEM_SERVER=false mka ...
# or by flipping the default below. sample_rate=1000 is daily-driver-safe;
# lower it (toward 1) for more coverage at higher cost. Remove when resolved.
A51_GWP_ASAN_SYSTEM_SERVER ?= true
ifeq ($(A51_GWP_ASAN_SYSTEM_SERVER),true)
PRODUCT_SYSTEM_PROPERTIES += \
    libc.debug.gwp_asan.process_sampling.system_server=1 \
    libc.debug.gwp_asan.sample_rate.system_server=1000 \
    libc.debug.gwp_asan.max_allocs.system_server=8000
endif

# GWP-ASan targeted at surfaceflinger (task #106 writer-catch, L1b). Rides the
# same system flash as the I2 SF debug patch to lottery-catch a <=4KB heap
# victim (occ-1 class) with alloc+free stacks. These MUST land in the SYSTEM
# build.prop: the gwp_asan_prop SELinux context is system-writable only, so a
# vendor placement is silently dropped by vendor_init (project_a51_ota_sideload_
# blocked.md). Keys verified against bionic gwp_asan_wrappers.cpp: the targeted
# 'persist.libc.debug.gwp_asan.<opt>.<basename>' form is precedence slot [1] and
# the program basename is 'surfaceflinger'. process_sampling=1 => SF always
# armed (powerof2 ok); sample_rate=250 => 1/250 allocations guarded; max_allocs=
# 1024 guarded-pool slots. Disable per-build with A51_GWP_ASAN_SURFACEFLINGER=
# false. Remove when #106 is resolved.
A51_GWP_ASAN_SURFACEFLINGER ?= true
ifeq ($(A51_GWP_ASAN_SURFACEFLINGER),true)
PRODUCT_SYSTEM_PROPERTIES += \
    persist.libc.debug.gwp_asan.process_sampling.surfaceflinger=1 \
    persist.libc.debug.gwp_asan.sample_rate.surfaceflinger=250 \
    persist.libc.debug.gwp_asan.max_allocs.surfaceflinger=1024
endif

# Internal beta: the build host reaches a freshly wiped phone over adb with
# no tap on the phone. Set to false before a51 builds are published. Never
# applies to user builds. Authorisation stays on (ro.adb.secure=1); only the
# host key below is trusted.
#  - The key goes to /product for the system. Recovery never mounts /product,
#    so its ramdisk carries its own copy behind the /adb_keys symlink.
#  - persist.sys.usb.config=adb turns USB debugging on. A choice saved in
#    /data overrides it until the next wipe.
#  - service.adb.root=1 starts adbd as root. "Rooted debugging" is stored in
#    /data and is off after a wipe, so `adb root` alone would be refused.
A51_INTERNAL_ADB ?= true
ifeq ($(A51_INTERNAL_ADB),true)
ifneq ($(TARGET_BUILD_VARIANT),user)
PRODUCT_ADB_KEYS := $(DEVICE_PATH)/configs/adb/adb_keys
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/adb/adb_keys:$(TARGET_COPY_OUT_RECOVERY)/root/product/etc/security/adb_keys
PRODUCT_SYSTEM_PROPERTIES += \
    persist.sys.usb.config=adb \
    service.adb.root=1
endif
endif
