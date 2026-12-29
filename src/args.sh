# =============================================================================
# parse_args()
# =============================================================================
# Parses command-line arguments and configures the requested operation and
# related runtime options.
#
# The function processes supported command-line flags sequentially, setting
# MODE and other configuration variables according to the supplied arguments.
# Options that require a value consume the following argument, while boolean
# or mode-selection options consume only the current argument.
#
# If no arguments are provided, or if -h/--help is specified, show_help is
# called.
#
# Arguments:
#   $@
#     Command-line arguments to parse.
#
# Returns:
#   None.
#
# Notes:
#   Unknown arguments are output,
#     and the process terminates with exit code 2.
parse_args() {
    if [ $# -eq 0 ]; then
        show_help
    fi

    while [[ $# -gt 0 ]]; do
        case "$1" in
            --gui)
                echo 'Error: Use --gui on its own.' >&2
                exit 2
                ;;
            --init)
                MODE='init'
                shift 1
                ;;
            --product)
                PRODUCT="${2:-}"
                shift 2
                ;;
            --version)
                VERSION="${2:-}"
                VERSION_EXPLICIT='y'
                shift 2
                ;;
            --change-domain-name)
                MODE='change-domain-name'
                shift 1
                ;;
            --change-domain-ip)
                MODE='change-domain-ip'
                shift 1
                ;;
            --change-bridge-ingress-subnet-ipv4)
                MODE='change-bridge-ingress-subnet-ipv4'
                shift 1
                ;;
            --change-bridge-ingress-subnet-ipv6)
                MODE='change-bridge-ingress-subnet-ipv6'
                shift 1
                ;;
            --change-bridge-backends-subnet-ipv4)
                MODE='change-bridge-backends-subnet-ipv4'
                shift 1
                ;;
            --change-bridge-backends-subnet-ipv6)
                MODE='change-bridge-backends-subnet-ipv6'
                shift 1
                ;;
            --change-bridge-vi-proxy-subnet-ipv4)
                MODE='change-bridge-vi-proxy-subnet-ipv4'
                shift 1
                ;;
            --change-bridge-vi-proxy-subnet-ipv6)
                MODE='change-bridge-vi-proxy-subnet-ipv6'
                shift 1
                ;;
            --domain-name)
                DOMAIN_NAME="${2:-}"
                shift 2
                ;;
            --domain-ip)
                DOMAIN_IP="${2:-}"
                shift 2
                ;;
            --bridge-ingress-subnet-ipv4)
                BRIDGE_INGRESS_SUBNET_IPV4="${2:-}"
                shift 2
                ;;
            --bridge-ingress-subnet-ipv6)
                BRIDGE_INGRESS_SUBNET_IPV6="${2:-}"
                shift 2
                ;;
            --bridge-backends-subnet-ipv4)
                BRIDGE_BACKENDS_SUBNET_IPV4="${2:-}"
                shift 2
                ;;
            --bridge-backends-subnet-ipv6)
                BRIDGE_BACKENDS_SUBNET_IPV6="${2:-}"
                shift 2
                ;;
            --bridge-vi-proxy-subnet-ipv4)
                BRIDGE_VI_PROXY_SUBNET_IPV4="${2:-}"
                shift 2
                ;;
            --bridge-vi-proxy-subnet-ipv6)
                BRIDGE_VI_PROXY_SUBNET_IPV6="${2:-}"
                shift 2
                ;;
            --init-openvasd-tar)
                MODE='init-openvasd-tar'
                shift 1
                ;;
            --metafeed-cert)
                METAFEED_CERT="${2:-}"
                shift 2
                ;;
            --metafeed-key)
                METAFEED_KEY="${2:-}"
                shift 2
                ;;
            --deployment-mode)
                DEPLOYMENT_MODE="${2:-}"
                shift 2
                ;;
            --change-ingress-listen-addr)
                MODE='change-ingress-listen-addr'
                shift
                ;;
            --change-ingress-listen-port)
                MODE='change-ingress-listen-port'
                shift
                ;;
            --change-ingress-listen-addr-ipv6)
                MODE='change-ingress-listen-addr-ipv6'
                shift
                ;;
            --ingress-listen-addr)
                INGRESS_LISTEN_ADDR="${2:-}"
                shift 2
                ;;
            --ingress-listen-port)
                INGRESS_LISTEN_PORT="${2:-}"
                shift 2
                ;;
            --ingress-listen-addr-ipv6)
                INGRESS_LISTEN_ADDR_IPV6="${2:-}"
                shift 2
                ;;
            --change-gmp-sshd-enable)
                MODE='change-gmp-sshd-enable'
                shift 1
                ;;
            --change-agent-enable)
                MODE='change-agent-enable'
                shift 1
                ;;
            --agent-enable)
                AGENT_ENABLE="${2:-}"
                shift 2
                ;;
            --change-gvm-api-enable)
                MODE='change-gvm-api-enable'
                shift 1
                ;;
            --gvm-api-enable)
                GVM_API_ENABLE="${2:-}"
                shift 2
                ;;
            --change-openvas-gmp-sshd-listen-addr)
                MODE='change-openvas-gmp-sshd-listen-addr'
                shift 1
                ;;
            --change-openvas-gmp-sshd-listen-addr-ipv6)
                MODE='change-openvas-gmp-sshd-listen-addr-ipv6'
                shift 1
                ;;
            --change-openvas-gmp-sshd-listen-port)
                MODE='change-openvas-gmp-sshd-listen-port'
                shift 1
                ;;
            --change-logging-backend)
                MODE='change-logging-backend'
                shift 1
                ;;
            --change-logging-backend-json-file-max-size)
                MODE='change-logging-backend-json-file-max-size'
                shift 1
                ;;
            --change-logging-backend-json-file-max-file)
                MODE='change-logging-backend-json-file-max-file'
                shift 1
                ;;
            --gmp-sshd-enable)
                GMP_SSHD_ENABLE="${2:-}"
                shift 2
                ;;
            --openvas-gmp-sshd-listen-addr)
                OPENVAS_GMP_SSHD_LISTEN_ADDR="${2:-}"
                shift 2
                ;;
            --openvas-gmp-sshd-listen-addr-ipv6)
                OPENVAS_GMP_SSHD_LISTEN_ADDR_IPV6="${2:-}"
                shift 2
                ;;
            --openvas-gmp-sshd-listen-port)
                OPENVAS_GMP_SSHD_LISTEN_PORT="${2:-}"
                shift 2
                ;;
            --logging-backend)
                LOGGING_BACKEND="${2:-}"
                shift 2
                ;;
            --logging-backend-json-file-max-size)
                LOGGING_BACKEND_JSON_FILE_MAX_SIZE="${2:-}"
                shift 2
                ;;
            --logging-backend-json-file-max-file)
                LOGGING_BACKEND_JSON_FILE_MAX_FILE="${2:-}"
                shift 2
                ;;
            --openvasd-client-ca)
                OPENVASD_CLIENT_CA="${2:-}"
                shift 2
                ;;
            --openvasd-server-cert)
                OPENVASD_SERVER_CERT="${2:-}"
                shift 2
                ;;
            --openvasd-server-key)
                OPENVASD_SERVER_KEY="${2:-}"
                shift 2
                ;;
            --license-file)
                LICENSE_FILE="${2:-}"
                shift 2
                ;;
            --oci-client-cert)
                OCI_TLS_CLIENT_CERT="${2:-}"
                shift 2
                ;;
            --oci-client-key)
                OCI_TLS_CLIENT_KEY="${2:-}"
                shift 2
                ;;
            --init-docker-oci)
                INIT_DOCKER_OCI='y'
                shift 1
                ;;
            --skip-docker-oci)
                INIT_DOCKER_OCI='n'
                shift 1
                ;;
            --force-feed-sync)
                MODE='force-feed-sync'
                shift 1
                ;;
            --change-feed-sync-hour)
                MODE='change-feed-sync-hour'
                shift 1
                ;;
            --feed-sync-force-no-log)
                FEED_SYNC_FORCE_LOG='n'
                shift 1
                ;;
            --feed-sync-hour)
                GREENBONE_FEED_SYNC_JOB_HOUR="${2:-}"
                shift 2
                ;;
            --change-admin-password)
                MODE='change-admin-password'
                shift 1
                ;;
            --admin-password)
                GVMD_ADMIN_PASSWORD="${2:-}"
                shift 2
                ;;
            --update-ingress-certs)
                MODE='update-ingress-certs'
                shift 1
                ;;
            --ingress-server-cert)
                INGRESS_TLS_SERVER_CERT="${2:-}"
                shift 2
                ;;
            --ingress-server-key)
                INGRESS_TLS_SERVER_KEY="${2:-}"
                shift 2
                ;;
            --update-ingress-agent-control-certs)
                MODE='update-ingress-agent-control-certs'
                shift 1
                ;;
            --ingress-agent-control-cert)
                INGRESS_AGENT_CONTROL_CERT="${2:-}"
                shift 2
                ;;
            --ingress-agent-control-key)
                INGRESS_AGENT_CONTROL_KEY="${2:-}"
                shift 2
                ;;
            --update-ingress-cert-redeploy)
                UPDATE_INGRESS_CERT_REDEPLOY='y'
                shift 1
                ;;
            --skip-update-ingress-cert-redeploy)
                UPDATE_INGRESS_CERT_REDEPLOY='n'
                shift 1
                ;;
            --feed-key)
                FEED_KEY="${2:-}"
                shift 2
                ;;
            --feed-mode)
                FEED_MODE="${2:-}"
                shift 2
                ;;
            --ccert-mode)
                CCERT_MODE="${2:-}"
                shift 2
                ;;
            --feed-path)
                FEED_PATH="${2:-}"
                shift 2
                ;;
            --ccert-path)
                CCERT_PATH="${2:-}"
                shift 2
                ;;
            --create-openvasd-cert-tar)
                MODE='create-openvasd-cert-tar'
                shift 1
                ;;
            --create-openvasd-tar)
                MODE='create-openvasd-tar'
                shift 1
                ;;
            --openvasd-tar-with-images)
                OPENVASD_TAR_WITH_IMAGES='y'
                shift 1
                ;;
            --openvasd-load-images-from-tar)
                OPENVASD_LOAD_IMAGES_FROM_TAR='y'
                shift 1
                ;;
            --create-openvasd-certs)
                MODE='create-openvasd-cert'
                shift 1
                ;;
            --get-openvasds)
                MODE='get-openvasds'
                shift 1
                ;;
            --add-openvasd)
                MODE='add-openvasd'
                shift 1
                ;;
            --del-openvasd)
                MODE='del-openvasd'
                shift 1
                ;;
            --cn-openvasd)
                CN_OPENVASD="${2:-}"
                shift 2
                ;;
            --openvasd-uuid)
                OPENVASD_UUID="${2:-}"
                shift 2
                ;;
            --openvasd-port)
                OPENVASD_PORT="${2:-}"
                shift 2
                ;;
            --run)
                MODE='run'
                shift 1
                ;;
            --down)
                MODE='down'
                shift 1
                ;;
            --down-volumes)
                MODE='down-volumes'
                shift 1
                ;;
            --update)
                MODE='update'
                shift 1
                ;;
            --list-versions)
                MODE='list-versions'
                shift 1
                ;;
            --list-local-versions)
                MODE='list-local-versions'
                shift 1
                ;;
            --logs)
                MODE='logs'
                shift 1
                ;;
            --service-name)
                SERVICE_NAME="${2:-}"
                shift 2
                ;;
            --ps)
                MODE='ps'
                shift 1
                ;;
            --support-pkg)
                MODE='support-pkg'
                shift
                ;;
            --encrypt)
                SUPPORT_ENCRYPT='y'
                shift
                ;;
            --dev)
                DEV_STAGE_URL_PREFIX='-dev/dev'
                shift 1
                ;;
            --integration)
                DEV_STAGE_URL_PREFIX='-dev/integration'
                shift 1
                ;;
            --testing)
                DEV_STAGE_URL_PREFIX='-dev/testing'
                shift 1
                ;;
            --staging)
                DEV_STAGE_URL_PREFIX='-dev/staging'
                shift 1
                ;;
            --skip-init-if-exist)
                SKIP_INIT_IF_EXIST='y'
                shift 1
                ;;
            -h|--help)
                show_help
                ;;
            *)
                echo "Error: Unknown argument: $1" >&2
                exit 2
                ;;
        esac
    done
}

