#!/bin/bash

USER_LIST="users.txt"
THRESHOLD_DAYS=20
EXTEND_DAYS=15
EXPIRING_USERS_TMP="expiring_users.tmp"

# Check argument
if [ "$#" -ne 1 ]; then
    echo "Usage: $0 [expire|update]"
    exit 1
fi

MODE="$1"

# Check if file exists
if [ ! -f "$USER_LIST" ]; then
    echo "User list file '$USER_LIST' not found!"
    exit 1
fi

# Clear temp file
> "$EXPIRING_USERS_TMP"

# Function to collect expiring users
collect_expiring_users() {
    while read -r user; do
        [ -z "$user" ] && continue
        if ! id "$user" &>/dev/null; then
            echo "User '$user' does not exist. Skipping..."
            continue
        fi

        expiry_date=$(chage -l "$user" | grep "Password expires" | awk -F": " '{print $2}')

        if [[ "$expiry_date" == "never" ]]; then
            echo "User '$user': Password never expires. Skipping..."
            continue
        fi

        expiry_epoch=$(date -d "$expiry_date" +%s)
        current_epoch=$(date +%s)
        days_left=$(( (expiry_epoch - current_epoch) / 86400 ))

        # Save expiring users
        if (( days_left <= THRESHOLD_DAYS )); then
            echo "$user:$days_left" >> "$EXPIRING_USERS_TMP"
        fi
    done < "$USER_LIST"
}

# MODE: expire → just print
if [[ "$MODE" == "expire" ]]; then
    echo "Scanning users for password expiry..."
    echo "--------------------------------------"
    collect_expiring_users

    if [ ! -s "$EXPIRING_USERS_TMP" ]; then
        echo "No users with upcoming password expiry."
        exit 0
    fi

    echo "Users with password expiring in ≤ $THRESHOLD_DAYS days:"
    echo "--------------------------------------"
    cat "$EXPIRING_USERS_TMP"
    exit 0
fi

# MODE: update → update password expiry
if [[ "$MODE" == "update" ]]; then
    collect_expiring_users

    if [ ! -s "$EXPIRING_USERS_TMP" ]; then
        echo "No users with upcoming password expiry. Nothing to update."
        exit 0
    fi

    echo "Extending password expiry for users expiring soon..."
    echo "--------------------------------------"
    while IFS=":" read -r user days_left; do
        echo "Updating $user (expires in $days_left days)..."
        chage -M "$EXTEND_DAYS" "$user"
        if [ $? -eq 0 ]; then
            echo "→ Successfully extended expiry for $user"
        else
            echo "→ Failed to update $user"
        fi
        echo ""
    done < "$EXPIRING_USERS_TMP"

    # Cleanup
    rm -f "$EXPIRING_USERS_TMP"
    echo "Done!"
    exit 0
fi

# Invalid argument
echo "Invalid argument. Use 'expire' or 'update'."
exit 1

