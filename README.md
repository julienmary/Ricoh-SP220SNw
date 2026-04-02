# Ricoh SP 200 Series — Linux Driver Package

Consolidated, Debian-friendly driver package for Ricoh SP 200 series printers/scanners.

Built from the original Ricoh RPMs, restructured for clean installation on Debian/Ubuntu.

## Supported models

SP 220Nw, SP 220SNw, SP 220SFNw, SP 221, SP 221Nw, SP 221S, SP 221SF,
SP 221SFNw, SP 221SNw, SP 277NwX, SP 277SFNwX, SP 277SNwX.

## What's included

| Component | Description |
|---|---|
| **CUPS filter** | `rastertolilo2` raster-to-printer filter |
| **PPD files** | Printer descriptions for all supported models |
| **SANE backend** | `libsane-sp_200series` for scanning (USB + network) |
| **Smart Organizing Monitor** | GUI utility for printer/scanner management |
| **Qt4 libraries** | Bundled Qt 4.8.7 libs (from Debian Buster) for SOM |
| **udev rules** | USB device permissions for scanner and SOM |

## Prerequisites

```bash
sudo apt install libcupsimage2t64 libsane1 sane-utils cups libusb-0.1-4 libusb-1.0-0
```

## Install

### Option 1: Direct install

```bash
sudo make install
sudo udevadm control --reload-rules
# Register the SANE backend:
echo 'sp_200series' | sudo tee -a /etc/sane.d/dll.conf
```

### Option 2: Build and install .deb

```bash
make deb
sudo dpkg -i build/ricoh-sp200series_1.1.0_amd64.deb
```

## Network scanner configuration

Edit `/etc/sane.d/sp_200series.conf` and set your scanner's IP:

```
ipv4  192.168.1.75
```

Then verify with:

```bash
scanimage -L
```

## Uninstall

```bash
sudo make uninstall
# or if installed via .deb:
sudo dpkg -r ricoh-sp200series
```

## Architecture

This package is **amd64 only** — the Ricoh binaries are precompiled x86_64 ELF.

The Smart Organizing Monitor requires Qt4 which is no longer available in modern
Debian. The Qt 4.8.7 libraries from Debian Buster are bundled in
`/opt/ricoh-sp200series/som/lib/` and loaded via `LD_LIBRARY_PATH` wrapper,
with zero system-wide pollution.

### Hardcoded paths in Ricoh binaries

The SANE backend binary has hardcoded paths that cannot be changed:

- `/usr/lib/ricoh_px/libpmx{net,usb}-rxesg.so`
- `/usr/local/share/sane/ricoh/{CMADFCRF-rxesg.bmp,GAMATABLE-rxesg.txt}`
- `/etc/sane.d/sp_200series.conf`

The Makefile installs to these exact paths.

## License

The packaging scripts (Makefile, debian/, udev, desktop) are released under
the [WTFPL](http://www.wtfpl.net/) — see [LICENSE](LICENSE).

The Ricoh binaries are proprietary software by Ricoh / Primax Electronics.
The Qt4 libraries are licensed under LGPL 2.1.
