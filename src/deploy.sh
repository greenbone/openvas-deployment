# =============================================================================
# deploy()
# =============================================================================
# Deploys the selected OpenVAS product using the requested downloaded artifact,
# or the latest downloaded artifact when no version was requested.
#
# The function loads deployment settings, determines the latest available local
# product version, and loads the required secrets and certificate data.
#
# For enterprise-container deployments, it also loads the feed key and may
# import OpenVASD container images from a tar archive when running in openvasd
# mode with OPENVASD_LOAD_IMAGES_FROM_TAR enabled.
#
# From the selected artifact directory, runs a best-effort Compose down with
# orphan removal, then starts the deployment with plain progress and no ANSI
# output. Both commands timestamp and log their output; down's stderr is
# logged but hidden from the caller. Waits for readiness and reports the result.
#
# Arguments:
#   None.
#
# Returns:
#   0 on success.
#
# Exits:
#   Nonzero if changing to the artifact directory fails.
#   1 if Compose up fails.
deploy() {
    load_settings
    get_latest_version

    echo "🚀 Starting OpenVAS ${PRODUCT} ..."
    echo "Info: Using version ${VERSION}."
    if [ "${PRODUCT}" == 'enterprise-container' ]; then
        echo "Info: Using mode ${DEPLOYMENT_MODE}."
    fi

    load_secrets
    load_certs

    if [ "${PRODUCT}" == 'enterprise-container' ]; then
        if [ "${DEPLOYMENT_MODE}" == 'openvasd' ]; then
            if [ "${OPENVASD_LOAD_IMAGES_FROM_TAR}" == 'y' ]; then
                load_openvasd_images
            fi
        fi
    fi

    # Run deployment
    pushd "${ARTIFACT_DIR}/${VERSION}" > /dev/null || exit
        docker_logged compose --ansi never --progress plain --env-file settings.env down --remove-orphans 2>/dev/null || true
        if docker_logged compose --ansi never --progress plain --env-file settings.env up -d --wait --wait-timeout 7200 --quiet-pull --remove-orphans; then
            echo "OpenVAS ${PRODUCT} deployment successful!"
            if [ "${PRODUCT}" == "enterprise-container" ] && [ "${DEPLOYMENT_MODE}" == "scan" ]; then
                echo 'Check https://localhost/feed-status (adjust hostname if needed) and wait until `Status` shows `Current`.'
            fi
            echo "Service status: $0 --ps"
            echo "For support, visit: https://www.greenbone.net/support/"
        else
            echo "Deployment failed!"
            echo "Troubleshooting: $0 --logs"
            echo "For support, visit: https://www.greenbone.net/support/"
            exit 1
        fi
    popd > /dev/null
}
