# st version
VERSION = 0.9.3

# Customize below to fit your system

# paths
PREFIX ?= $(HOME)/.local
MANPREFIX = $(PREFIX)/share/man

PKG_CONFIG ?= pkg-config

# includes and libs (resolved via pkg-config for NixOS compatibility)
INCS = `$(PKG_CONFIG) --cflags x11 xft fontconfig freetype2`
LIBS = -lm -lrt -lutil `$(PKG_CONFIG) --libs x11 xft fontconfig freetype2`

# flags
STCPPFLAGS = -DVERSION=\"$(VERSION)\" -D_XOPEN_SOURCE=600
STCFLAGS = $(INCS) $(STCPPFLAGS) $(CPPFLAGS) $(CFLAGS)
STLDFLAGS = $(LIBS) $(LDFLAGS)

# OpenBSD:
#CPPFLAGS = -DVERSION=\"$(VERSION)\" -D_XOPEN_SOURCE=600 -D_BSD_SOURCE
#LIBS = -L$(X11LIB) -lm -lX11 -lutil -lXft \
#       `$(PKG_CONFIG) --libs fontconfig` \
#       `$(PKG_CONFIG) --libs freetype2`
#MANPREFIX = ${PREFIX}/man

# compiler and linker
# CC = c99
