"""
See `disambiguation.html.tera`/`lifter.html.tera`.

This script requires files `disambiguation_data*.json` to be in same level directory.
It then scrapes info, goes through each, finds the meets and replaces them.

Takes few seconds to run. Traverses entire filesystem for `meet.csv` files each time.
"""

import os
import json
import csv
import logging
from glob import glob


# Configure logging
logging.basicConfig(level=logging.INFO, format='[%(levelname)s] %(message)s')

def log(message):
    logging.info(message)

def error_log(message):
    logging.error(message)

def find_meet_directory(base_dir, meet_name, meet_date):
    log(f"Searching for meet directory for {meet_name} on {meet_date}")
    meet_dir = None
    for root, dirs, files in os.walk(base_dir):
        if 'meet.csv' in files:
            meet_csv_path = os.path.join(root, 'meet.csv')
            with open(meet_csv_path, 'r', encoding='utf-8') as meet_csv:
                reader = csv.reader(meet_csv)
                for row in reader:
                    if meet_name in row and meet_date in row:
                        meet_dir = root
                        log(f"Found meet directory: {meet_dir}")
                        break
            if meet_dir:
                break
    if not meet_dir:
        error_log(f"Meet directory not found for {meet_name} on {meet_date}")
    return meet_dir

def update_entries_csv(entries_csv_path, old_lifter, new_lifter):
    log(f"Updating entries in {entries_csv_path}")
    updated = False
    try:
        with open(entries_csv_path, 'r', encoding='utf-8') as file:
            lines = file.readlines()

        with open(entries_csv_path, 'w', encoding='utf-8') as file:
            for line in lines:
                if old_lifter in line.split(','):
                    line = line.replace(old_lifter, new_lifter)
                    updated = True
                file.write(line)
        
        if updated:
            log(f"Replaced '{old_lifter}' with '{new_lifter}' in {entries_csv_path}")
        else:
            error_log(f"'{old_lifter}' not found in {entries_csv_path}. SOMETHING WENT WRONG.")
    except Exception as e:
        error_log(f"Error updating {entries_csv_path}: {e}")
    return updated

def main():
    base_dir = os.getcwd()
    json_files = glob('disambiguation_data*.json')
    json_data = []

    for file in json_files:
        log(f"Reading data from {file}")
        with open(file, 'r', encoding='utf-8') as f:
            data = json.load(f)
            json_data.extend(data)

    log("Starting the processing script...")

    for entry in json_data:
        old_lifter = entry['oldLifterName']
        new_lifter = entry['newLifterName']
        meet_name = entry['meetName']
        meet_date = entry['meetDate']

        log("==========================================")
        log(f"Processing lifter: {old_lifter}, meet: {meet_name}, date: {meet_date}")

        meet_dir = find_meet_directory(base_dir, meet_name, meet_date)

        if meet_dir:
            entries_csv_path = os.path.join(meet_dir, 'entries.csv')
            log(f"Checking if '{old_lifter}' is in {entries_csv_path}")

            if os.path.exists(entries_csv_path):
                update_entries_csv(entries_csv_path, old_lifter, new_lifter)
            else:
                error_log(f"{entries_csv_path} does not exist.")
        else:
            error_log(f"Meet not found for {meet_name} on {meet_date}")

    log("Processing script completed. Remember to update `name-disambiguation.csv` if you've added new disambiguations.")

if __name__ == "__main__":
    main()
