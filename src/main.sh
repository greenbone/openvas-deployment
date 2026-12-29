# =============================================================================
# main()
# =============================================================================
# Entry point of the script.
#
# Parses the command-line arguments and then invokes the main execution
# routine based on the selected mode and configuration.
main() {
    if [[ $# == 1 && $1 == --gui ]]; then
        # shellcheck disable=SC2034 # Suppress plaintext passwords during interactive initialization.
        local GUI_ACTIVE=y
        gui_main
        return
    fi
    parse_args "$@"
    run
}

# =============================================================================
# main
# =============================================================================
main "$@"
