# =============================================================================
# compose_down()
# =============================================================================
# Stops the currently deployed OpenVAS product compose stack.
#
# The function loads the deployment settings, secrets, and certificates,
# resolves the requested locally available product version (or the latest when
# no version was requested), and runs Docker Compose from the corresponding
# artifact directory to stop the deployment. Compose output is timestamped
# on its original streams and appended to DOCKER_COMMAND_LOG.
#
# Arguments:
#   None.
#
# Returns:
#   0 on success.
#
# Exits:
#   Nonzero if entering the artifact directory fails or, under set -e,
#   if Compose down fails.
compose_down() {
    echo "🚀 Stopping OpenVAS ${PRODUCT}..."

    load_settings
    load_secrets
    load_certs

    get_latest_version

    echo "Info: Using version ${VERSION}."

    pushd "${ARTIFACT_DIR}/${VERSION}" > /dev/null || exit
        docker_logged compose --ansi never --progress plain --env-file settings.env down
    popd > /dev/null

    echo "OpenVAS ${PRODUCT} stopped."
}

# =============================================================================
# compose_down_volumes()
# =============================================================================
# Stops the currently deployed OpenVAS product compose stack and removes its
# associated Docker volumes.
#
# The function loads the deployment settings, secrets, and certificates,
# resolves the requested locally available product version (or the latest when
# no version was requested), and runs Docker Compose from the corresponding
# artifact directory with orphan and volume removal enabled. Compose output
# is timestamped on its original streams and appended to DOCKER_COMMAND_LOG.
#
# Arguments:
#   None.
#
# Returns:
#   0 on success.
#
# Exits:
#   Nonzero if entering the artifact directory fails or, under set -e,
#   if Compose down fails.
compose_down_volumes() {
    echo "🚀 Stopping OpenVAS ${PRODUCT} and removing Docker volumes..."

    load_settings
    load_secrets
    load_certs

    get_latest_version

    echo "Info: Using version ${VERSION}."

    pushd "${ARTIFACT_DIR}/${VERSION}" > /dev/null || exit
        docker_logged compose --ansi never --progress plain --env-file settings.env down --remove-orphans --volumes
    popd > /dev/null

    echo "OpenVAS ${PRODUCT} stopped and Docker volumes removed."
}

# =============================================================================
# compose_logs()
# =============================================================================
# Prints Docker Compose logs for the selected OpenVAS product deployment.
#
# The function loads the deployment settings, secrets, and certificates,
# resolves the requested locally available product version (or the latest when
# no version was requested), and prints logs from the corresponding Docker
# Compose stack.
#
# If SERVICE_NAME is nonempty, shows only that service's logs; otherwise shows
# all services. Compose output streams directly without added timestamps
# or recording in DOCKER_COMMAND_LOG.
#
# Arguments:
#   None.
#
# Returns:
#   0 on success.
#
# Exits:
#   Nonzero if entering the artifact directory fails or, under set -e,
#   if Compose logs fails.
compose_logs() {
    echo "🚀 Print ${PRODUCT} Logs..."

    load_settings
    load_secrets
    load_certs

    get_latest_version

    echo "Info: Using version ${VERSION}."

    pushd "${ARTIFACT_DIR}/${VERSION}" > /dev/null || exit
        if [ "${SERVICE_NAME}" ]; then
            command docker compose logs "${SERVICE_NAME}"
        else
            command docker compose logs
        fi
    popd > /dev/null
}

# =============================================================================
# compose_ps()
# =============================================================================
# Prints the status of containers for the selected OpenVAS product deployment.
#
# The function loads the deployment settings, secrets, and certificates,
# resolves the requested locally available product version (or the latest when
# no version was requested), and runs Docker Compose from the corresponding
# artifact directory to list all containers, including stopped containers.
# Compose output is timestamped on its original streams and appended to
# DOCKER_COMMAND_LOG.
#
# Arguments:
#   None.
#
# Returns:
#   0 on success.
#
# Exits:
#   Nonzero if entering the artifact directory fails or, under set -e,
#   if Compose ps fails.
compose_ps() {
    echo "🚀 Print ${PRODUCT} Container..."

    load_settings
    load_secrets
    load_certs

    get_latest_version

    echo "Info: Using version ${VERSION}."

    pushd "${ARTIFACT_DIR}/${VERSION}" > /dev/null || exit
        docker_logged compose ps -a
    popd > /dev/null
}

