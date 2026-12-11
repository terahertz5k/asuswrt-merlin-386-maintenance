#!/usr/bin/env bash
set -euo pipefail

case "${1:-build}" in
    check|build) action="${1:-build}" ;;
    *) printf 'Usage: %s [check|build]\n' "$0" >&2; exit 2 ;;
esac

project_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
source_dir="${MERLIN_SOURCE_DIR:-$project_dir}"
if ! command -v docker >/dev/null; then
    printf 'An available Docker engine and CLI are required.\n' >&2
    exit 1
fi
if [[ ! -f "$source_dir/release/src-rt-5.02hnd/Makefile" ]]; then
    printf 'Merlin source checkout is missing or incomplete at %s\n' "$source_dir" >&2
    exit 1
fi
source_dir="$(cd -- "$source_dir" && pwd -P)"
firmware_series="${MERLIN_FIRMWARE_SERIES:-}"
if [[ -n "$firmware_series" && ! "$firmware_series" =~ ^[0-9]+\.[0-9]+$ ]]; then
    printf 'MERLIN_FIRMWARE_SERIES must have two decimal components, such as 386.15.\n' >&2
    exit 2
fi
firmware_revision="${MERLIN_FIRMWARE_REVISION:-}"
if [[ -n "$firmware_revision" && ! "$firmware_revision" =~ ^[0-9]+$ ]]; then
    printf 'MERLIN_FIRMWARE_REVISION must contain only decimal digits.\n' >&2
    exit 2
fi

image=merlin-ac86u-builder:386.14_2
docker build --platform linux/amd64 --network none --tag "$image" - < "$project_dir/Dockerfile"

exec docker run --rm --platform linux/amd64 --network none \
    --cap-drop ALL --security-opt no-new-privileges \
    --user "$(id -u):$(id -g)" --env HOME=/tmp \
    --mount "type=bind,source=$source_dir,target=/build" \
    --workdir /build/release/src-rt-5.02hnd "$image" \
    bash -euc '
        case "$1" in
            check)
                build_tmp="$(mktemp -d)"
                trap '\''rm -rf -- "$build_tmp"'\'' EXIT
                for compiler in arm-buildroot-linux-gnueabi-gcc aarch64-buildroot-linux-gnu-gcc; do
                    "$compiler" -dumpmachine
                    printf "int main(void) { return 0; }\n" |
                        "$compiler" -x c - -o "$build_tmp/$compiler"
                    file "$build_tmp/$compiler"
                done
                ;;
            build)
                make_args=(rt-ac86u)
                [[ -z "$2" ]] || make_args+=(SERIALNO="$2")
                [[ -z "$3" ]] || make_args+=(EXTENDNO="$3")
                exec make "${make_args[@]}"
                ;;
        esac
    ' bash "$action" "$firmware_series" "$firmware_revision"
