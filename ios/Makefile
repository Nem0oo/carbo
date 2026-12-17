TARGET := iphone:clang:16.5:16.0
ARCHS = arm64

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = Carbo

# La page (interface et calculs) est celle de l'appli Android.
PAGE = ../app/src/main/assets/index.html

Carbo_FILES = $(wildcard Sources/Carbo/*.swift) $(wildcard Sources/CarboCore/*.swift)
Carbo_FRAMEWORKS = UIKit SwiftUI WebKit UserNotifications
Carbo_RESOURCE_FILES = $(PAGE)
Carbo_SWIFT_VERSION = 5

include $(THEOS_MAKE_PATH)/application.mk

before-all::
	@test -f $(PAGE) || { echo "Page introuvable : $(PAGE)" >&2; exit 1; }
