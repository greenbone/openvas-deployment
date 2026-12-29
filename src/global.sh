# =============================================================================
#  OpenVAS Deployment Script
# =============================================================================
#  This script is for demo purposes until our deployment tool
#  supports this product!
# =============================================================================

# Global Static
DOCKER_CERTS='/etc/docker/certs.d/packages.greenbone.net'
STORE_DIR_NAME='product'
LOG_DIR_NAME='log'
LOG_DIR_DOCKER_NAME='docker'
LOG_DIR_SUPPORT_PACKAGE_NAME='support_package'
DOCKER_COMMAND_LOG_NAME='command.log'
CERT_DIR_NAME='certs'
CERT_DIR_OCI_NAME='oci'
ARTIFACT_DIR_NAME='artifacts'
IMAGE_DIR_NAME='images'
SECRETS_DIR_NAME='secrets'
SETTINGS_DIR_NAME='settings'
RESOURCES_DIR_NAME='resources'
PRODUCT_OPTIONS=('enterprise-container' 'security-intelligence')
DEPLOYMENT_MODE_OPTIONS=('scan' 'openvasd')
FEED_MODE_OPTIONS=('volume' 'service')
CCERT_MODE_OPTIONS=('ca' 'cert')
LOGGING_BACKEND_OPTIONS=('default' 'json' 'journald')
GVMD_CONTAINER='enterprise-container-scan-gvmd-1'
GVMD_CONTAINER_UID='1001'

# Global
PRODUCT=''
DEV_STAGE_URL_PREFIX=''
PRODUCT_URL="packages.greenbone.net/openvas-${PRODUCT}${DEV_STAGE_URL_PREFIX}/${PRODUCT}"

# =============================================================================
# set_workspace_paths()
# =============================================================================
# Set the workspace and its product-independent log and certificate paths.
# Arguments: $1 - Required workspace directory. No files are created.
# Product-specific paths are refreshed by update_globals after product selection.
set_workspace_paths() {
    WORKING_DIR="${1:?Error: Working directory is empty}"
    LOG_DIR="${WORKING_DIR}/${LOG_DIR_NAME}"
    LOG_DIR_DOCKER="${LOG_DIR}/${LOG_DIR_DOCKER_NAME}"
    LOG_DIR_SUPPORT_PACKAGE="${LOG_DIR}/${LOG_DIR_SUPPORT_PACKAGE_NAME}"
    DOCKER_COMMAND_LOG="${LOG_DIR_DOCKER}/${DOCKER_COMMAND_LOG_NAME}"
    CERT_DIR="${WORKING_DIR}/${CERT_DIR_NAME}"
    CERT_DIR_OCI="${CERT_DIR}/${CERT_DIR_OCI_NAME}"
}

WORKING_DIR="$(pwd)/${STORE_DIR_NAME}"
set_workspace_paths "${WORKING_DIR}"
CERT_DIR_PRODUCT="${CERT_DIR}/${PRODUCT}"
ARTIFACT_DIR="${WORKING_DIR}/${ARTIFACT_DIR_NAME}/${PRODUCT}"
IMAGE_DIR="${WORKING_DIR}/${IMAGE_DIR_NAME}/${PRODUCT}"
SECRETS_DIR="${WORKING_DIR}/${SECRETS_DIR_NAME}/${PRODUCT}"
SETTINGS_DIR="${WORKING_DIR}/${SETTINGS_DIR_NAME}/${PRODUCT}"
RESOURCES_DIR="${WORKING_DIR}/${RESOURCES_DIR_NAME}/${PRODUCT}"

# Runtime
MODE=''
# shellcheck disable=SC2034 # Read by args.sh in the assembled script.
SUPPORT_ENCRYPT='n'
VERSION=''
VERSION_EXPLICIT='n'
FEED_KEY='None'
FEED_MODE='volume'
CCERT_MODE='ca'
FEED_PATH=''
CCERT_PATH=''
CN_OPENVASD=''
OPENVASD_PORT=''
OPENVASD_UUID=''
INGRESS_TLS_SERVER_CERT=''
INGRESS_TLS_SERVER_KEY=''
INGRESS_AGENT_CONTROL_CERT=''
INGRESS_AGENT_CONTROL_KEY=''
OCI_TLS_CLIENT_CERT=''
OCI_TLS_CLIENT_KEY=''
INIT_DOCKER_OCI=''
SKIP_INIT_IF_EXIST=''
DEPLOYMENT_MODE='scan'
OPENVASD_TAR_WITH_IMAGES='n'
OPENVASD_LOAD_IMAGES_FROM_TAR='n'
OPENVASD_CLIENT_CA=''
OPENVASD_SERVER_CERT=''
OPENVASD_SERVER_KEY=''
GVMD_ADMIN_PASSWORD=''
GREENBONE_FEED_SYNC_JOB_HOUR='3'
declare -A LICENSE_DATA
LICENSE_FILE=''
SERVICE_NAME=''
FEED_SYNC_FORCE_LOG=''
METAFEED_CERT=''
METAFEED_KEY=''
DOMAIN_NAME=''
DOMAIN_IP=''
UPDATE_INGRESS_CERT_REDEPLOY=''
BRIDGE_INGRESS_SUBNET_IPV4=''
BRIDGE_INGRESS_SUBNET_IPV6=''
BRIDGE_BACKENDS_SUBNET_IPV4=''
BRIDGE_BACKENDS_SUBNET_IPV6=''
BRIDGE_VI_PROXY_SUBNET_IPV4=''
BRIDGE_VI_PROXY_SUBNET_IPV6=''
LOGGING_BACKEND=''
LOGGING_BACKEND_JSON_FILE_MAX_SIZE=''
LOGGING_BACKEND_JSON_FILE_MAX_FILE=''
GMP_SSHD_ENABLE=''
AGENT_ENABLE=''
GVM_API_ENABLE=''
OPENVAS_GMP_SSHD_LISTEN_ADDR=''
OPENVAS_GMP_SSHD_LISTEN_ADDR_IPV6=''
OPENVAS_GMP_SSHD_LISTEN_PORT=''
INGRESS_LISTEN_ADDR=''
INGRESS_LISTEN_PORT=''
INGRESS_LISTEN_ADDR_IPV6=''
