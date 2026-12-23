ARCHS = arm64 arm64e
TARGET = iphone:clang:16.5:14.0

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = KeyThemeXPrefs
KeyThemeXPrefs_FILES = KTMHomeController.m
KeyThemeXPrefs_INSTALL_PATH = /Library/PreferenceBundles
KeyThemeXPrefs_FRAMEWORKS = UIKit
KeyThemeXPrefs_PRIVATE_FRAMEWORKS = Preferences
KeyThemeXPrefs_CFLAGS = -fobjc-arc -Wno-error

include $(THEOS_MAKE_PATH)/bundle.mk
