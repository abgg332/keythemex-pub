ARCHS = arm64 arm64e
TARGET = iphone:clang:16.5:14.0
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

SUBPROJECTS += tweak
SUBPROJECTS += prefbundle

include $(THEOS_MAKE_PATH)/aggregate.mk
