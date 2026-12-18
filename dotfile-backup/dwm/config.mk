# dwm version
VERSION = 6.8

# Customize below to fit your system

# paths
INSTALL_HOME := $(if $(SUDO_USER),$(shell getent passwd $(SUDO_USER) | cut -d: -f6),$(HOME))
PREFIX ?= $(INSTALL_HOME)/.local
MANPREFIX = ${PREFIX}/share/man

PKG_CONFIG ?= pkg-config

# Xinerama, comment if you don't want it
XINERAMAFLAGS = -DXINERAMA

# includes and libs (resolved via pkg-config for NixOS compatibility)
INCS = $(shell ${PKG_CONFIG} --cflags x11 xinerama fontconfig xft freetype2)
LIBS = $(shell ${PKG_CONFIG} --libs x11 xinerama fontconfig xft)

# flags
CPPFLAGS = -D_DEFAULT_SOURCE -D_BSD_SOURCE -D_XOPEN_SOURCE=700L -DVERSION=\"${VERSION}\" ${XINERAMAFLAGS}
#CFLAGS   = -g -std=c99 -pedantic -Wall -O0 ${INCS} ${CPPFLAGS}
CFLAGS   = -std=c99 -pedantic -Wall -Wno-deprecated-declarations -Os ${INCS} ${CPPFLAGS}
LDFLAGS  = ${LIBS}

# Solaris
#CFLAGS = -fast ${INCS} -DVERSION=\"${VERSION}\"
#LDFLAGS = ${LIBS}

# compiler and linker
CC = cc
