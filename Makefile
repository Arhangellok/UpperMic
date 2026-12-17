TARGET := iphone:clang:16.5:14.0
ARCHS := arm64
THEOS_PACKAGE_SCHEME := rootless
INSTALL_TARGET_PROCESSES := SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME := UpperMic
UpperMic_FILES := Tweak.xm
UpperMic_FRAMEWORKS := AVFoundation Foundation
UpperMic_CFLAGS := -fobjc-arc

include $(THEOS_MAKE_PATH)/tweak.mk
