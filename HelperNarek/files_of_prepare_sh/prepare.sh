#!/bin/bash

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TO_SERVE_DIR="${SCRIPT_DIR}/to_serve/"
TO_SERVE_PORT=44800

FLATPAK="flatpak"
FL_LIST="${SCRIPT_DIR}/flatpak.list"
FL_CLEANUP_INSTALLED=true

SNAP="snap"
SN_LIST="${SCRIPT_DIR}/snap.list"


# -----------------------------------------
RED='\e[0;31m'
GRE='\e[0;32m'
YEL='\e[0;33m'
YELI='\e[0;93m'
CYAN='\e[0;36m'
CYANI='\e[0;96m'
RES='\e[0m'

# functions

# ---------------FLATPAK----------------
function download_flatpak (){
    LOG_PRE="${CYANI}FLATPAK: ${RES}"
    FL_TMP_DIR="${TMP_DIR}/flatpak"

    rm -rf ${FL_TMP_DIR} # remove broken / old installs
    mkdir -p "${FL_TMP_DIR}"

    # Ensure flatpak is present in the build environment
    if ! command -v ${FLATPAK} >/dev/null 2>&1; then
        echo -e "${RED}ERROR: flatpak binary not found.${RES}"
        exit 1
    fi

    echo -e "${LOG_PRE}Checking Flathub remote collection-id..."

    # Extract the Collection ID column (4th column) for the 'flathub' entry from 'flatpak remotes -d'
    FLATHUB_COLLECTION_ID="$($FLATPAK --system remotes -d | awk '$1 == "flathub" {print $4}')"

    if [ "${FLATHUB_COLLECTION_ID}" = "-" ] || [ -z "${FLATHUB_COLLECTION_ID}" ]; then
        echo -e "${LOG_PRE}${YEL}Setting collection-id for Flathub P2P export...${RES}"
        if [ "$(id -u)" -eq 0 ]; then
            $FLATPAK --system remote-modify --collection-id=org.flathub.Stable flathub
        else
            sudo $FLATPAK --system remote-modify --collection-id=org.flathub.Stable flathub
        fi
    else
        echo -e "${LOG_PRE}${GRE}Flathub collection-id is already set to '${FLATHUB_COLLECTION_ID}'.${RES}"
    fi

    echo -e "${LOG_PRE}Downloading flatpaks from '${FL_LIST}' ..."
    while IFS= read -r app || [ -n "$app" ]; do
        app="$(echo "$app" | xargs)"
        [[ -z "$app" || "$app" =~ ^# ]] && continue
        echo -e "${LOG_PRE}${app}: Installing from Flathub..."
        if $FLATPAK --system install -y flathub "${app}"; then
            echo -e "${LOG_PRE}${app}: Exporting to USB format..."
            $FLATPAK --system create-usb "${FL_TMP_DIR}" "${app}"
            if [ "${FL_CLEANUP_INSTALLED}" == "true" ]; then
                echo -e "${LOG_PRE}${app}: Cleaning up local installation'..."
                $FLATPAK --system uninstall -y "${app}"
            else
                echo -e "${LOG_PRE}${app}: ${YEL}Skipping cleanup of local installation.${RES}"
            fi
        else
            echo -e "${LOG_PRE}${app}: ${RED}ERROR: Failed to install. Skipping export.${RES}"
        fi
    done < "$FL_LIST"
    # Clean up any unused runtimes left behind during temporary installs
    echo -e "${LOG_PRE}Pruning unused runtimes..."
    $FLATPAK --system uninstall -y --unused >/dev/null 2>&1 || true

    echo -e "${LOG_PRE}${GRE}Download complete.${RES}"

    echo -e "${LOG_PRE}Creating flatpaks.tar.gz..."
    rm -f "${TO_SERVE_DIR}/flatpaks.tar.gz"
    tar -cf "${TO_SERVE_DIR}/flatpaks.tar.gz" --use-compress-program="gzip -1" -C "${FL_TMP_DIR}" .
    cp -f "${FL_LIST}" "${TO_SERVE_DIR}"
    echo -e "${LOG_PRE}${GRE}Created flatpaks.tar.gz${RES}"
    rm -rf ${FL_TMP_DIR}
    echo -e "${LOG_PRE}${GRE}COMPLETE.${RES}"
}


# -------------SNAP-----------------------
function download_snap (){
    LOG_PRE="${YELI}SNAP: ${RES}"
    SN_TMP_DIR="${TMP_DIR}/snap"

    SN_IMAGE_DIR="${SN_TMP_DIR}/image"
    SN_MODEL_ASSERTION="${SN_TMP_DIR}/model.assertion"

    rm -rf "${SN_TMP_DIR}" # remove broken / old installs
    mkdir -p "${SN_TMP_DIR}" "${SN_IMAGE_DIR}"

    # 1. Ensure snap is present in the build environment
    if ! command -v ${SNAP} >/dev/null 2>&1; then
        echo -e "${RED}ERROR: snap binary not found.${RES}"
        exit 1
    fi

    echo -e "${LOG_PRE}creating assertions in '${SN_MODEL_ASSERTION}' ..."
    $SNAP known --remote model series=16 model=generic-classic brand-id=generic > "${SN_MODEL_ASSERTION}"
    if [ ! -s "${SN_MODEL_ASSERTION}" ]; then
        echo "ERROR: Failed to fetch generic classic model assertion."
        rm -rf "${SN_TMP_DIR}"
        exit 1
    fi

    echo -e "${LOG_PRE}Downloading snaps from '${SN_LIST}' ..."
    SN_SNAP_ARGS=()
    while IFS= read -r app || [ -n "$app" ]; do
        app="$(echo "$app" | xargs)"
        [[ -z "$app" || "$app" =~ ^# ]] && continue
        SN_SNAP_ARGS+=("--snap=${app}")
    done < "$SN_LIST"
    if [ "${#SN_SNAP_ARGS[@]}" -gt 0 ]; then
        $SNAP prepare-image --classic --arch=amd64 --channel=stable \
            "${SN_SNAP_ARGS[@]}" "${SN_MODEL_ASSERTION}" "${SN_IMAGE_DIR}"
    else
        echo -e "${LOG_PRE}${YEL}No snaps found in list, skipping.${RES}"
    fi
    echo -e "${LOG_PRE}${GRE}Download complete.${RES}"

    echo -e "${LOG_PRE}Creating snaps.tar.gz..."
    rm -f "${TO_SERVE_DIR}/snaps.tar.gz"
    tar -cf "${TO_SERVE_DIR}/snaps.tar.gz" --use-compress-program="gzip -1" -C "${SN_IMAGE_DIR}" .
    cp -f "${SN_LIST}" "${TO_SERVE_DIR}" # not used but for understanding its helpful
    echo -e "${LOG_PRE}${GRE}Created snaps.tar.gz${RES}"
    rm -rf ${SN_TMP_DIR}
    echo -e "${LOG_PRE}${GRE}COMPLETE.${RES}"
}

# ---------------AGHUES----------------
function download_aghues (){
    LOG_PRE="${YEL}Aghues: ${RES}"
    AG_LINK='https://github.com/ArtikciNarek2006/aghues-installation/releases/download/aghues_1.4.4/aghues.gz'

    rm -f "${TO_SERVE_DIR}/aghues.gz"
    echo -e "${LOG_PRE}Downloading Aghues.gz from github: '${AG_LINK}' ..."
    wget "${AG_LINK}" -O "${TO_SERVE_DIR}/aghues.gz"
    echo -e "${LOG_PRE}${GRE}COMPLETE.${RES}"
}

# -------------------SERVE--------------------------
function serve (){
    fuser -k 44800/tcp || true > /dev/null 2>&1
    if ss -tulpn | grep :44800 > /dev/null 2>&1; then
        echo -e "${YEL}root app acclaimed 44800 needed port. sudo to kill it...${RES}"
        sudo fuser -k 44800/tcp || true
    fi

    if ! $1 && command -v x-terminal-emulator >/dev/null 2>&1; then
        echo -e "${YEL}Starting python http.server in ./to_serve so hook scripts could downlaod files.${RES}"
        echo -e "${YEL}\tclose it manually...${RES}"
        nohup x-terminal-emulator -e "bash -c 'cd \"${TO_SERVE_DIR}\" && python3 -m http.server ${TO_SERVE_PORT}'" >/dev/null 2>&1 &
    else
        echo -e "${YEL}Starting python http.server in ./to_serve so hook scripts could downlaod files.${RES}"
        (cd "${TO_SERVE_DIR}" && python3 -m http.server "${TO_SERVE_PORT}")
    fi
    echo -e "${GRE}Exiting.${RES}"
    exit 0
}

# RUN
TMP_DIR="${SCRIPT_DIR}/tmp"
mkdir -p "${TO_SERVE_DIR}" "${TMP_DIR}"
touch "${FL_LIST}" "${SN_LIST}"  # touch for auto create (if user removed)


echo '${@} for debug:' "${@}" '[end];'
case "${1:-all}" in
    "aghues")
        download_aghues
        serve false
        ;;
    "flatpak")
        download_flatpak
        serve false
        ;;
    "snap")
        download_snap
        serve false
        ;;
    "serve")
        serve false
        ;;
    "serve-non-interactive")
        serve true
        ;;
    *)
        download_aghues
        download_flatpak
        download_snap
        serve false
        ;;
esac