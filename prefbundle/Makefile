include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = KeyThemeXPrefs

KeyThemeXPrefs_FILES = KTMRootListController.m
KeyThemeXPrefs_INSTALL_PATH = /Library/PreferenceBundles/KeyThemeXPrefs.bundle
KeyThemeXPrefs_FRAMEWORKS = UIKit
KeyThemeXPrefs_PRIVATE_FRAMEWORKS = Preferences
KeyThemeXPrefs_CFLAGS = -fobjc-arc -Wno-error

include $(THEOS_MAKE_PATH)/bundle.mk

internal-stage::
	$(ECHO_NOTICE) Creating preference plist directory...
	$(MKDIR) $(THEOS_STAGING_DIR)/Library/PreferenceLoader/Preferences
	$(CP) Root.plist $(THEOS_STAGING_DIR)/Library/PreferenceLoader/Preferences/KeyThemeXPrefs.plist
