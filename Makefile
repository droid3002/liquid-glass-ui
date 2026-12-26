# Theos makefile for Liquid Glass UI — a fullscreen iOS 26–style liquid glass
# alternative UI for jailbroken iOS. Builds an application packaged as a .deb.

ARCHS = arm64 arm64e
TARGET = iphone:clang:latest:15.0
THEOS_PACKAGE_VERSION = 1.0.0-1

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = LiquidGlass

LiquidGlass_FILES = \
	main.m \
	AppDelegate.m \
	LiquidGlassViewController.m \
	GlassPanelView.m \
	AppTileView.m \
	BlobView.m

LiquidGlass_FRAMEWORKS = UIKit CoreGraphics QuartzCore
LiquidGlass_INSTALL_PATH = /Applications

include $(THEOS_MAKE_PATH)/application.mk
