# =============================================================================
# support_probe()
# =============================================================================
# Appends combined probe output and a note if the command fails.
#
# Arguments:
#   $1 - Destination log path.
#   $2 onward - Probe command and arguments.
#
# Returns:
#   0 if logging succeeds, even when the probe fails; nonzero if the log
#   cannot be opened or the failure note cannot be written.
support_probe() {
    local log="$1"
    shift
    {
        local status=0
        "$@" || status=$?
        if (( status != 0 )); then
            printf '\nSupport probe failed (exit %d): %s\n' "${status}" "$*"
        fi
    } >> "${log}" 2>&1
}

# =============================================================================
# support_inspect()
# =============================================================================
# Appends project-scoped inspection output and probe diagnostics to the log.
# Do not inspect partial results from a failed list or call inspect without
# explicit targets.
#
# Arguments:
#   $1 - Destination log path.
#   $2 - Docker object kind (container or network).
#   $3 onward - Project-scoped list command and arguments.
#
# Returns:
#   0 when there are no IDs, a probe failure is logged, or inspection succeeds;
#   nonzero if writing the diagnostic note or opening the inspection log fails.
support_inspect() {
    local log="$1" kind="$2"
    shift 2
    local listed id
    local -a ids=()

    if ! listed="$("$@" 2>> "${log}")"; then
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
# support_collect_network()
# =============================================================================
# Logs inspection of networks whose Compose project label matches the validated
# PRODUCT, the expected project name for this deployment.
#
# Arguments:
#   $1 - Network log path to initialize.
#
# Returns:
#   0 if collection succeeds or a probe failure is logged; nonzero on
#   a log setup or diagnostic-write failure.
support_collect_network() {
    local log="$1"

    : > "${log}"
    support_inspect "${log}" network command docker network ls \
        --filter "label=com.docker.compose.project=${PRODUCT}" --quiet
}

# =============================================================================
# support_collect()
# =============================================================================
# Writes diagnostics to the staging directory while in the selected artifact.
#
# Arguments:
#   $1 - Absolute path to the prepared support package directory.
#   $2 - Captured Docker daemon information from preflight.
#
# Returns:
#   0 on completion, including best-effort probe failures; log setup or
#   diagnostic-write failures can terminate collection.
support_collect() {
    local support_package_dir="$1" docker_info="$2"
    local -a compose=(command docker compose --env-file settings.env)

    support_probe "${support_package_dir}/system.log" uname -a
    support_probe "${support_package_dir}/docker.log" command docker compose version
    support_probe "${support_package_dir}/docker.log" command docker version
    printf '%s\n' "${docker_info}" >> "${support_package_dir}/docker.log"
    support_probe "${support_package_dir}/containers.log" "${compose[@]}" ps -a
    : > "${support_package_dir}/containers_inspect.log"
    support_inspect "${support_package_dir}/containers_inspect.log" container "${compose[@]}" ps -aq
    support_probe "${support_package_dir}/containers_logs.log" "${compose[@]}" logs --timestamps --no-color
    support_probe "${support_package_dir}/resources.log" "${compose[@]}" stats --no-stream
    support_collect_network "${support_package_dir}/network.log"
}

# =============================================================================
# support_check_paths()
# =============================================================================
# Checks that existing support paths are directories.
# Nonexistent directories are allowed.
#
# Arguments:
#   $1 - Support package directory path.
#
# Uses WORKING_DIR and LOG_DIR as additional paths to validate.
#
# Returns:
#   0 if all paths are valid; 1 with a stderr diagnostic if an existing
#   path is not a directory.
support_check_paths() {
    local path

    for path in "${WORKING_DIR}" "${LOG_DIR}" "$1"; do
        if [[ -e "${path}" && ! -d "${path}" ]]; then
            printf 'Error: Not a directory: %s\n' "${path}" >&2
            return 1
        fi
    done

    return 0
}

# =============================================================================
# support_prepare_deployment()
# =============================================================================
# Loads the selected local deployment's environment and enters its artifact
# directory. Output from the deployment loaders goes to stderr.
#
# Arguments:
#   None; uses the selected product and optional version from CLI state.
#
# Returns:
#   0 when the artifact and its settings.env are ready; 1 for an unsupported
#   product or missing/unreadable settings.env. Loader or pushd errors stop setup.
support_prepare_deployment() {
    # A PRODUCT marker can supply the selection; do not trust arbitrary values.
    if [[ -z "${PRODUCT}" || "${PRODUCT}" == *' '* || " ${PRODUCT_OPTIONS[*]} " != *" ${PRODUCT} "* ]]; then
        printf 'Error: Unsupported product: %s\n' "${PRODUCT}" >&2
        return 1
    fi
    {
        load_settings
        get_latest_version
        load_secrets
        load_certs
        pushd "${ARTIFACT_DIR}/${VERSION}" > /dev/null || exit
    } >&2
    if [[ ! -f settings.env || ! -r settings.env ]]; then
        printf 'Error: Missing or unreadable settings.env in %s\n' "${PWD}" >&2
        return 1
    fi
}

# =============================================================================
# support_write_archive()
# =============================================================================
# Creates a compressed archive containing the contents of LOG_DIR.
# Prints the absolute archive path after successful creation and removes
# an incomplete archive on failure. The subshell isolates the EXIT trap.
#
# Arguments:
#   $1 - Absolute invocation workspace and archive destination directory.
#   $2 - Encrypt the completed archive (y/n, default n).
#
# Uses LOG_DIR as the source directory.
#
# Returns:
#   0 on success; nonzero if creation, encryption or path output fails.
support_write_archive() (
    local invocation_dir="$1" encrypt="${2-n}" timestamp archive archive_fd
    timestamp="$(date -u +%Y%m%dT%H%M%SZ)" || return 1
    archive="${invocation_dir%/}/support-${timestamp}.tar.gz"

    # Refuse special files too: noclobber alone can still open a FIFO.
    # Keep the exclusive descriptor so tar never reopens a colliding path.
    set -C
    if [[ -e "${archive}" || -L "${archive}" ]] || ! exec {archive_fd}>"${archive}"; then
        printf 'Error: Cannot create new support archive: %s\n' "${archive}" >&2
        return 1
    fi
    trap 'rm -f -- "${archive}"' EXIT
    set +C
    # A default ACL can override umask. Restrict the still-empty file before
    # writing any diagnostics, including when a failed encryption retains it.
    chmod 0600 "${archive}" || return 1
    tar -C "${LOG_DIR}" -czf - . >&"${archive_fd}" || return 1
    # From here on a failed encryption must preserve the complete archive.
    trap - EXIT
    exec {archive_fd}>&-
    if [[ "${encrypt}" == y ]]; then
        support_encrypt_archive "${archive}"
    else
        printf '%s\n' "${archive}"
    fi
)

# =============================================================================
# support_package()
# =============================================================================
# Exports support diagnostics after the shared requirements check. The subshell
# keeps deployment exports, cwd, directory stack, and umask local.
#
# Arguments:
#   $1 - Absolute invocation workspace path.
#   $2 - Encrypt the completed archive (y/n, default n).
#
# Returns:
#   0 on success, including later probe failures; nonzero if setup, daemon
#   preflight, staging, archive creation or requested encryption fails.
#
# Side effects:
#   After preflight, recreates the support package directory with mode 0700.
#   Staged diagnostics remain after collection. Archives the full log directory
#   and prints the new archive path on success.
support_package() (
    local workspace="$1" encrypt="${2-n}" support_package_dir="${LOG_DIR_SUPPORT_PACKAGE}" docker_info

    umask 077
    support_check_paths "${support_package_dir}" || return 1
    support_prepare_deployment
    # Use the daemon information itself as the preflight, before touching
    # existing diagnostics, so no additional or unscoped Docker probe is needed.
    if ! docker_info="$(command docker info 2>&1)"; then
        printf 'Error: Support export requires a reachable Docker daemon (docker info failed).\n%s\n' \
            "${docker_info}" >&2
        return 1
    fi

    rm -rf -- "${support_package_dir}"
    mkdir -p -- "${support_package_dir}"
    support_collect "${support_package_dir}" "${docker_info}"
    support_write_archive "${workspace}" "${encrypt}"
)
