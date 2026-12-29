#!/usr/bin/env bash
set -euo pipefail
umask 077

# =============================================================================
# extract_support_pkg()
# =============================================================================
# Extracts a plain or encrypted support package into a new local directory.
extract_support_pkg() (
    if [[ $# != 1 || ( "$1" != *.tar.gz && "$1" != *.tar.gz.cms ) ]]; then
        printf 'Usage: %s <package.tar.gz[.cms]>\n' "${0##*/}" >&2
        return 1
    fi

    local archive="$1" name="${1##*/}" destination temporary
    name="${name%.cms}"
    destination="./${name%.tar.gz}"
    if [[ -e "${destination}" || -L "${destination}" ]]; then
        printf 'Error: Refusing to overwrite %s.\n' "${destination}" >&2
        return 1
    fi

    temporary="$(mktemp -d ./.support.XXXXXXXX)"
    trap 'rm -rf -- "${temporary}"' EXIT
    if [[ "${archive}" == *.cms ]]; then
        # Finish authentication before passing any decrypted data to tar.
        openssl cms -decrypt -binary -inform DER -inkey support.key \
            -in "${archive}" -out "${temporary}/package.tar.gz"
        archive="${temporary}/package.tar.gz"
    fi

    mkdir "${temporary}/logs"
    tar --no-same-owner --no-same-permissions -xzf - -C "${temporary}/logs" < "${archive}"
    mv -T -- "${temporary}/logs" "${destination}"
    printf '%s\n' "${destination}"
)

extract_support_pkg "$@"
