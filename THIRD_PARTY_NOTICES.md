# Third-party notices

The repository's MIT license applies to the original DARMATH OS scripts, configuration, and documentation authored for this project. Existing notices and licenses govern any third-party material.

## Build tools and linked files

DARMATH OS uses [Debian live-build](https://packages.debian.org/trixie/live-build). The two entries under `config/hooks/live/` for kexec and sysvinit are symlinks to hooks supplied by the installed live-build package. The upstream tool and its hooks retain their [upstream license](https://sources.debian.org/src/live-build/1%3A20210407/debian/copyright/).

## Installed software and release images

The WebDAV ISO is a distribution of multiple components with separate terms. This repository's license does not grant redistribution rights for those components. Examples include:

| Component | Where to review its terms |
| --- | --- |
| Debian packages and KDE Plasma | [Debian license information](https://www.debian.org/legal/licenses/) and each package’s `/usr/share/doc/<package>/copyright` inside the image |
| Google Chrome | [Google Chrome terms](https://www.google.com/chrome/terms/) |
| HeeksCAD, HeeksCNC, and container dependencies | [Packaging project and upstream credits](https://github.com/ArtikciNarek2006/heekscad-docker) |
| Aghues | [Aghues packaging and release](https://github.com/ArtikciNarek2006/aghues-installation) |
| FreeCAD and Distrobox | [FreeCAD source](https://github.com/FreeCAD/FreeCAD) and [Distrobox source](https://github.com/89luca89/distrobox), plus the licenses of packages in the FreeCAD container |
| Inkscape, PrintRun, and other bundled apps | The applicable upstream notices and licenses included with their packages or published by their maintainers |

Use the actual versions and package notices when reviewing a particular image. This list identifies major components. It does not establish redistribution permission for the complete ISO or container archives.
