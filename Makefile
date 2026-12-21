TARGET := iphone:clang:latest:14.0
ARCHS = arm64
include $(THEOS)/makefiles/common.mk

TWEAK_NAME = PremiumLogo
PremiumLogo_FILES = Tweak.x
PremiumLogo_CFLAGS = -fobjc-arc -I../YouTubeHeader

include $(THEOS_MAKE_PATH)/tweak.mk
