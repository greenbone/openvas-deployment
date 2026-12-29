declare -ir GUI_LOGO_MIN_COLS=112 GUI_LOGO_MIN_ROWS=24
declare -ir GUI_LOGO_LARGE_COLS=128 GUI_LOGO_LARGE_ROWS=30
declare -ir GUI_LOGO_WIDTH=34 GUI_LOGO_HEIGHT=19 GUI_LOGO_GAP=4
declare -ir GUI_LOGO_LARGE_WIDTH=50 GUI_LOGO_LARGE_HEIGHT=28

# =============================================================================
# gui_logo_layout()
# =============================================================================
# Arguments: $1, $2 - Terminal rows and columns. $3 - Visible menu entries.
#            $4 - Output array for dialog. $5 - Menu width (GUI_MENU_WIDTH).
# Returns: 0 with an empty array on small terminals or with a non-interactive
# logo and the menu position. Rendering errors must never signal Back (1).
gui_logo_layout() {
    local rows="${1:?Error: Missing rows}" cols="${2:?Error: Missing columns}"
    local menu_height="${3:?Error: Missing menu height}" gui_menu_width="${5-${GUI_MENU_WIDTH}}"
    local -n layout="${4:?Error: Missing layout output}"
    local width="${GUI_LOGO_WIDTH}" height="${GUI_LOGO_HEIGHT}" left logo status
    layout=()
    (( rows >= GUI_LOGO_MIN_ROWS && cols >= GUI_LOGO_MIN_COLS )) || return 0
    if (( rows >= GUI_LOGO_LARGE_ROWS && cols >= GUI_LOGO_LARGE_COLS &&
          cols >= GUI_LOGO_LARGE_WIDTH + GUI_LOGO_GAP + gui_menu_width )); then
        width="${GUI_LOGO_LARGE_WIDTH}"
        height="${GUI_LOGO_LARGE_HEIGHT}"
    fi
    (( cols >= width + GUI_LOGO_GAP + gui_menu_width )) || return 0
    left=$(( (cols - width - GUI_LOGO_GAP - gui_menu_width) / 2 ))
    logo=$(gui_logo "${width}") || {
        status=$?
        (( status == 1 )) && return 2
        return "${status}"
    }
    # Allow eight rows for the menu frame, prompt and buttons.
    # shellcheck disable=SC2034 # Return dialog arguments through the nameref.
    layout=(--colors --no-lines --no-collapse --keep-window
        --begin "$(( (rows - height) / 2 ))" "${left}"
        --infobox "${logo}" "${height}" "${width}"
        --and-widget --begin "$(( (rows - menu_height - 8) / 2 ))" "$((left + width + GUI_LOGO_GAP))")
}

# =============================================================================
# gui_logo()
# =============================================================================
# Arguments: $1 - Logo panel width. Returns: cat's status. Writes art to stdout.
# Adapted from https://www.greenbone.net/wp-content/uploads/greenbone-symbol-2025.png
# Each Braille cell represents 2 x 4 dots of the symbol's silhouette.
gui_logo() {
    local width="${1-${GUI_LOGO_WIDTH}}"
    if [[ ${width} == "${GUI_LOGO_LARGE_WIDTH}" ]]; then
        cat <<'LOGO'
\Z2                          ⣾⣶⣄⡀
                ⢰⣤⡀      ⢰⣿⣿⣿⣿⣦⡀
                ⣿⣿⣿⣶⣄    ⣼⣿⣿⣿⣿⣿⣷⡄
                ⣿⣿⣿⣿⣿⣧  ⢠⣿⣿⣿⣿⣿⣿⣿⣿⡄
                ⣿⣿⣿⣿⡿⠋ ⢀⣼⣿⣿⣿⣿⣿⣿⣿⣿⣷⡀
               ⢸⣿⡿⠛⠁ ⣠⣶⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣷⣦⡀
               ⠸⠋ ⢀⣴⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣶⣄
                ⢠⣶⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣷⡀
              ⢀⣴⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣆
            ⢀⣴⣿⣿⣿⣿⠟⠁ ⠈⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣧
           ⣴⣿⣿⣿⣿⡟⠁   ⣠⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣧
         ⣠⣾⣿⣿⣿⣿⣿⣄⣀⣀⣠⣾⣿⣿⣿⣿⣿⡿⠿⣻⣿⣿⣿⣿⣿⡟⠿⢿⣿⣿⣿⣿⣿⣿⣿⣿⣇
       ⣠⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡿⢋⣴⣿⣿⣿⣿⣿⣿⣿⣿⣦⡀⠈⠻⣿⣿⣿⣿⣿⣿⣿
     ⢀⣼⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠋ ⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣆ ⠈⢿⣿⣿⣿⣿⡏
   ⢀⣴⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿  ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡀ ⠘⣿⣿⣿⡟
  ⣴⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡆ ⠘⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠇  ⢻⡿⠋
⢀⣾⣿⡿⠋⢿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡟  ⢸⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡟   ⠈
⣾⣿⣿⣁⣀⣼⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠿⠛⠁  ⣰⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠟
⢻⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠿⠛⠉  ⢀⣠⣴⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡿⠃
 ⠹⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡿⠟⠋  ⢀⣠⣴⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠟⠋
  ⠘⠿⣿⣿⣿⣿⣿⣿⡿⠋  ⢀⣤⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡿⠛⠁
    ⠈⠙⠿⣿⣿⠋  ⣠⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡿⠛⠁
       ⠈⠁  ⠸⢿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠿⠛⠁
             ⠈⠙⠻⠿⣿⣿⡿⠟⠉

                 \ZbGreenbone AG\Zn
LOGO
    else
        cat <<'LOGO'
\Z2          ⢀      ⣷⣦⣄
          ⢸⣿⣦⣀  ⢸⣿⣿⣿⣷⡀
          ⢸⣿⣿⡿⠆⢀⣿⣿⣿⣿⣿⣷
          ⣾⠟⠋⣠⣴⣿⣿⣿⣿⣿⣿⣿⣿⣦⣄
          ⢁⣠⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣷⣄
        ⢀⣴⣿⣿⡿⠛⢿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣷⡀
       ⣰⣿⣿⡿⠁ ⢀⣼⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡄
     ⣠⣾⣿⣿⣿⣷⣶⣶⣿⣿⣿⠿⣫⣿⣿⣿⣿⣯⡙⠻⣿⣿⣿⣿⣿
   ⣠⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠃⣼⣿⣿⣿⣿⣿⣿⣿⣆⠈⢿⣿⣿⡟
 ⣠⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡀⠹⣿⣿⣿⣿⣿⣿⣿⣿ ⠈⣿⠟
⣰⣿⠏⢹⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡿⠃ ⣽⣿⣿⣿⣿⣿⣿⠏
⢻⣿⣿⣿⣿⣿⣿⣿⣿⣿⠿⠛⠋⢁⣠⣴⣾⣿⣿⣿⣿⣿⡿⠁
 ⠻⣿⣿⣿⣿⣿⠟⠋⠁⣀⣴⣾⣿⣿⣿⣿⣿⣿⡿⠟⠁
  ⠈⠙⠻⠿⠁⢀⣴⣿⣿⣿⣿⣿⣿⣿⡿⠟⠉
       ⠈⠙⠻⢿⣿⣿⠿⠋⠁

         \ZbGreenbone AG\Zn
LOGO
    fi
}
