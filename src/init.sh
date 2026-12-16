# =============================================================================
# init()
# =============================================================================
# Initializes the working environment for the selected OpenVAS product.
#
# Sets up the base directories, including the Docker log directories, before
# initializing product credentials, certificates, settings, secrets, and
# Docker OCI configuration. Prints progress and a completion message.
#
# If LICENSE_FILE is provided, license-based initialization is used; otherwise,
# OCI client certificates are initialized.
#
# For enterprise-container, the function additionally initializes JWT keys,
# feed key configuration, and the scan administrator password.
#
# Arguments:
#   None.
#
# Returns:
#   0 on success; 1 if base directory setup fails.
init() {
    echo "🚀 Init OpenVAS ${PRODUCT}..."
    if [ "${PRODUCT}" == 'enterprise-container' ]; then
        echo "Info: Using mode ${DEPLOYMENT_MODE}."
    fi

    init_base_folders || return 1
    if [ "${LICENSE_FILE}" ]; then
        read_license_file
        init_license_file
    else
        init_oci_certs
    fi
    init_certs
    init_settings
    init_secrets
    init_docker_oci

    echo "Init done!"
}

# =============================================================================
# init_base_folders()
# =============================================================================
# Creates the base directory structure required for product initialization.
#
# The function ensures that the common certificate directory, OCI certificate
# directory, product-specific certificate directory, artifact directory, image
# directory, secrets directory, settings directory, resources directory, and
# Docker log directories exist. It does not create or alter the log file.
#
# Existing contents are preserved. All listed directories, including the image
# directory, are requested with mode 0700.
#
# Arguments:
#   None.
#
# Returns:
#   0 on success; 1 if directory setup fails.
init_base_folders() {
    echo "Info: Init ${STORE_DIR_NAME} folder"
    # List parents explicitly so they also receive the requested mode.
    install -d -m 0700 -- "${CERT_DIR}" "${CERT_DIR_OCI}" "${CERT_DIR_PRODUCT}" \
        "${ARTIFACT_DIR}" "${IMAGE_DIR}" "${SECRETS_DIR}" "${SETTINGS_DIR}" \
        "${RESOURCES_DIR}" "${LOG_DIR}" "${LOG_DIR_DOCKER}" || return 1
}
