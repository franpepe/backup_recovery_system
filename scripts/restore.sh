#!/bin/bash

#This script restores file from a chosen backup archive


#Load configuration
CONFIG_FILE="$(dirname "$0")/../config/backup.conf"
source "$CONFIG_FILE"

LOG_FILE="${LOG_DIR}/restore.log"

# Logging function
log_message () {
    local MESSAGE="$1"
    local TIMESTAMP_LOG=$(date +"%Y-%m-%d %H:%M:%S")
    echo "[$TIMESTAMP_LOG] $MESSAGE" | tee -a "$LOG_FILE"
}


log_message "======================================="
log_message "RESTORE PROCESS STARTED"

# Show user all available backup files sorted by date
echo ""
echo "Available backups:"
echo "------------------"

# Store backup files in an array (a list variable)

mapfile -t BACKUPS < <(ls -1t "$BACKUP_DIR"/backup_*.tar.gz 2>/dev/null)

# Check if any backups exist
if [ ${#BACKUPS[@]} -eq 0 ]; then
    log_message "ERROR: No backup files found in $BACKUP_DIR"
    exit 1
fi

#Display numbered list of available backups
for i in "${!BACKUPS[@]}"; do
    # Show index+1 (so list starts at 1), the filename, and size
    BACKUP_SIZE=$(du -sh "${BACKUPS[$i]}" | cut -f1)
    echo " [$((i+1))] $(basename ${BACKUPS[$i]}) - $BACKUP_SIZE"
done

echo ""

# ---- Ask what backup to restore ----
read -p "Enter name of the backup to restore (or 'q' to quit): "  CHOICE

if [ "$CHOICE" = "q" ]; then
    log_message "Restore cancelled by user"
    exit 0
fi

# Validate the choice is a number and within range
if ! [[ "$CHOICE" =~ ^[0-9]+$ ]] || [ "$CHOICE" -lt 1 ] || [ "$CHOICE" -gt "${#BACKUPS[@]}" ]; then
    log_message "ERROR: Invalid selection '$CHOICE'"
    exit 1
fi

# Get the selected backup (arrays are 0-indexed, so subtract 1)
SELECTED_BACKUP="${BACKUPS[$((CHOICE-1))]}"
log_message "Selected backup: $(basename "$SELECTED_BACKUP")"

# ---- Ask location to restore ----
echo ""
read -p "Restore to (press ENTER for original location '$SOURCE_DIR', or type a different path): " RESTORE_PATH

# If user pressed ENTER, use the original source directory
if [ -z "$RESTORE_PATH" ]; then
    RESTORE_PATH="$SOURCE_DIR"
fi

log_message "Restoring to: $RESTORE_PATH"


# ----- Safety Warning -----
echo ""
echo "WARNING: This will overwrite files in: $RESTORE_PATH"
read -p "Are you sure? Type 'yes' to confirm: " CONFIRM

if [ "$CONFIRM" != "yes" ]; then
    log_message "Restore cancelled by user at confirmation step."
    exit 0
fi

# Perform the restore
log_message "Extracting $SELECTED_BACKUP to $RESTORE_PATH..."

# tar -xzf: extract (-x) a gzip compressed (-z) archive from file (-f), -C sets the destination directory
tar -xzf "$SELECTED_BACKUP" -C "$RESTORE_PATH" 2>>"$LOG_FILE"

if [ $? -eq 0 ]; then
    log_message "SUCCESS: Files restored to $RESTORE_PATH"
else
    log_message "ERROR: Restore FAILED. Check log for details."
    exit 1
fi

log_message "RESTORE COMPLETED"
log_message "=================================================="

exit 0

