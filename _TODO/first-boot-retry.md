# Make first-boot setup safe to retry

The published image uses one-shot systemd services to import HeeksCAD and set up FreeCAD. These are draft replacements for a future revision. The current build and release remain as tested.

## HeeksCAD / HeeksCNC

The existing loader logs success even when `docker load` fails. It also exits successfully when the archive is absent. The unit then disables itself. The package launcher and the prepare helper both reference `ghcr.io/artikcinarek2006/heekscad-docker:latest-compressed`.

For a future replacement of `/opt/heekscad-docker/load_image.sh`, test for that exact image first, import from the local archive only when necessary, then verify the tag. Keep the archive so the image can be recovered if the Docker store is reset. The service’s existing `ExecStartPost` can disable the unit after success. A failed run leaves the unit enabled for another attempt.

```bash
#!/usr/bin/env bash
set -euo pipefail

image=ghcr.io/artikcinarek2006/heekscad-docker:latest-compressed
archive=/opt/heekscad-docker/heekscad-docker.tar.gz

die() {
    printf 'HeeksCAD setup: %s\n' "$*" >&2
    exit 1
}

docker info >/dev/null || die 'Docker is unavailable'
if docker image inspect "$image" >/dev/null 2>&1; then
    printf 'HeeksCAD image is already available\n'
    exit 0
fi

[[ -r "$archive" && -s "$archive" ]] || die "Archive missing or empty: $archive"
docker load -i "$archive" || die "Could not load $archive"
docker image inspect "$image" >/dev/null 2>&1 || die "Archive did not provide $image"
printf 'HeeksCAD image is ready\n'
```

If the unit has already disabled itself and a technician later resets the Docker store, rerun the loader or start the service explicitly. Keeping the archive makes this recovery possible offline.

## FreeCAD / Distrobox

The existing setup removes any container with the configured name before creating another. If container creation succeeds and desktop export fails, the next run should reuse the existing container and finish the export.

For a future replacement of `/opt/distrobox-freecad/setup.sh`, check the target account and Docker, load the bundled image if needed, and compare the existing container’s image ID with the expected image. A matching container can be reused. A mismatch should stop with a diagnostic so an operator can inspect it. Leave both the container and archive in place. The example assumes the current system Docker backend and its existing access for the `armath` account. Verify that Distrobox uses the same backend before deploying.

```bash
#!/usr/bin/env bash
set -euo pipefail

target_user=armath
image=distrobox-freecad-0.19.1:v1
container=distrobox-freecad-0.19.1
archive=/opt/distrobox-freecad/distrobox-freecad-0.19.1_v1.tar.gz

die() {
    printf 'FreeCAD setup: %s\n' "$*" >&2
    exit 1
}

as_target() {
    sudo -n -H -u "$target_user" -- "$@"
}

id "$target_user" >/dev/null 2>&1 || die "Account not found: $target_user"
command -v distrobox >/dev/null || die 'Distrobox is unavailable'
docker info >/dev/null || die 'Docker is unavailable'

if ! expected_id=$(docker image inspect --format '{{.Id}}' "$image" 2>/dev/null); then
    [[ -r "$archive" && -s "$archive" ]] || die "Archive missing or empty: $archive"
    docker load -i "$archive" || die "Could not load $archive"
    expected_id=$(docker image inspect --format '{{.Id}}' "$image") ||
        die "Archive did not provide $image"
fi

containers=$(docker container ls --all --format '{{.Names}}') ||
    die 'Could not list local containers'
if ! grep -Fxq -- "$container" <<< "$containers"; then
    as_target distrobox create --name "$container" --image "$image" --no-entry ||
        die 'Could not create the FreeCAD container'
fi

actual_id=$(docker container inspect --format '{{.Image}}' "$container") ||
    die "Could not inspect $container"
[[ "$actual_id" == "$expected_id" ]] ||
    die "Container $container uses a different image. Inspect it before continuing."

as_target distrobox enter "$container" --     distrobox-export --app /usr/share/applications/freecad.desktop ||
    die 'Could not export the FreeCAD launcher'
printf 'FreeCAD desktop launcher is ready\n'
```

## Acceptance checks for a future ISO

- With a valid archive and an empty Docker store, verify that the image is imported and the archive is still present.
- With a missing or invalid archive, verify that setup fails clearly and the one-shot service remains enabled. Restore the archive and verify that the next run succeeds.
- For FreeCAD, simulate a desktop export failure after the container has been created. Retry and confirm that the same container is reused.
- Run both scripts again after a successful setup. Confirm that neither reloads its archive or recreates the container.
- Check the FreeCAD launcher in a fresh desktop session as the `armath` user on an offline VM.
