#!/bin/bash

# Base directory where meet-data folders are stored
BASE_DIR=$(pwd)

# Load the JSON data
json_data=$(cat data.json)

# Logging function
log() {
    echo -e "[INFO] $1"
}

# Error logging function
error_log() {
    echo -e "\e[31m[ERROR] $1\e[0m"
}

log "Starting the processing script..."

# Process each entry in the JSON data
echo "$json_data" | jq -c '.[]' | while read -r entry; do
    # Extract details from JSON
    lifter=$(echo "$entry" | jq -r '.lifter')
    input=$(echo "$entry" | jq -r '.input')
    meetname=$(echo "$entry" | jq -r '.meetname')
    meetdate=$(echo "$entry" | jq -r '.meetdate')

    log "=========================================="
    log "Processing lifter: $lifter, meet: $meetname, date: $meetdate"

    # Extract the base name (without # and number)
    base_name="${lifter% #*}"

    # Find the relevant meet directory
    meet_dir=$(find . -type f -name 'meet.csv' -exec grep -l "$meetdate" {} + | xargs grep -l "$meetname" | xargs -I{} dirname {})

    if [[ -n "$meet_dir" ]]; then
        entries_csv_path="$meet_dir/entries.csv"
        old_lifter="$lifter"
        new_lifter="${lifter%#*}#$input"

        log "Found meet directory: $meet_dir"
        log "Checking if '$old_lifter' is in $entries_csv_path"

        # Check and replace the old lifter in entries.csv
        if grep -q "$old_lifter" "$entries_csv_path"; then
            log "Replacing '$old_lifter' with '$new_lifter' in $entries_csv_path"
            sed -i '' "s|$old_lifter|$new_lifter|g" "$entries_csv_path"
            log "Update completed for $entries_csv_path"
        else
            error_log "'$old_lifter' not found in $entries_csv_path. SOMETHING WENT WRONG."
        fi
    else
        error_log "Meet not found for $meetname on $meetdate"
    fi
done

log "Processing script completed."
