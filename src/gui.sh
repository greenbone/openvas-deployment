# =============================================================================
# gui_dialog()
# =============================================================================
# Arguments: dialog options and widget arguments. The session supplies the
# title, optional menu height and cancel label. Only fd 3 goes to gui_reply.
# Returns: 0 for OK, 1 for Back/Escape, 3 for the extra button, otherwise
# the widget's failure status. By default dialog aliases Escape and errors.
gui_dialog() {
    local rows cols
    local -a backdrop=()
    # A non-interactive widget leaves the logo beside the menu. Recheck the
    # terminal on each screen; narrow or non-UTF-8 sessions stay centered.
    if [[ -t 0 && ${gui_menu_height:-} && ${LC_ALL:-${LC_CTYPE:-${LANG:-}}} =~ [Uu][Tt][Ff]-?8 ]] &&
        read -r rows cols < <(stty size 2>/dev/null); then
        gui_logo_layout "${rows}" "${cols}" "${gui_menu_height}" backdrop || return
    fi
    gui_reply=$(DIALOG_OK=0 DIALOG_CANCEL=1 DIALOG_ESC=1 DIALOG_ERROR=2 DIALOG_EXTRA=3 \
        DIALOGRC=<(gui_theme) dialog --output-fd 3 \
        --backtitle "\Zb\Z2OpenVAS\Zn Deployment | ${gui_title}" "${backdrop[@]}" --colors \
        --cancel-label "${gui_cancel:-Back}" \
        "$@" 3>&1 1>&2)
}

