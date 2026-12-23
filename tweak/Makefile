include $(THEOS)/makefiles/common.mk

TWEAK_NAME = KeyThemeX

KeyThemeX_FILES = Tweak.xm \
                  KTMSurfacePayload.m \
                  KTMSpeechBridgeView.m \
                  KTMStickerOverlayView.m \
                  KTMLiquidGlassView.m

KeyThemeX_CFLAGS = -fobjc-arc -Wno-error -Wno-deprecated-declarations
KeyThemeX_LDFLAGS = -lsubstrate
KeyThemeX_FRAMEWORKS = UIKit CoreGraphics QuartzCore

include $(THEOS_MAKE_PATH)/tweak.mk

after-install::
	install.exec "killall -9 SpringBoard"

ifeq ($(THEOS_PACKAGE_SCHEME),roothide)
KeyThemeX_LDFLAGS += -lroothide
endif
