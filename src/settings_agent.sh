# =============================================================================
# init_settings_agent()
# =============================================================================
# Validates and initializes DOMAIN_NAME, DOMAIN_IP, and AGENT_ENABLE.
#
# The settings directory must already exist. Nonempty setting files are
# preserved; missing or empty files are initialized, all with mode 0600.
# This only persists settings; it does not deploy the agent.
#
# Arguments:
#   $1
#     Domain name.
#     Unset/empty input defaults to DOMAIN_NAME.
#
#   $2
#     Domain IP address.
#     Unset/empty input defaults to DOMAIN_IP.
#
#   $3
#     Settings directory.
#     Unset/empty input defaults to SETTINGS_DIR.
#
#   $4
#     Agent enable flag. Unset/empty inputs default to AGENT_ENABLE, then true.
#     Only literal lowercase true or false is accepted.
#
# Returns:
#   The final init_setting status; I/O failures follow strict-shell behavior.
#
# Exits:
#   1 for missing/invalid domain inputs or an invalid selector, before writes.
init_settings_agent() {
    local domain_name="${1:-$DOMAIN_NAME}"
    local domain_ip="${2:-$DOMAIN_IP}"
    local settings_dir="${3:-$SETTINGS_DIR}"
    local agent_enable="${4:-${AGENT_ENABLE:-true}}"


    if ! [ "${domain_name}" ]; then
        echo "Error: Domain name not set! Run --init with --domain-name!"
        exit 1
    fi

    if ! [ "${domain_ip}" ]; then
        echo "Error: Domain ip not set! Run --init with --domain-ip!"
        exit 1
    fi

    validate_domain_ip "${domain_ip}" 'Error: Invalid domain IP address.'
    validate_domain_name "${domain_name}" 'Error: Invalid domain name.'
    validate_boolean "${agent_enable}" 'Error: AGENT_ENABLE must be true or false.'

    init_setting "DOMAIN_NAME" "${domain_name}" "${settings_dir}"
    init_setting "DOMAIN_IP" "${domain_ip}" "${settings_dir}"
    init_setting "AGENT_ENABLE" "${agent_enable}" "${settings_dir}"
}

# =============================================================================
# load_settings_agent()
# =============================================================================
# Loads and exports DOMAIN_NAME, DOMAIN_IP, and AGENT_ENABLE. All three files
# are required; domain name and IP syntax are checked before the boolean.
#
# Arguments:
#   $1
#     Settings directory. Unset/empty input defaults to SETTINGS_DIR.
#
# Returns:
#   0 on success.
#
# Exits:
#   1 for missing/empty files or invalid persisted values.
#
# Side effects:
#   Exports may occur before a later failure. No settings are written.
load_settings_agent() {
    local settings_dir="${1:-$SETTINGS_DIR}"

    load_setting "DOMAIN_NAME" "DOMAIN_NAME" "${settings_dir}"
    load_setting "DOMAIN_IP" "DOMAIN_IP" "${settings_dir}"
    load_setting "AGENT_ENABLE" "AGENT_ENABLE" "${settings_dir}"

    validate_domain_name "${DOMAIN_NAME}" 'Error: Invalid domain name.'
    validate_domain_ip "${DOMAIN_IP}" 'Error: Invalid domain IP address.'
    validate_boolean "${AGENT_ENABLE}" 'Error: AGENT_ENABLE must be true or false.'
}

# =============================================================================
# change_agent_enable()
# =============================================================================
# Overwrites only AGENT_ENABLE in the selected directory with mode 0600.
#
# Requires persisted DEPLOYMENT_MODE to be scan, regardless of CLI overrides.
# Product eligibility is checked by the dispatcher, not this helper.
# This does not apply settings, deploy the agent, or remove data.
#
# Arguments:
#   $1
#     Required enable value: literal lowercase true or false; no default.
#   $2
#     Settings directory. Unset/empty input defaults to SETTINGS_DIR.
#
# Returns:
#   The final echo status; I/O failures follow strict-shell behavior.
#
# Exits:
#   1 for an invalid selector, missing/empty mode file, or non-scan mode,
#   before writes.
#
# Outputs:
#   Separate --run advice on stdout after saving.
change_agent_enable() {
    local agent_enable="${1-}"
    local settings_dir="${2:-$SETTINGS_DIR}"
    local persisted_deployment_mode

    validate_boolean "${agent_enable}" 'Error: AGENT_ENABLE must be true or false.'

    load_setting DEPLOYMENT_MODE persisted_deployment_mode "${settings_dir}"
    if [ "${persisted_deployment_mode}" != scan ]; then
        printf 'Error: Agent setting changes require scan deployment mode.\n' >&2
        exit 1
    fi

    init_setting AGENT_ENABLE "${agent_enable}" "${settings_dir}" y
    echo "Info: To apply the change, please run ${0} --run."
}