# =============================================================================
# gui_choose()
# =============================================================================
# Arguments: $1 - Prompt. Remaining arguments - CLI tags to display using
# GUI_LABELS. Store the selected tag in gui_reply.
# Returns: Dialog status, or 2 for missing choices.
gui_choose() {
    local prompt="${1:?Error: Menu prompt is empty}" key label height=$(( $# - 1 ))
    local -a items=()
    shift
    if (( height == 0 )); then
        printf 'Error: No choices for %s.\n' "${prompt}" >&2
        return 2
    fi
    for key in "$@"; do
        label="${key#change-}"
        label="${GUI_LABELS[${key}]:-${GUI_LABELS[${label}]:-${label//-/ }}}"
        items+=("${key}" "${label^}")
    done
    (( height <= GUI_MENU_MAX_HEIGHT )) || height="${GUI_MENU_MAX_HEIGHT}"
    gui_menu_height="${height}" gui_dialog --no-tags --menu "${prompt}" 0 "${GUI_MENU_WIDTH}" "${height}" "${items[@]}"
}

# =============================================================================
# gui_select_option()
# =============================================================================
# Arguments: $1 - Configured field. $2 - Prompt.
# Returns: Dialog status, or 2 for missing configuration. Only the static
# GUI_FIELD_OPTIONS mapping supplies variable names for the nameref.
gui_select_option() {
    local field="${1:?Error: Field is empty}" label="${2:?Error: Prompt is empty}"
    if [[ -z ${GUI_FIELD_OPTIONS[${field}]-} ]]; then
        printf 'Error: No selection options for %s.\n' "${field}" >&2
        return 2
    fi
    local -n options="${GUI_FIELD_OPTIONS[${field}]}"
    gui_choose "${label}" "${options[@]}"
}

# =============================================================================
# gui_main()
# =============================================================================
# Arguments: None. Open the interactive menu on the current terminal.
# Returns: 1 for missing prerequisites, otherwise the menu's status.
gui_main() {
    if ! command -v dialog >/dev/null; then
        printf '%s\n' 'Error: --gui requires dialog. On Debian: sudo apt install dialog' >&2
        return 1
    fi
    if [[ ! -t 0 || ! -t 1 || ! -t 2 || -z ${TERM:-} || ${TERM} == dumb ]]; then
        printf '%s\n' 'Error: --gui requires an interactive terminal.' >&2
        return 1
    fi
    gui_loop
}

# =============================================================================
# gui_menu_items()
# =============================================================================
# Arguments: $1 - Section or main. $2 - Product. $3 - Mode. $4 - Output array.
# Returns: 0 with ordered tags, 1 for an unsupported workspace or section.
gui_menu_items() {
    local section="${1:?Error: Menu section is empty}" product="${2-}" mode="${3-}"
    local -n entries="${4:?Error: Menu output is empty}"
    local key="${section}:${mode:-${product}}" tags
    if [[ ${section} == main ]]; then
        tags="${GUI_MAIN_MENUS[${product}:${mode}]-}"
    else
        tags="${GUI_MENUS[${key}]-${GUI_MENUS[${section}]-}}"
        tags+=" ${GUI_MENU_EXTENSIONS[${key}]-}"
    fi
    IFS=' ' read -r -a entries <<< "${tags}" || return
    (( ${#entries[@]} > 0 ))
}

# =============================================================================
# gui_loop()
# =============================================================================
# Refresh the workspace between actions. Each action gets an isolated copy
# of the CLI runtime and its own editable form values.
# Arguments: $1 - Workspace (default WORKING_DIR).
#            $2 - Settings subdirectory (default SETTINGS_DIR_NAME).
# Returns: 0 on Exit, nonzero for invalid workspace data or menu failures.
gui_loop() {
    local working_dir="${1-${WORKING_DIR-}}" settings_dir_name="${2-${SETTINGS_DIR_NAME-}}"
    local gui_title gui_reply product mode settings section status
    local -a menu
    if [[ -z ${working_dir} || -z ${settings_dir_name} ]]; then
        printf '%s\n' 'Error: Workspace and settings directory must be nonempty.' >&2
        return 2
    fi

    while true; do
        # The menu must open before --init has created all required settings.
        product=''
        mode=''
        if [[ -f ${working_dir}/PRODUCT ]]; then
            product=$(< "${working_dir}/PRODUCT") || return
        fi
        settings="${working_dir}/${settings_dir_name}/${product}"
        if [[ ${product} == enterprise-container && -f ${settings}/DEPLOYMENT_MODE ]]; then
            mode=$(< "${settings}/DEPLOYMENT_MODE") || return
        fi
        if ! gui_menu_items main "${product}" "${mode}" menu; then
            printf 'Error: Unsupported product or deployment mode in %s.\n' "${working_dir}" >&2
            return 1
        fi
        gui_title="${product:-Not initialized}${mode:+ / ${mode}}"
        gui_cancel=Exit gui_choose "${PWD}" "${menu[@]}" || {
            status=$?
            (( status == 1 )) && return 0
            return "${status}"
        }
        section="${gui_reply}"
        if [[ -n ${GUI_MENUS[${section}]-} ]]; then
            gui_menu_items "${section}" "${product}" "${mode}" menu || return
            gui_choose "${GUI_LABELS[${section}]:-${section^}}" "${menu[@]}" || {
                status=$?
                (( status == 1 )) && continue
                return "${status}"
            }
        fi

        # Handlers call exit and rely on errexit. Testing the subshell in an
        # if/|| would silently disable errexit throughout those handlers.
        set +e
        (
            set -e
            if [[ ${working_dir} != "${WORKING_DIR-}" ]]; then
                set_workspace_paths "${working_dir}"
            fi
            SETTINGS_DIR_NAME="${settings_dir_name}" gui_action "${gui_reply}" "${product}" "${mode}"
        )
        status=$?
        set -e
        if (( status != 0 )); then
            printf '\n\033[1;31mOperation failed (exit %d).\033[0m Press Enter to return. ' "${status}" >&2
            read -r || break
        fi
    done
}

# =============================================================================
# gui_init()
# =============================================================================
# Select deployment mode and credentials and populate initialization fields.
# Arguments: $1 - Product. $2 - Saved mode (empty prompts for a mode).
#            $3, $4 - Required and optional field arrays.
#            $5 - Associative array receiving the chosen deployment mode.
# Returns: 0 on success, 2 for missing configuration, or the dialog status.
gui_init() {
    local product="${1:?Error: Product is empty}" mode="${2-}" profile
    local -a credential_fields=()
    local -n init_required="${3-required_fields}" init_optional="${4-optional_fields}"
    local -n init_values="${5-values}"
    if [[ ${product} == enterprise-container ]]; then
        if [[ -z ${mode} ]]; then
            gui_select_option deployment-mode 'Deployment mode' || return
            mode="${gui_reply}"
        fi
        # shellcheck disable=SC2034 # Output through the caller's associative array.
        init_values['deployment-mode']="${mode}"
    fi
    profile="${product}:${mode}"
    IFS=' ' read -r -a init_required <<< "${GUI_INIT_REQUIRED[${profile}]-}" || return 2
    IFS=' ' read -r -a init_optional <<< "${GUI_INIT_OPTIONAL[${profile}]-}" || return 2
    (( ${#init_required[@]} && ${#init_optional[@]} )) || return 2
    gui_choose 'Registry credentials' "${GUI_CREDENTIAL_OPTIONS[@]}" || return
    [[ -n ${gui_reply} ]] || return 2
    IFS=' ' read -r -a credential_fields <<< "${GUI_CREDENTIAL_FIELDS[${gui_reply}]-}" || return 2
    (( ${#credential_fields[@]} )) || return 2
    init_required=("${credential_fields[@]}" "${init_required[@]}")
}

# =============================================================================
# gui_version()
# =============================================================================
# Arguments: $1 - Version source (local or remote). $2 - Stage (production).
# Returns: 0 with gui_reply set, 1 for Back or invalid input, or dialog error.
# Keep manual entry available when listing fails. Registry changes stay local.
gui_version() {
    local source="${1:?Error: Version source is empty}" stage="${2-${GUI_DEFAULTS[stage]}}" versions version
    local -a choices=("${GUI_DEFAULTS[version]}")
    if [[ ${source} == remote ]]; then
        # Browsing one stage must not change the stage eventually submitted.
        versions=$(
            if [[ ${stage} != "${GUI_DEFAULTS[stage]}" ]]; then
                parse_args "--${stage}" || exit "$?"
            fi
            update_globals || exit "$?"
            list_remote_versions
        ) || {
            gui_dialog --msgbox 'Could not list remote versions. Check OCI credentials and registry access, or enter a version manually.' \
                0 "${GUI_INPUT_WIDTH}" || return
            versions=''
        }
    else
        versions=$(list_local_versions 2>/dev/null) || versions=''
    fi
    while IFS= read -r version; do
        [[ -z ${version} ]] || choices+=("${version}")
    done <<< "${versions}"
    gui_choose "Select a ${source} version" "${choices[@]}" manual || return
    if [[ ${gui_reply} == manual ]]; then
        gui_dialog --inputbox 'Version (e.g. 1.2.3)' 0 0 || return
        gui_reply=$(normalize_semver "${gui_reply}") || {
            gui_dialog --msgbox 'Invalid version. Use SemVer, e.g. 1.2.3.' 0 0 || return
            return 1
        }
    fi
}

# =============================================================================
# gui_edit()
# =============================================================================
# Arguments: $1 - Field. $2 - Label. $3 - Version source (local).
#            $4 - Associative array to edit (values).
#            $5 - Default hour (GREENBONE_FEED_SYNC_JOB_HOUR, then 3).
# Returns: 0 after updating the field, 1 for Back or rejected input, or
# the widget error. Changing the registry stage resets the selected version.
gui_edit() {
    local key="${1:?Error: Field is empty}" label="${2:?Error: Field label is empty}"
    local source="${3-${GUI_VERSION_SOURCES[default]}}"
    local -n edited="${4-values}"
    local greenbone_feed_sync_job_hour="${5-${GREENBONE_FEED_SYNC_JOB_HOUR-3}}"
    local old="${edited[${key}]-}" password
    local field_type="${GUI_FIELD_TYPES[${key}]-text}"
    [[ -z ${GUI_FIELD_OPTIONS[${key}]-} ]] || field_type=selection
    case "${field_type}" in
        version) gui_version "${source}" "${edited[stage]-${GUI_DEFAULTS[stage]}}" || return ;;
        selection)
            gui_select_option "${key}" "${label}" || return
            if [[ ${key} == stage && ${gui_reply} != "${old}" ]]; then
                edited[version]="${GUI_DEFAULTS[version]}"
            fi
            ;;
        flag) gui_choose "${label}" "${GUI_YES_NO_OPTIONS[@]}" || return ;;
        password)
            gui_dialog --insecure --passwordbox 'New administrator password' 0 0 || return
            password="${gui_reply}"
            gui_dialog --insecure --passwordbox 'Confirm password' 0 0 || return
            if [[ ${password} != "${gui_reply}" ]]; then
                gui_dialog --msgbox 'Passwords do not match.' 0 0 || return
                return 1
            fi
            ;;
        file)
            gui_dialog --title "${label}" --fselect "${old:-${PWD}/}" "${GUI_FILE_HEIGHT}" "${GUI_FILE_WIDTH}" || return
            if [[ -n ${gui_reply} && ( ! -f ${gui_reply} || ! -s ${gui_reply} ) ]]; then
                gui_dialog --msgbox 'Select a nonempty file.' 0 0 || return
                return 1
            fi
            ;;
        hour)
            gui_dialog --rangebox 'Daily synchronization hour' 0 "${GUI_RANGE_WIDTH}" 0 23 \
                "${old:-${greenbone_feed_sync_job_hour}}" || return ;;
        *) gui_dialog --inputbox "${label}" 0 "${GUI_INPUT_WIDTH}" "${old}" || return ;;
    esac
    # Catch common input errors before initialization starts writing files.
    if [[ -n ${gui_reply} ]] && ! (gui_validate "${key}" "${gui_reply}") >/dev/null 2>&1; then
        gui_dialog --msgbox "Invalid value for ${label}." 0 0 || return
        return 1
    fi
    edited["${key}"]="${gui_reply}"
}

# =============================================================================
# gui_validate()
# =============================================================================
# Arguments: $1 - Field name. $2 - Nonempty candidate value.
# Returns: 0 if accepted, 1 if rejected, 2 for missing inputs. Run in a
# subshell because the shared CLI validators may exit on invalid input.
gui_validate() {
    local field="${1-}" value="${2-}"
    [[ -n ${field} && -n ${value} ]] || return 2
    case "${GUI_FIELD_TYPES[${field}]-text}" in
        hostname) validate_domain_name "${value}" invalid ;;
        ip) validate_domain_ip "${value}" invalid ;;
        port) validate_port "${value}" invalid ;;
        ipv4) ipv4_valid "${value}" ;;
        ipv6) ipv6_valid "${value}" ;;
        cidr) validate_bridge_cidr "${value}" "${field##*-}" invalid ;;
        file) [[ ${value} == *"${GUI_FILE_EXTENSIONS[${field}]-}" ]] ;;
    esac
}

