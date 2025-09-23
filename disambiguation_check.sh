#!/bin/bash

# Base directory where meet-data folders are stored
BASE_DIR=$(pwd)

# Path to the name-disambiguation.csv file
NAME_DISAMBIGUATION_FILE="${BASE_DIR}/lifter-data/name-disambiguation.csv"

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

log "Starting the disambiguation count check..."

# Load the name-disambiguation.csv into a map for quick lookup
declare -A disambiguation_map
while IFS=, read -r name count; do
    disambiguation_map["$name"]=$count
done < "$NAME_DISAMBIGUATION_FILE"

# Check disambiguation counts for each unique base name in data.json
echo "$json_data" | jq -r '.[].lifter' | while read -r lifter; do
    echo "============================="
    
    base_name="${lifter% #*}"

    # Calculate the actual number of unique disambiguations in all entries.csv for this lifter
    actual_disambiguations=$(find . -type f -name 'entries.csv' -exec grep -o "$base_name\( #[0-9]*\)*" {} + | awk -F: '{print $2}' | sort | uniq | wc -l)

    # Log an error if the actual disambiguation count is 0
    if [[ "$actual_disambiguations" -eq 0 ]]; then
        error_log "NO DISAMBIGUATIONS FOUND FOR $base_name!"
        continue
    fi

    # Get the expected disambiguation count from the map
    expected_disambiguations=${disambiguation_map["$base_name"]}

    # Compare and log results
    if [[ "$expected_disambiguations" -ne "$actual_disambiguations" ]]; then
        error_log "DISAMBIGUATION COUNT MISMATCH FOR $base_name! EXPECTED: $expected_disambiguations, ACTUAL: $actual_disambiguations"
        error_log "YOU MUST FIX THIS IN name-disambiguation.csv"
    else
        log "Disambiguation count for $base_name is correct! 😊"
    fi
done

log "Disambiguation count check completed."
