# fileicon - Manage custom file and folder icons on macOS

CC = clang
CFLAGS = -Wall -Wextra -O2 -fobjc-arc -I src
FRAMEWORKS = -framework AppKit -framework Foundation
TARGET = fileicon
SRCDIR = src
SRCS = $(SRCDIR)/main.m $(SRCDIR)/icon.m $(SRCDIR)/target.m $(SRCDIR)/xattr.m

PREFIX ?= /usr/local

.PHONY: all clean install uninstall

all: $(TARGET)

$(TARGET): $(SRCS)
	$(CC) $(CFLAGS) $(FRAMEWORKS) -o $@ $(SRCS)

clean:
	rm -f $(TARGET)

install: $(TARGET)
	install -d $(PREFIX)/bin
	install -m 755 $(TARGET) $(PREFIX)/bin/

uninstall:
	rm -f $(PREFIX)/bin/$(TARGET)