# =============================================================================
# gui_field_enabled()
# =============================================================================
# Arguments: $1 - Action. $2 - Field. $3 - Form values array (values).
# Returns: 0 for an unconditional field or a matching dependency, 1 otherwise.
gui_field_enabled() {
    local action="${1:?Error: Action is empty}" field="${2:?Error: Field is empty}"
    local -n state="${3-values}"
    local rule="${GUI_FIELD_DEPENDENCIES[${action}:${field}]-}"
    [[ -z ${rule} || ${state[${rule%%=*}]-} == "${rule#*=}" ]]
}

# =============================================================================
# gui_form()
# =============================================================================
# Review the action without including passwords in arguments or summaries.
# Arguments: $1 - Action. $2 - Button. $3 - Instructions.
#            $4, $5 - Required and optional field arrays.
#            $6 - Associative array to edit (values).
# Returns: 0 on Apply or for actions without fields, 1 on Back, else an error.
gui_form() {
    local action="${1:?Error: Action is empty}" button="${2:?Error: Button is empty}" note="${3-}"
    local -n required="${4-required_fields}" optional="${5-optional_fields}" inputs="${6-values}"
    local title source="${GUI_VERSION_SOURCES[${action}]-${GUI_VERSION_SOURCES[default]}}"
    local field label value selected='' height prefix status position
    local -a items
    (( ${#required[@]} + ${#optional[@]} )) || return 0
    title="${GUI_LABELS[${action}]:-${action//-/ }}"
    while true; do
        items=()
        position=0
        for field in "${required[@]}" "${optional[@]}"; do
            (( ++position ))
            gui_field_enabled "${action}" "${field}" "${!inputs}" || continue
            label="${GUI_LABELS[${field}]:-${field//-/ }}"
            value="${inputs[${field}]:--}"
            if (( position <= ${#required[@]} )) && [[ -z ${inputs[${field}]-} ]]; then
                value='(required)'
            fi
            [[ ${GUI_FIELD_TYPES[${field}]-} != password || -z ${inputs[${field}]-} ]] || value='********'
            [[ ${field} != version || ${value} != "${GUI_DEFAULTS[version]}" ]] || value="Latest ${source}"
            printf -v label '%-*s %s' "${GUI_FIELD_LABEL_WIDTH}" "${label^}" "${value}"
            items+=("${field}" "${label}")
        done
        height=$(( ${#items[@]} / 2 ))
        (( height <= GUI_FORM_MAX_HEIGHT )) || height="${GUI_FORM_MAX_HEIGHT}"
        if gui_menu_height="${height}" gui_dialog --title "${title^}" --no-tags --default-item "${selected}" \
            --ok-label Edit --extra-button --extra-label "${button}" \
            --menu "${note}" 0 "${GUI_MENU_WIDTH}" "${height}" "${items[@]}"; then
            selected="${gui_reply}"
            label="${GUI_LABELS[${selected}]:-${selected//-/ }}"
            gui_edit "${selected}" "${label}" "${source}" "${!inputs}" || {
                status=$?
                (( status == 1 )) || return "${status}"
            }
            continue
        else
            status=$?
            (( status == 3 )) || return "${status}"
        fi
        for field in "${required[@]}"; do
            gui_field_enabled "${action}" "${field}" "${!inputs}" || continue
            if [[ -z ${inputs[${field}]-} ]]; then
                selected="${field}"
                gui_dialog --msgbox "Required: ${field//-/ }" 0 0 || return
                continue 2
            fi
        done
        if [[ ${inputs[feed-sync-hour]-} && ! ${inputs[feed-sync-hour]} =~ ^([0-9]|1[0-9]|2[0-3])$ ]]; then
            gui_dialog --msgbox 'Select a feed synchronization hour between 0 and 23.' 0 0 || return
            continue
        fi
        for prefix in "${GUI_FIELD_PAIRS[@]}"; do
            if [[ -n ${inputs[${prefix}-cert]-} && -z ${inputs[${prefix}-key]-} ||
                  -n ${inputs[${prefix}-key]-} && -z ${inputs[${prefix}-cert]-} ]]; then
                gui_dialog --msgbox "Supply both the ${prefix//-/ } certificate and key." 0 0 || return
                continue 2
            fi
        done
        return 0
    done
}

# =============================================================================
# gui_prepare_action()
# =============================================================================
# Configure fields and prompts without changing CLI configuration.
# Arguments: $1 - Action. $2 - Product. $3 - Saved mode or empty.
#            $4, $5 - Required and optional field arrays.
#            $6 - Form metadata (button and note). $7 - Form values.
# Returns: 0 on success or the status of an initialization prompt.
gui_prepare_action() {
    local action="${1:?Error: Action is empty}" product="${2:?Error: Product is empty}" mode="${3-}"
    local -n required="${4-required_fields}" optional="${5-optional_fields}" metadata="${6-form}"
    local field='' note=default
    if [[ ${action} == change-* ]]; then
        field="${action#change-}"
        note=change
    fi
    if [[ ${action} == init ]]; then
        gui_init "${product}" "${mode}" "${!required}" "${!optional}" "${7-values}" || return
    else
        IFS=' ' read -r -a required <<< "${GUI_REQUIRED_ARGS[${action}]-${field}}" || return 2
        IFS=' ' read -r -a optional <<< "${GUI_OPTIONAL_ARGS[${action}:${mode}]-${GUI_OPTIONAL_ARGS[${action}]-}}" || return 2
    fi
    # shellcheck disable=SC2034 # Return both labels to the caller via nameref.
    metadata=([button]="${GUI_BUTTONS[${action}]-Apply}" [note]="${GUI_NOTES[${action}]-${GUI_NOTES[${note}]}}")
}

# =============================================================================
# gui_confirm()
# =============================================================================
# Arguments: $1 - Action. $2 - Scanner UUID (required only for removal).
# Returns: 0 to proceed, 1 to cancel, otherwise a dialog error.
gui_confirm() {
    local action="${1:?Error: Action is empty}" scanner_uuid="${2-}"
    local confirmation="${GUI_CONFIRMATIONS[${action}]-}" message="${GUI_CONFIRMATION_MESSAGES[${action}]-}"
    [[ -n ${confirmation} ]] || return 0
    [[ -n ${message} ]] || return 2
    case "${confirmation}" in
        delete)
            gui_dialog --inputbox "${message}" 0 "${GUI_DELETE_WIDTH}" || return
            [[ ${gui_reply} == DELETE ]] ;;
        yesno) gui_dialog --defaultno --yesno "${message}" 0 "${GUI_INPUT_WIDTH}" ;;
        scanner)
            if [[ -z ${scanner_uuid} ]]; then
                printf '%s\n' 'Error: Scanner UUID is empty.' >&2
                return 2
            fi
            gui_dialog --defaultno --yesno "${message} ${scanner_uuid}?" 0 "${GUI_INPUT_WIDTH}" ;;
        *) return 2 ;;
    esac
}

# =============================================================================
# gui_build_args()
# =============================================================================
# Build an argument array without modifying CLI runtime variables.
# Arguments: $1 - Action. $2 - Input associative array name.
#            $3 - Output array name. Remaining arguments - Ordered field names.
# Returns: 0 on success, 2 for missing inputs. Blank fields keep CLI defaults.
gui_build_args() {
    local action="${1-}" field value flag
    if [[ -z ${action} || -z ${2-} || -z ${3-} ]]; then
        printf '%s\n' 'Error: Expected an action, input values and an output array.' >&2
        return 2
    fi
    local -n inputs="${2}" output_args="${3}"
    shift 3
    output_args=("--${action}")
    if [[ -n ${inputs[deployment-mode]-} ]]; then
        output_args+=(--deployment-mode "${inputs[deployment-mode]}")
    fi
    for field in "$@"; do
        value="${inputs[${field}]-}"
        [[ -n ${value} ]] || continue
        gui_field_enabled "${action}" "${field}" "${!inputs}" || continue
        if [[ ${GUI_FIELD_TYPES[${field}]-} == flag ]]; then
            case "${value}" in
                yes) flag="${GUI_TRUE_FLAGS[${field}]-}" ;;
                no)  flag="${GUI_FALSE_FLAGS[${field}]-}" ;;
                *) return 2 ;;
            esac
            [[ -z ${flag} ]] || output_args+=("${flag}")
        elif [[ ${field} == stage ]]; then
            [[ ${value} == "${GUI_DEFAULTS[stage]}" ]] || output_args+=("--${value}")
        elif [[ ${field} == version ]]; then
            [[ ${value} == "${GUI_DEFAULTS[version]}" ]] || output_args+=(--version "${value}")
        else
            output_args+=("--${field}" "${value}")
        fi
    done
}

# =============================================================================
# gui_action()
# =============================================================================
# Arguments: $1 - Action. $2 - Product (empty prompts for one).
#            $3 - Saved mode (empty for a new workspace).
# Returns: 0 on success or cancellation. Run unconditionally in the strict
# action subshell so handler failures and exit calls propagate to gui_loop.
# Side effects: Configures the CLI and runs the selected deployment operation.
gui_action() {
    local action="${1:?Error: Action is empty}" product="${2-}" mode="${3-}" status field setting
    local -a required_fields=() optional_fields=() args=()
    local -A form=() values=()
    [[ ${action} != gui-help ]] || show_help
    for field in "${!GUI_DEFAULTS[@]}"; do
        values["${field}"]="${GUI_DEFAULTS[${field}]}"
    done

    if [[ -z ${product} ]]; then
        gui_select_option product 'Product' || {
            status=$?
            (( status == 1 )) && return 0
            return "${status}"
        }
        product="${gui_reply}"
    fi
    parse_args --product "${product}"
    update_globals
    gui_prepare_action "${action}" "${product}" "${mode}" required_fields optional_fields form values || {
        status=$?
        (( status == 1 )) && return 0
        return "${status}"
    }

    # Only settings editors need the validated CLI globals. Keep initialization
    # and version management available when an upgrade adds required settings.
    if [[ ${action} == change-* ]]; then
        field="${required_fields[0]}"
        if [[ ${GUI_FIELD_TYPES[${field}]-} != password ]]; then
            load_settings "${product}"
            setting="${field^^}"
            setting="${GUI_SETTING_NAMES[${field}]-${setting//-/_}}"
            values["${field}"]="${!setting-}"
        fi
    fi

    mode="${values[deployment-mode]-${mode}}"
    gui_title="${product}${mode:+ / ${mode}}"
    if gui_form "${action}" "${form[button]}" "${form[note]}" required_fields optional_fields values &&
        gui_confirm "${action}" "${values[openvasd-uuid]-}"; then
        gui_build_args "${action}" values args "${required_fields[@]}" "${optional_fields[@]}" || return
    else
        status=$?
        (( status == 1 )) && return 0
        return "${status}"
    fi

    # The CLI has only a negative flag. Keep the positive override local to
    # this invocation of parse_args and run, including force_feed_sync.
    local FEED_SYNC_FORCE_LOG="${FEED_SYNC_FORCE_LOG-}"
    if [[ ${values[follow-logs]} == yes ]]; then
        FEED_SYNC_FORCE_LOG=y
    fi
    parse_args "${args[@]}"
    run
    printf '\n\033[1;32mDone.\033[0m Press Enter to return to the menu. '
    # EOF while dismissing the success message does not change run's result.
    IFS= read -r || return 0
}
