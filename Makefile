PACKAGE  = ricoh-sp200series
VERSION  = 1.1.0
ARCH     = amd64

# Installation prefixes (overridable for DESTDIR-based packaging)
DESTDIR       ?=
PREFIX        ?= /usr
CUPS_FILTERDIR = $(DESTDIR)$(PREFIX)/lib/cups/filter
CUPS_MODELDIR  = $(DESTDIR)$(PREFIX)/share/cups/model/ricoh
SANE_BACKENDDIR= $(DESTDIR)$(PREFIX)/lib/x86_64-linux-gnu/sane
SANE_CONFDIR   = $(DESTDIR)/etc/sane.d
SANE_DATADIR   = $(DESTDIR)$(PREFIX)/local/share/sane/ricoh
RICOH_LIBDIR   = $(DESTDIR)$(PREFIX)/lib/ricoh_px
OPTDIR         = $(DESTDIR)/opt/ricoh-sp200series
UDEVDIR        = $(DESTDIR)/etc/udev/rules.d
DESKTOPDIR     = $(DESTDIR)$(PREFIX)/share/applications
ICONDIR        = $(DESTDIR)$(PREFIX)/share/icons/hicolor

.PHONY: all install install-cups install-sane install-som install-udev install-desktop uninstall deb clean

all:
	@echo "Ricoh SP 200 series — unified Linux driver package"
	@echo ""
	@echo "Targets:"
	@echo "  make install   — install everything (run as root)"
	@echo "  make uninstall — remove everything (run as root)"
	@echo "  make deb       — build a .deb package"
	@echo "  make clean     — remove build artifacts"

install: install-cups install-sane install-som install-udev install-desktop
	@echo ""
	@echo "Installation complete."
	@echo "Post-install steps (if not using the .deb):"
	@echo "  1. sudo udevadm control --reload-rules"
	@echo "  2. Edit /etc/sane.d/sp_200series.conf to set your scanner IP"
	@echo "  3. Add 'sp_200series' to /etc/sane.d/dll.conf if not already present"

