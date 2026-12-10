# =============================================================================
# init_secrets_agent()
# =============================================================================
# Initializes the secrets required by the OpenVAS agent service.
#
# Generates missing or empty database passwords and the Agent Control user
# token secret in the specified directory, preserving existing nonempty values.
#
# Arguments:
#   $1  Optional path to the secrets directory. If omitted, SECRETS_DIR is used.
#
# Returns:
#   None.
init_secrets_agent() {
    local secrets_dir="${1:-$SECRETS_DIR}"

    init_secret "OPENVAS_AGENT_CONTROL_DB_PASSWORD" gen_password "${secrets_dir}"
    init_secret "OPENVAS_SKIRON_DB_PASSWORD" gen_password "${secrets_dir}"
    init_secret "OPENVAS_AGENT_CONTROL_USER_TOKEN_SECRET" gen_agent_control_user_token_secret "${secrets_dir}"
}

# =============================================================================
# load_secrets_agent()
# =============================================================================
# Loads the secrets required by the OpenVAS agent service into the environment.
#
# Reads the database passwords and the Agent Control user token secret from the
# specified directory and exports them under their corresponding names.
#
# Arguments:
#   $1  Optional path to the secrets directory. If omitted, SECRETS_DIR is used.
#
# Returns:
#   None.
load_secrets_agent() {
    local secrets_dir="${1:-$SECRETS_DIR}"

    load_secret "OPENVAS_AGENT_CONTROL_DB_PASSWORD" "OPENVAS_AGENT_CONTROL_DB_PASSWORD" "${secrets_dir}"
    load_secret "OPENVAS_SKIRON_DB_PASSWORD" "OPENVAS_SKIRON_DB_PASSWORD" "${secrets_dir}"
    load_secret "OPENVAS_AGENT_CONTROL_USER_TOKEN_SECRET" "OPENVAS_AGENT_CONTROL_USER_TOKEN_SECRET" "${secrets_dir}"
}
