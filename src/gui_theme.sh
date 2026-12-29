# =============================================================================
# gui_theme()
# =============================================================================
# Arguments: None. Write a private dialog configuration to stdout.
# Returns: printf's status. Leaves ~/.dialogrc untouched.
gui_theme() {
    printf 'use_colors = ON\nuse_shadow = OFF\n'
    printf '%s_color = (WHITE,BLACK,OFF)\n' screen dialog border{,2} \
        button_inactive button_key_inactive button_label_inactive
    printf '%s_color = (BLACK,WHITE,OFF)\n' item tag tag_key menubox inputbox searchbox \
        {inputbox_,menubox_,searchbox_}border{,2} form_text check position_indicator uarrow darrow
    printf '%s_color = (GREEN,BLACK,ON)\n' title searchbox_title gauge
    printf '%s_color = (BLACK,GREEN,OFF)\n' item_selected tag_selected tag_key_selected \
        button_active button_key_active button_label_active check_selected form_active_text
}
