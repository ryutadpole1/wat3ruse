TARGET = iphone:clang:latest:8.0
INSTALL_TARGET_PROCESSES = Reddit

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = wat3ruse

wat3ruse_FILES = Tweak.x
wat3ruse_CFLAGS = -fobjc-arc
wat3ruse_FRAMEWORKS = Foundation

include $(THEOS_MAKE_PATH)/tweak.mk
