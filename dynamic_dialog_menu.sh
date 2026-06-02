#!/bin/bash
# ==============================================================================
# Title:        Dynamic Dialog Menu with Fast F10/ESC Binding
# Description:  A memory-efficient, dynamic menu architecture using 'dialog'
#               and shared RAM disk storage for instant key mappings.
# Author:       Attila Puskás
# License:      MIT
# ==============================================================================

# --- 1. GLOBAL VARIABLES FOR RAM DISK STORAGE ---
RAM_DIR="/dev/shm"
CONFIG_FILE="$RAM_DIR/dialogrc_f1"
DUMMY_HELP="$RAM_DIR/dummy_help.txt"

# --- 2. DIALOG CONFIGURATION MANAGEMENT ---
# Initializes temporary configuration files in RAM for F10 key binding
init_dialog_config() {
    echo -e "    Help Window\nPlaceholder text for documentation." > "$DUMMY_HELP"
    echo "bindkey * F10 ESC" > "$CONFIG_FILE"
}

# Cleans up temporary virtual files from RAM to keep the system pristine
delete_vfiles() {
    rm -f "$CONFIG_FILE" "$DUMMY_HELP"
}

# --- 3. DYNAMIC MENU ARRAY DECLARATION ---
DEL_="#@#" # Main delimiter string

# Format: "Menu Item Name${DEL_}Description${DEL_}Bash Command or Function"
menu_items=(
    "List Directory${DEL_}Show current folder contents${DEL_}ls -la"
    "System Info${DEL_}Display kernel and uptime details${DEL_}uname -a; uptime"
    "Manual Page${DEL_}Open dialog utility documentation${DEL_}man dialog"
    "Custom Function (1)${DEL_}Execute first internal function${DEL_}fnc_first_test"
    "Custom Function (2)${DEL_}Execute second internal function${DEL_}fnc_second_test"
    "Custom Function (3)${DEL_}Display directory array via dialog${DEL_}fnc_array_test"
)

# --- 4. ARRAY VALIDATION ---
if [ ${#menu_items[@]} -eq 0 ]; then
    echo "The menu array is empty. Exiting script."
    exit 0
fi

# --- 5. PARSING MENU PARAMETERS ---
dialog_buttons=()
index=0
commands=()

# Regular expression to extract Name, Description, and Command/Function
regex="^([^$DEL_]+)$DEL_([^$DEL_]+)$DEL_(.+)$"

for row in "${menu_items[@]}"; do
    if [[ "$row" =~ $regex ]]; then
        # Buttons array only stores indexed names and descriptions
        dialog_buttons+=("$index.${BASH_REMATCH[1]}" "${BASH_REMATCH[2]}")
        # Commands are securely stored in the background mapping array
        commands[$index]="${BASH_REMATCH[3]}"
        ((index++))
    fi
done

# --- 6. CUSTOM INTERNAL FUNCTIONS (Injected with F10 Support) ---
fnc_first_test() {
    init_dialog_config
    DIALOGRC="$CONFIG_FILE" dialog --msgbox "First custom internal function executed successfully!" 8 45
    delete_vfiles
}

fnc_second_test() {
    init_dialog_config
    # Demonstrating persistence of the previously selected item
    DIALOGRC="$CONFIG_FILE" dialog --msgbox "Last selected state: $SELECTED_ITEM\nThis is the second function output." 8 45
    delete_vfiles
}

fnc_array_test() {
    init_dialog_config
    # Captures current directory files and pipe directly into a responsive dialog box
    DIALOGRC="$CONFIG_FILE" dialog --msgbox "$(ls -p | grep -v /)" 0 0
    delete_vfiles
}

# --- 7. MAIN MENU ENGINE ---
MenuFunction() {
    # Initialize configuration in RAM for the main dashboard
    init_dialog_config
    
    exec 3>&1
    SELECTED_ITEM=$(DIALOGRC="$CONFIG_FILE" dialog \
            --backtitle "SBC Management Template - Embedded Systems" \
            --hfile "$DUMMY_HELP" \
            --default-item "$SELECTED_ITEM" \
            --title "Advanced Dynamic RAM & Channel Menu" \
            --menu "F1 = Help Window | F10 = Instant Emergency Exit" 0 0 7 \
            "${dialog_buttons[@]}" \
            2>&1 1>&3)
    RC=$?
    exec 3>&-

    # Immediate runtime cleanup
    delete_vfiles

    case $RC in
        255)
            echo -e "\e[1;32m[+] Successfully aborted using F10 / ESC key!\e[0m"
            exit 255
            ;;
        1)
            echo "[+] Cancel button pressed. Program terminated."
            exit 1
            ;;
        0)
            # Extract the pure array index from the returned string
            if [[ $SELECTED_ITEM =~ ^([0-9]+) ]]; then
                idx="${BASH_REMATCH[1]}"

                # Clean the terminal window before rendering execution outputs
                clear

                # Execute the dynamically mapped background task safely via eval
                eval "${commands[$idx]}"

                # Halts execution to let users read standalone binary command outputs
                if ! declare -f "${commands[$idx]}" > /dev/null; then
                    echo -e "\n\e[1;33m[ Press ENTER to return to the menu... ]\e[0m"
                    read -r
                fi

                # Recursive call to safely reload the main interface dashboard
                MenuFunction
            fi
            ;;
    esac
}

# --- 8. RUNTIME EXECUTION ---
MenuFunction

exit 0
