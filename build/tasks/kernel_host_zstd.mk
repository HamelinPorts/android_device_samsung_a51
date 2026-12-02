#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Image.zinflate compresses the kernel payload with the host zstd
# (arch/arm64/boot/zinflate/build.sh resolves it under the host out dir).
# The build PATH sandbox rejects any other zstd, so the kernel must be
# ordered after the host zstd module is installed. Loaded after
# vendor/lineage/build/tasks/kernel.mk, which defines the kernel target.
ifeq ($(TARGET_DEVICE),a51)
ifeq ($(BOARD_KERNEL_IMAGE_NAME),Image.zinflate)
ifneq ($(TARGET_PREBUILT_INT_KERNEL),)
$(TARGET_PREBUILT_INT_KERNEL): $(HOST_OUT_EXECUTABLES)/zstd
endif
endif
endif
