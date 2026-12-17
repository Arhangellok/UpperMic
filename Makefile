TARGET := iphone:clang:16.5:14.0
ARCHS := arm64
THEOS_PACKAGE_SCHEME := rootless
INSTALL_TARGET_PROCESSES := Preferences

include $(THEOS)/makefiles/common.mk

TWEAK_NAME := UpperMic
UpperMic_FILES := Tweak.xm
UpperMic_FRAMEWORKS := AVFoundation Foundation
UpperMic_CFLAGS := -fobjc-arc

BUNDLE_NAME := UpperMicPrefs
UpperMicPrefs_FILES := UMPRootListController.m
UpperMicPrefs_INSTALL_PATH := /Library/PreferenceBundles
UpperMicPrefs_FRAMEWORKS := UIKit
UpperMicPrefs_PRIVATE_FRAMEWORKS := Preferences
UpperMicPrefs_CFLAGS := -fobjc-arc
UpperMicPrefs_RESOURCE_FILES := Root.plist

include $(THEOS_MAKE_PATH)/tweak.mk
include $(THEOS_MAKE_PATH)/bundle.mk
