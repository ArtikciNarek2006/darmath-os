# DARMATH OS

A Debian 13 live and installable image designed to make Armath classroom PCs easier to restore. The project grew out of a practical problem. Labs were passing around physical hard drives to repair PCs by cloning one disk onto another. A downloadable installer gives technicians another way to restore a PC and start with the same desktop and classroom tools.

I built DARMATH OS independently and tested it on my own PCs. The image includes KDE Plasma defaults, a ready-to-use Chrome profile, and tools for CAD/CAM, 3D printing, and classroom programming.

## Download the ISO

**[Browse the WebDAV release directory](https://ndav.revio-lab.me/Debyan_isos/18_aug_N2/)**

The August 18 build is `18_AUG_2-amd64.hybrid.iso`, an approximately 13 GB image for x86-64 PCs. The installer was designed for dedicated lab PCs and can repartition the target drive. Use a blank test disk or a VM for a first install.

## How the image is assembled

| Part | What it does |
| --- | --- |
| [`auto/`](auto/) | Configures Debian live-build for Debian 13 (Trixie), amd64, and the live installer. |
| [`config/package-lists/`](config/package-lists/) | Defines the base system, KDE Plasma, and included software. |
| [`config/hooks/live/`](config/hooks/live/) | Integrates classroom software and enables the first-boot services. |
| [`HelperNarek/`](HelperNarek/) | Prepares build inputs for Aghues, Flatpak, Snap, and the HeeksCAD container. |
| [`config/includes.chroot/`](config/includes.chroot/) | Contains selected system settings, desktop defaults, and service definitions. |

The Git tree is a source snapshot. Rebuilding the August image requires the separate installer configuration, the exported Chrome defaults, additional overlay scripts, the packaged applications, and the FreeCAD container archive from the original build tree.

## Classroom tools

- [HeeksCAD and HeeksCNC packaging](https://github.com/ArtikciNarek2006/heekscad-docker) runs the legacy CAD/CAM environment in Docker.
- [Aghues packaging](https://github.com/ArtikciNarek2006/aghues-installation) brings the Armenian Logo programming environment into the image.
- A FreeCAD 0.19.1 container uses Distrobox to expose FreeCAD in the desktop menu.
- PrintRun, Inkscape, and other classroom tools are included in the image.

## Maintenance and licensing

[First-boot maintenance notes](_TODO/first-boot-retry.md) describe a proposed retry-safe setup for HeeksCAD and FreeCAD.

[MIT](LICENSE) covers the original DARMATH OS material in this repository. Debian, bundled software, container contents, and other third-party material retain their respective terms. See [Third-party notices](THIRD_PARTY_NOTICES.md).
