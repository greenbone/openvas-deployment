# =============================================================================
# support_probe()
# =============================================================================
# Append command output to the log and continue if the probe fails.
support_probe() {
    local log="$1"
    shift
    {
        "$@" || printf '\nSupport probe failed (exit %d): %s\n' "$?" "$*"
    } >> "${log}" 2>&1
}

# =============================================================================
# support_inspect()
# =============================================================================
# Inspect only IDs returned by a successful project-specific Docker query.
support_inspect() {
    local log="$1" kind="$2" listed id
    local -a ids=()
    shift 2

    if ! listed="$("$@" 2> "${log}")"; then
        printf 'Support probe could not list %s IDs.\n' "${kind}" >> "${log}"
        return
    fi
    while IFS= read -r id; do
        [[ -n "${id}" ]] || continue
        if [[ ! "${id}" =~ ^[0-9a-f]+$ ]]; then
            printf 'Support probe returned an invalid %s ID.\n' "${kind}" >> "${log}"
            return
        fi
        ids+=("${id}")
    done <<< "${listed}"
    if (( ${#ids[@]} > 0 )); then
        support_probe "${log}" command docker "${kind}" inspect "${ids[@]}"
    fi
}

# =============================================================================
# support_collect()
# =============================================================================
# Collect diagnostics from the selected Compose project.
support_collect() {
    local dir="$1" docker_info="$2"
    local -a compose=(command docker compose --env-file settings.env)

    support_probe "${dir}/system.log" uname -a
    support_probe "${dir}/docker.log" command docker compose version
    support_probe "${dir}/docker.log" command docker version
    printf '%s\n' "${docker_info}" >> "${dir}/docker.log"
    support_probe "${dir}/containers.log" "${compose[@]}" ps -a
    support_inspect "${dir}/containers_inspect.log" container "${compose[@]}" ps -aq
    support_probe "${dir}/containers_logs.log" "${compose[@]}" logs --timestamps --no-color
    support_probe "${dir}/resources.log" "${compose[@]}" stats --no-stream
    support_inspect "${dir}/network.log" network command docker network ls \
        --filter "label=com.docker.compose.project=${PRODUCT}" --quiet
}

# =============================================================================
# support_write_archive()
# =============================================================================
# Archive the full log directory and print the final path.
support_write_archive() (
    local workspace="$1" encrypt="${2-n}" archive archive_fd
    archive="${workspace%/}/support-$(date -u +%Y%m%dT%H%M%SZ).tar.gz" || return 1

    # Open once without overwriting an existing archive.
    set -C
    if [[ -e "${archive}" || -L "${archive}" ]] || ! exec {archive_fd}>"${archive}"; then
        printf 'Error: Cannot create new support archive: %s\n' "${archive}" >&2
        return 1
    fi
    set +C
    trap 'rm -f -- "${archive}"' EXIT
    chmod 0600 "${archive}" || return 1
    tar -C "${LOG_DIR}" -czf - . >&"${archive_fd}" || return 1
    exec {archive_fd}>&-
    trap - EXIT

    if [[ "${encrypt}" == y ]]; then
        support_encrypt_archive "${archive}"
    else
        printf '%s\n' "${archive}"
    fi
)

# =============================================================================
# support_package()
# =============================================================================
# $1: Workspace path. $2: Encrypt the archive (y/n, default n).
support_package() (
    local dir="${LOG_DIR_SUPPORT_PACKAGE}" docker_info
    umask 077

    if [[ -z "${PRODUCT}" || "${PRODUCT}" == *' '* || " ${PRODUCT_OPTIONS[*]} " != *" ${PRODUCT} "* ]]; then
        printf 'Error: Unsupported product: %s\n' "${PRODUCT}" >&2
        return 1
    fi
    {
        load_settings
        get_latest_version
        load_secrets
        load_certs
    } >&2
    cd "${ARTIFACT_DIR}/${VERSION}" || return 1
    if [[ ! -f settings.env || ! -r settings.env ]]; then
        printf 'Error: Missing or unreadable settings.env in %s\n' "${PWD}" >&2
        return 1
    fi

    # Preserve the previous diagnostics if Docker is unavailable.
    if ! docker_info="$(command docker info 2>&1)"; then
        printf 'Error: Support export requires a reachable Docker daemon (docker info failed).\n%s\n' \
            "${docker_info}" >&2
        return 1
    fi

    if [[ -d "${dir}" ]]; then
        rm -rf -- "${dir}"
    fi
    mkdir -p -- "${LOG_DIR}"
    mkdir -m 0700 -- "${dir}"
    support_collect "${dir}" "${docker_info}"
    support_write_archive "$@"
)