# =============================================================================
# run()
# =============================================================================
# Executes the operation selected by MODE.
#
# The function verifies runtime requirements, updates global configuration,
# and dispatches execution to the handler associated with MODE.
#
# The OpenVASD management, administrator password, and feed synchronization
# and scan SSHD change modes require the enterprise-container product.
#
# Arguments:
#   None.
#
# Returns:
#   The dispatched handler's status (show_help for an empty MODE).
#
# Notes:
#   If MODE is empty, show_help is called. Unsupported product-specific modes
#   print a diagnostic and terminate with exit status 1.
run() {
    if [[ "${SUPPORT_ENCRYPT}" == y && "${MODE}" != support-pkg ]]; then
        printf 'Error: --encrypt requires --support-pkg.\n' >&2
        exit 2
    fi
    check_requirements
    update_globals

    case "${MODE}" in
    init)
        init
        ;;
    init-openvasd-tar)
        if [ "${PRODUCT}" == 'enterprise-container' ]; then
            init_openvasd_tar
        else
            echo "Info: Mode ${MODE} not supported for product ${PRODUCT}"
            exit 1
        fi
        ;;
    create-openvasd-tar)
        if [ "${PRODUCT}" == 'enterprise-container' ]; then
            create_openvasd_tar
        else
            echo "Info: Mode ${MODE} not supported for product ${PRODUCT}"
            exit 1
        fi
        ;;
    create-openvasd-cert-tar)
        if [ "${PRODUCT}" == 'enterprise-container' ]; then
            create_openvasd_cert_tar
        else
            echo "Info: Mode ${MODE} not supported for product ${PRODUCT}"
            exit 1
        fi
        ;;
    update)
        artifact_download
        ;;
    run)
        deploy
        ;;
    down)
        compose_down
        ;;
    down-volumes)
        compose_down_volumes
        ;;
    create-openvasd-cert)
        if [ "${PRODUCT}" == 'enterprise-container' ]; then
            create_openvasd_cert
        else
            echo "Info: Mode ${MODE} not supported for product ${PRODUCT}"
            exit 1
        fi
        ;;
    get-openvasds)
        if [ "${PRODUCT}" == 'enterprise-container' ]; then
            get_openvasds
        else
            echo "Info: Mode ${MODE} not supported for product ${PRODUCT}"
            exit 1
        fi
        ;;
    add-openvasd)
        if [ "${PRODUCT}" == 'enterprise-container' ]; then
            add_openvasd
        else
            echo "Info: Mode ${MODE} not supported for product ${PRODUCT}"
            exit 1
        fi
        ;;
    del-openvasd)
        if [ "${PRODUCT}" == 'enterprise-container' ]; then
            del_openvasd
        else
            echo "Info: Mode ${MODE} not supported for product ${PRODUCT}"
            exit 1
        fi
        ;;
    update-ingress-certs)
        update_ingress_certs
        ;;
    update-ingress-agent-control-certs)
        if [ "${PRODUCT}" == 'enterprise-container' ]; then
            update_ingress_certs_agent
        else
            echo "Info: Mode ${MODE} not supported for product ${PRODUCT}"
            exit 1
        fi
        ;;
    change-admin-password)
        if [ "${PRODUCT}" == 'enterprise-container' ]; then
            change_admin_password_scan
        else
            echo "Info: Mode ${MODE} not supported for product ${PRODUCT}"
            exit 1
        fi
        ;;
    force-feed-sync)
        if [ "${PRODUCT}" == 'enterprise-container' ]; then
            force_feed_sync
        else
            echo "Info: Mode ${MODE} not supported for product ${PRODUCT}"
            exit 1
        fi
        ;;
    change-feed-sync-hour)
        if [ "${PRODUCT}" == 'enterprise-container' ]; then
            change_feed_sync_hour
        else
            echo "Info: Mode ${MODE} not supported for product ${PRODUCT}"
            exit 1
        fi
        ;;
    change-domain-name)
        change_domain_name
        ;;
    change-domain-ip)
        if [ "${PRODUCT}" == 'enterprise-container' ]; then
            change_domain_ip
        else
            echo "Info: Mode ${MODE} not supported for product ${PRODUCT}"
            exit 1
        fi
        ;;
    change-ingress-listen-addr)
        change_ingress_setting 'INGRESS_LISTEN_ADDR' "${INGRESS_LISTEN_ADDR}"
        ;;
    change-ingress-listen-port)
        change_ingress_setting 'INGRESS_LISTEN_PORT' "${INGRESS_LISTEN_PORT}"
        ;;
    change-ingress-listen-addr-ipv6)
        change_ingress_setting 'INGRESS_LISTEN_ADDR_IPV6' "${INGRESS_LISTEN_ADDR_IPV6}"
        ;;
    change-gmp-sshd-enable)
        if [ "${PRODUCT}" == 'enterprise-container' ]; then
            change_gmp_sshd_setting 'GMP_SSHD_ENABLE' "${GMP_SSHD_ENABLE}"
        else
            printf 'Error: Scan setting changes require enterprise-container.\n' >&2
            exit 1
        fi
        ;;
    change-agent-enable)
        if [ "${PRODUCT}" == 'enterprise-container' ]; then
            change_agent_enable "${AGENT_ENABLE}"
        else
            printf 'Error: Agent setting changes require enterprise-container.\n' >&2
            exit 1
        fi
        ;;
    change-gvm-api-enable)
        if [ "${PRODUCT}" == 'enterprise-container' ]; then
            change_gvm_api_enable "${GVM_API_ENABLE}"
        else
            printf 'Error: --change-gvm-api-enable requires enterprise-container.\n' >&2
            exit 1
        fi
        ;;
    change-openvas-gmp-sshd-listen-addr)
        if [ "${PRODUCT}" == 'enterprise-container' ]; then
            change_gmp_sshd_setting 'OPENVAS_GMP_SSHD_LISTEN_ADDR' "${OPENVAS_GMP_SSHD_LISTEN_ADDR}"
        else
            printf 'Error: Scan setting changes require enterprise-container.\n' >&2
            exit 1
        fi
        ;;
    change-openvas-gmp-sshd-listen-addr-ipv6)
        if [ "${PRODUCT}" == 'enterprise-container' ]; then
            change_gmp_sshd_setting 'OPENVAS_GMP_SSHD_LISTEN_ADDR_IPV6' "${OPENVAS_GMP_SSHD_LISTEN_ADDR_IPV6}"
        else
            printf 'Error: Scan setting changes require enterprise-container.\n' >&2
            exit 1
        fi
        ;;
    change-openvas-gmp-sshd-listen-port)
        if [ "${PRODUCT}" == 'enterprise-container' ]; then
            change_gmp_sshd_setting 'OPENVAS_GMP_SSHD_LISTEN_PORT' "${OPENVAS_GMP_SSHD_LISTEN_PORT}"
        else
            printf 'Error: Scan setting changes require enterprise-container.\n' >&2
            exit 1
        fi
        ;;
    change-logging-backend)
        change_logging_setting 'LOGGING_BACKEND' "${LOGGING_BACKEND}"
        ;;
    change-logging-backend-json-file-max-size)
        change_logging_setting 'LOGGING_BACKEND_JSON_FILE_MAX_SIZE' "${LOGGING_BACKEND_JSON_FILE_MAX_SIZE}"
        ;;
    change-logging-backend-json-file-max-file)
        change_logging_setting 'LOGGING_BACKEND_JSON_FILE_MAX_FILE' "${LOGGING_BACKEND_JSON_FILE_MAX_FILE}"
        ;;
    change-bridge-ingress-subnet-ipv4)
        change_bridge_subnet 'BRIDGE_INGRESS_SUBNET_IPV4' "${BRIDGE_INGRESS_SUBNET_IPV4}"
        ;;
    change-bridge-ingress-subnet-ipv6)
        change_bridge_subnet 'BRIDGE_INGRESS_SUBNET_IPV6' "${BRIDGE_INGRESS_SUBNET_IPV6}"
        ;;
    change-bridge-backends-subnet-ipv4)
        change_bridge_subnet 'BRIDGE_BACKENDS_SUBNET_IPV4' "${BRIDGE_BACKENDS_SUBNET_IPV4}"
        ;;
    change-bridge-backends-subnet-ipv6)
        change_bridge_subnet 'BRIDGE_BACKENDS_SUBNET_IPV6' "${BRIDGE_BACKENDS_SUBNET_IPV6}"
        ;;
    change-bridge-vi-proxy-subnet-ipv4)
        if [ "${PRODUCT}" == 'security-intelligence' ]; then
            change_bridge_subnet 'BRIDGE_VI_PROXY_SUBNET_IPV4' "${BRIDGE_VI_PROXY_SUBNET_IPV4}"
        else
            echo "Info: Mode ${MODE} not supported for product ${PRODUCT}"
            exit 1
        fi
        ;;
    change-bridge-vi-proxy-subnet-ipv6)
        if [ "${PRODUCT}" == 'security-intelligence' ]; then
            change_bridge_subnet 'BRIDGE_VI_PROXY_SUBNET_IPV6' "${BRIDGE_VI_PROXY_SUBNET_IPV6}"
        else
            echo "Info: Mode ${MODE} not supported for product ${PRODUCT}"
            exit 1
        fi
        ;;
    list-versions)
        list_remote_versions
        ;;
    list-local-versions)
        list_local_versions
        ;;
    logs)
        compose_logs
        ;;
    ps)
        compose_ps
        ;;
    support-pkg)
        support_package "${PWD}" "${SUPPORT_ENCRYPT}"
        ;;
    '')
        show_help
        ;;
    esac
}