install-cups:
	install -d $(CUPS_FILTERDIR)
	install -m 0755 cups/filter/rastertolilo2 $(CUPS_FILTERDIR)/
	install -d $(CUPS_MODELDIR)
	install -m 0644 cups/model/ricoh/*.ppd $(CUPS_MODELDIR)/

install-sane:
	install -d $(SANE_BACKENDDIR)
	install -m 0755 sane/backend/x64/libsane-sp_200series.so.1.01.0 $(SANE_BACKENDDIR)/
	ln -sf libsane-sp_200series.so.1.01.0 $(SANE_BACKENDDIR)/libsane-sp_200series.so.1
	ln -sf libsane-sp_200series.so.1.01.0 $(SANE_BACKENDDIR)/libsane-sp_200series.so
	install -d $(RICOH_LIBDIR)
	install -m 0755 sane/backend/x64/libpmxnet-rxesg.so $(RICOH_LIBDIR)/
	install -m 0755 sane/backend/x64/libpmxusb-rxesg.so $(RICOH_LIBDIR)/
	install -d $(SANE_DATADIR)
	install -m 0644 sane/data/CMADFCRF-rxesg.bmp $(SANE_DATADIR)/
	install -m 0644 sane/data/GAMATABLE-rxesg.txt $(SANE_DATADIR)/
	install -d $(SANE_CONFDIR)
	@if [ -z "$(DESTDIR)" ] && [ -f /etc/sane.d/sp_200series.conf ]; then \
		echo "Preserving existing /etc/sane.d/sp_200series.conf"; \
	else \
		install -m 0644 sane/sp_200series.conf $(SANE_CONFDIR)/; \
	fi

install-som:
	install -d $(OPTDIR)/som
	install -m 0755 som/sdc $(OPTDIR)/som/sdc.bin
	install -m 0755 som/pingtool $(OPTDIR)/som/
	install -m 0644 som/SDCRC.conf som/DevCfg.ini som/ScanCfg.ini $(OPTDIR)/som/
	install -m 0644 som/help.pdf $(OPTDIR)/som/
	install -m 0644 som/som_16.png som/som_32.png $(OPTDIR)/som/
	install -d $(OPTDIR)/som/lib
	install -m 0755 qt4-libs/libQtCore.so.4.8.7 $(OPTDIR)/som/lib/
	install -m 0755 qt4-libs/libQtGui.so.4.8.7 $(OPTDIR)/som/lib/
	install -m 0755 qt4-libs/libQtNetwork.so.4.8.7 $(OPTDIR)/som/lib/
	ln -sf libQtCore.so.4.8.7 $(OPTDIR)/som/lib/libQtCore.so.4
	ln -sf libQtGui.so.4.8.7 $(OPTDIR)/som/lib/libQtGui.so.4
	ln -sf libQtNetwork.so.4.8.7 $(OPTDIR)/som/lib/libQtNetwork.so.4
	@printf '#!/bin/sh\nDIR=/opt/ricoh-sp200series/som\nexport LD_LIBRARY_PATH="$$DIR/lib$${LD_LIBRARY_PATH:+:$$LD_LIBRARY_PATH}"\nexec "$$DIR/sdc.bin" "$$@"\n' > $(OPTDIR)/som/sdc-wrapper
	chmod 0755 $(OPTDIR)/som/sdc-wrapper
	ln -sf /opt/ricoh-sp200series/som/sdc-wrapper $(OPTDIR)/som/../sdc

install-udev:
	install -d $(UDEVDIR)
	install -m 0644 udev/55-ricoh-sp200series.rules $(UDEVDIR)/

install-desktop:
	install -d $(DESKTOPDIR)
	install -m 0644 desktop/smart-organizing-monitor.desktop $(DESKTOPDIR)/ricoh-sp200series.desktop
	install -d $(ICONDIR)/16x16/apps $(ICONDIR)/32x32/apps
	install -m 0644 som/som_16.png $(ICONDIR)/16x16/apps/ricoh-sp200series.png
	install -m 0644 som/som_32.png $(ICONDIR)/32x32/apps/ricoh-sp200series.png

uninstall:
	rm -f $(CUPS_FILTERDIR)/rastertolilo2
	rm -rf $(CUPS_MODELDIR)
	rm -f $(SANE_BACKENDDIR)/libsane-sp_200series.so*
	rm -rf $(RICOH_LIBDIR)
	rm -rf $(SANE_DATADIR)
	rm -f $(SANE_CONFDIR)/sp_200series.conf
	rm -rf $(OPTDIR)
	rm -f $(UDEVDIR)/55-ricoh-sp200series.rules
	rm -f $(DESKTOPDIR)/ricoh-sp200series.desktop
	rm -f $(ICONDIR)/16x16/apps/ricoh-sp200series.png
	rm -f $(ICONDIR)/32x32/apps/ricoh-sp200series.png
	@echo "Uninstall complete."
	@echo "You may also want to remove 'sp_200series' from /etc/sane.d/dll.conf"

# --- Debian package ---

DEB_STAGING = build/deb-staging
DEB_PKG     = $(PACKAGE)_$(VERSION)_$(ARCH).deb

deb:
	rm -rf build/
	$(MAKE) install DESTDIR=$(DEB_STAGING)
	# Force-install conf even if DESTDIR is set (for packaging)
	install -d $(DEB_STAGING)/etc/sane.d
	install -m 0644 sane/sp_200series.conf $(DEB_STAGING)/etc/sane.d/
	# DEBIAN control files
	install -d $(DEB_STAGING)/DEBIAN
	sed -e 's/@@PACKAGE@@/$(PACKAGE)/' \
	    -e 's/@@VERSION@@/$(VERSION)/' \
	    -e 's/@@ARCH@@/$(ARCH)/' \
	    debian/control.in > $(DEB_STAGING)/DEBIAN/control
	install -m 0755 debian/postinst $(DEB_STAGING)/DEBIAN/
	install -m 0755 debian/postrm $(DEB_STAGING)/DEBIAN/
	install -m 0644 debian/conffiles $(DEB_STAGING)/DEBIAN/
	dpkg-deb --build --root-owner-group $(DEB_STAGING) build/$(DEB_PKG)
	@echo ""
	@echo "Package built: build/$(DEB_PKG)"

clean:
	rm -rf build/
