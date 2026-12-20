#!/bin/bash

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# HeeksCAD docker 
HD_DIR="${SCRIPT_DIR}/../config/includes.chroot/opt/heekscad-docker"
HD_IMAGE="${HD_DIR}/heekscad-docker.tar"
HD_IMAGE_GZ="${HD_DIR}/heekscad-docker.tar.gz"
HD_IMAGE_SRC="ghcr.io/artikcinarek2006/heekscad-docker:latest-compressed"
if [ ! -f "${HD_IMAGE_GZ}" ]; then
    echo "PRE: prepare.sh ---> pulling heekscad-docker image into host"
    sudo docker pull "${HD_IMAGE_SRC}"
    mkdir -p "${HD_DIR}"
    sudo docker save "${HD_IMAGE_SRC}" -o "${HD_IMAGE}"
    echo "PRE: prepare.sh ---> image saved into ${HD_IMAGE};"
    sudo gzip "${HD_IMAGE}"
    echo "PRE: prepare.sh ---> COMPLETE --- gzip image saved into ${HD_IMAGE_GZ}; (delete it to update image on next prepare.sh)"
fi

# Inkspace 0.92.4 snap (5842)
if [ ! -f "${SCRIPT_DIR}/../config/includes.chroot/opt/inkscape_5842.assert" ] || [ ! -f "${SCRIPT_DIR}/../config/includes.chroot/opt/inkscape_5842.snap" ]; then
    echo "PRE: prepare.sh ---> downloading inkscape_5842 snap into /opt/"
    mkdir -p "${SCRIPT_DIR}/../config/includes.chroot/opt/"
    rm -f "${SCRIPT_DIR}/../config/includes.chroot/opt/inkscape_5842.assert" "${SCRIPT_DIR}/../config/includes.chroot/opt/inkscape_5842.snap"
    T_PWD="$(pwd)"
    cd "${SCRIPT_DIR}/../config/includes.chroot/opt/"
    sudo snap download inkscape --revision=5842
    cd "${T_PWD}"
    echo "PRE: prepare.sh ---> COMPLETE ---downloading inkscape_5842 snap into /opt/; (delete it to update on next prepare.sh)"
fi

"${SCRIPT_DIR}/files_of_prepare_sh/prepare.sh" "${@}"