# =============================================================================
# compose_recreate_container()
# =============================================================================
# Recreates a container for the selected OpenVAS product deployment.
#
# The function resolves the requested locally available product version (or the
# latest when no version was requested), loads the deployment settings, secrets,
# and certificates, and runs Docker Compose from the corresponding artifact
# directory to force-recreate the specified container.
#
# Recreation output is timestamped and appended to DOCKER_COMMAND_LOG.
# Any logs followed afterward stream directly without timestamps added by
# the utility or recording in DOCKER_COMMAND_LOG.
#
# Arguments:
#   $1  Required Compose service name.
#   $2  Optional. Only literal "y" follows logs after recreation.
#       Omitted or empty defaults to "n".
#
# Returns:
#   0 on success.
#
# Exits:
#   Nonzero if the service name is missing or empty, entering the artifact
#   directory fails, or a Compose command fails under set -e.
compose_recreate_container() {
    local container="${1:?Error: container argument is required}"
    local log="${2:-n}"

    get_latest_version

    echo "Info: Using version ${VERSION}."

    load_settings
    load_secrets
    load_certs

    pushd "${ARTIFACT_DIR}/${VERSION}" > /dev/null || exit
        docker_logged compose --ansi never --progress plain --env-file settings.env up -d --force-recreate "${container}"
        if [ "${log}" == "y" ]; then
            command docker compose --env-file settings.env logs --no-color -f "${container}"
        fi
    popd > /dev/null
}

# =============================================================================
# init_docker_oci()
# =============================================================================
# Installs the OCI TLS client certificate and private key for Docker daemon
# access to the configured OCI registry.
#
# If INIT_DOCKER_OCI is unset, prompts whether the certificates should be
# installed automatically using sudo.
#
# If INIT_DOCKER_OCI is set to 'y', creates the Docker certificate directory
# and installs the configured OCI client certificate and private key as
# client.cert and client.key with mode 0600.
#
# For any other value, prints the equivalent commands for manual execution
# with root privileges.
#
# Arguments:
#   None.
#
# Returns:
#   None.
init_docker_oci() {
    if ! [ "${INIT_DOCKER_OCI}" ]; then
        echo "Info: Do you want to install dockerd OCI certs with sudo? Otherwise the commands are printed here."
        read -r -p "Install? (y/n)" INIT_DOCKER_OCI
    fi

    if [ "${INIT_DOCKER_OCI}" == 'y' ]; then
        echo "Info: Install OCI TLS certificates into dockerd"
        sudo mkdir -p "${DOCKER_CERTS}"
        sudo install -m 0600 "${CERT_DIR_OCI}/client.crt" "${DOCKER_CERTS}/client.cert"
        sudo install -m 0600 "${CERT_DIR_OCI}/client.key" "${DOCKER_CERTS}/client.key"
    else
        echo "Info: Please Install the dockerd OCI TLS certificates with a root shell:"
        echo "mkdir -p ${DOCKER_CERTS}"
        echo "install -m 0600 ${CERT_DIR_OCI}/client.crt ${DOCKER_CERTS}/client.cert"
        echo "install -m 0600 ${CERT_DIR_OCI}/client.key ${DOCKER_CERTS}/client.key"
    fi
}

# =============================================================================
# ts()
# =============================================================================
# Prefixes stdin records with local YYYY-MM-DD HH:MM:SS on stdout. Preserves
# whitespace, blank lines, and a final nonempty fragment; omits NUL bytes.
#
# Arguments:
#   None.
#
# Returns:
#   Loop status (last printf status, or 0 if no records were read).
ts() {
    local line

    while IFS= read -r line || [[ -n "${line}" ]]; do
        printf '%(%Y-%m-%d %H:%M:%S)T %s\n' -1 "${line}"
    done
}

# =============================================================================
# docker_logged()
# =============================================================================
# Executes a Docker command and logs its timestamped output.
#
# The command and its arguments are timestamped and appended to
# DOCKER_COMMAND_LOG before execution.
#
# Standard output and standard error are timestamped independently,
# appended to the same log file, and forwarded to their respective
# original output streams.
#
# Both logging workers are awaited before returning to ensure that
# pending output is processed. Logging worker exit statuses are ignored,
# and ordering between the two streams is not guaranteed.
#
# Arguments:
#   All arguments are forwarded unchanged to Docker.
#
# Returns:
#   The exit status of the Docker command.
docker_logged() (
    local status=0 stdout_pid stderr_pid

    printf '\n######## [INFO] Executing: docker %s ########\n\n' "$*" | ts >> "${DOCKER_COMMAND_LOG}"

    exec > >(ts | tee -a "${DOCKER_COMMAND_LOG}")
    stdout_pid=$!
    exec 2> >(ts | tee -a "${DOCKER_COMMAND_LOG}" >&2)
    stderr_pid=$!

    command docker "$@" || status=$?

    exec 1>&- 2>&-
    wait "${stderr_pid}" "${stdout_pid}" || :
    return "${status}"
)
