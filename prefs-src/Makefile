ARCHS = arm64e
TARGET = iphone:clang:16.5:14.0

include $(THEOS)/makefiles/common.mk

# 主二进制命名为 KeyThemeXPrefsUI：
# 原版二进制（bundle 内改名 KeyThemeXPrefsCore）的 LC_ID_DYLIB 是
# /Library/PreferenceBundles/KeyThemeXPrefs.bundle/KeyThemeXPrefs，
# 主二进制若同名同 ID，dlopen 原版时 dyld 会当成已加载的同一个镜像，原版类注册不进来。
BUNDLE_NAME = KeyThemeXPrefsUI
KeyThemeXPrefsUI_FILES = KTMHomeController.m
KeyThemeXPrefsUI_INSTALL_PATH = /Library/PreferenceBundles
KeyThemeXPrefsUI_FRAMEWORKS = UIKit
KeyThemeXPrefsUI_PRIVATE_FRAMEWORKS = Preferences
KeyThemeXPrefsUI_CFLAGS = -fobjc-arc -Wno-error
KeyThemeXPrefsUI_LDFLAGS = -Wl,-install_name,/Library/PreferenceBundles/KeyThemeXPrefs.bundle/KeyThemeXPrefsUI

include $(THEOS_MAKE_PATH)/bundle.mk
