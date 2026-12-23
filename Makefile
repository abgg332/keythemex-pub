ARCHS = arm64 arm64e
TARGET = iphone:clang:16.5:14.0
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

SUBPROJECTS += tweak
SUBPROJECTS += prefbundle

include $(THEOS_MAKE_PATH)/aggregate.mk

# RootHide 包：原版是 roothide 原生构建（链接 libroothide / substrate 的 .jbroot 路径），
# 直接把原版完整二进制（含液态玻璃引擎 + 完整设置界面）移植进暂存目录，替换源码重编的简化版。
ifeq ($(THEOS_PACKAGE_SCHEME),roothide)
after-stage::
	@echo "==> 移植原版完整 tweak dylib 与 KeyThemeXPrefs.bundle"
	@mkdir -p "$(THEOS_STAGING_DIR)/Library/MobileSubstrate/DynamicLibraries"
	@mkdir -p "$(THEOS_STAGING_DIR)/Library/PreferenceBundles"
	@rm -rf "$(THEOS_STAGING_DIR)/Library/PreferenceBundles/KeyThemeXPrefs.bundle"
	@cp -R "$(THEOS_PROJECT_DIR)/prebuilt/KeyThemeXPrefs.bundle" "$(THEOS_STAGING_DIR)/Library/PreferenceBundles/"
	@cp "$(THEOS_PROJECT_DIR)/prebuilt/KeyThemeX.dylib" "$(THEOS_STAGING_DIR)/Library/MobileSubstrate/DynamicLibraries/KeyThemeX.dylib"
	@cp "$(THEOS_PROJECT_DIR)/prebuilt/KeyThemeX.plist" "$(THEOS_STAGING_DIR)/Library/MobileSubstrate/DynamicLibraries/KeyThemeX.plist"
	@chmod 755 "$(THEOS_STAGING_DIR)/Library/MobileSubstrate/DynamicLibraries/KeyThemeX.dylib" "$(THEOS_STAGING_DIR)/Library/PreferenceBundles/KeyThemeXPrefs.bundle/KeyThemeXPrefs"
	@chmod 644 "$(THEOS_STAGING_DIR)/Library/MobileSubstrate/DynamicLibraries/KeyThemeX.plist"
	@chmod 644 "$(THEOS_STAGING_DIR)/Library/PreferenceBundles/KeyThemeXPrefs.bundle/"*.plist "$(THEOS_STAGING_DIR)/Library/PreferenceBundles/KeyThemeXPrefs.bundle/"*.png
endif
