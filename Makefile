ARCHS = arm64 arm64e
TARGET = iphone:clang:16.5:14.0
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

SUBPROJECTS += tweak
SUBPROJECTS += prefbundle

include $(THEOS_MAKE_PATH)/aggregate.mk

# RootHide 包由 .github/workflows/build.yml 在 CI 上组装：
# prefs-src 用 RootHide Theos 编译 arm64e 设置 bundle，原版 tweak dylib 与
# 原版设置内核（KeyThemeXPrefsCore）从 prebuilt/ 直接移植。