# =============================================================================
# update_globals()
# =============================================================================
# Updates product-specific global paths and package URLs.
#
# If PRODUCT is not already set, the function reads it from the PRODUCT file
# in WORKING_DIR and exports the value. It then derives the package URL and
# product-specific certificate, artifact, image, secrets, settings, and resources
# directories.
#
# Arguments:
#   None.
#
# Returns:
#   None.
#
# Exits:
#   1 if PRODUCT is not set and no PRODUCT file exists in WORKING_DIR.
update_globals() {
    if ! [[ " ${PRODUCT_OPTIONS[*]} " =~ " ${PRODUCT} " ]]; then
        if [ -f "${WORKING_DIR}/PRODUCT" ]; then
            export PRODUCT="$(< "${WORKING_DIR}/PRODUCT")"
        else
            echo "Error: No product found at ${WORKING_DIR}/PRODUCT! Please run --init with --product and one of ${PRODUCT_OPTIONS[*]} !"
            exit 1
        fi
    fi
    PRODUCT_URL="packages.greenbone.net/openvas-${PRODUCT}${DEV_STAGE_URL_PREFIX}/${PRODUCT}"
    CERT_DIR_PRODUCT="${CERT_DIR}/${PRODUCT}"
    ARTIFACT_DIR="${WORKING_DIR}/${ARTIFACT_DIR_NAME}/${PRODUCT}"
    IMAGE_DIR="${WORKING_DIR}/${IMAGE_DIR_NAME}/${PRODUCT}"
    SECRETS_DIR="${WORKING_DIR}/${SECRETS_DIR_NAME}/${PRODUCT}"
    SETTINGS_DIR="${WORKING_DIR}/${SETTINGS_DIR_NAME}/${PRODUCT}"
    RESOURCES_DIR="${WORKING_DIR}/${RESOURCES_DIR_NAME}/${PRODUCT}"
}
