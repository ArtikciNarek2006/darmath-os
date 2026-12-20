# DARMATH OS

DARMATH OS is a Debian 13 live and installable image for setting up and restoring Armath classroom PCs. The downloadable installer gives technicians an alternative to moving drives between PCs for disk-to-disk cloning, with the same desktop and classroom tools ready after installation.

I built DARMATH OS independently and tested it on my own PCs. It includes KDE Plasma defaults, a ready-to-use Chrome profile, and tools for CAD/CAM, 3D printing, and classroom programming. The standard Debian APT repositories are enabled for updates and additional software.

**CNC compatibility:** CNC setups that require a real-time kernel or parallel-port (LPT) control need a different configuration.

## Download the ISO

**[Browse the WebDAV release directory](https://ndav.revio-lab.me/Debyan_isos/18_aug_N2/)**

The August 18 build is `18_AUG_2-amd64.hybrid.iso`, an approximately 13 GB image for x86-64 PCs.

> [!WARNING]
> Installing DARMATH OS erases data on the target drive. Back up your files and use a blank test disk or a VM for a first install.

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

The August release includes package manifests for its [Flatpak apps](https://ndav.revio-lab.me/Debyan_isos/18_aug_N2/flatpak.list) and [Snap apps and runtimes](https://ndav.revio-lab.me/Debyan_isos/18_aug_N2/snap.list).

## Maintenance and licensing

[First-boot maintenance notes](_TODO/first-boot-retry.md) describe a proposed retry-safe setup for HeeksCAD and FreeCAD.

[MIT](LICENSE) covers the original DARMATH OS material in this repository. Debian, bundled software, container contents, and other third-party material retain their respective terms. See [Third-party notices](THIRD_PARTY_NOTICES.md).
