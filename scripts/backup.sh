#!/bin/bash

# backup.sh file
# Purpose: Sutomated backup script that compresses and saves a directory to the backup folder with a timestamp
CONFIG_FILE="$(dirname "$0")/../config/backup.conf"

if [ ! -f "${CONFIG_FILE}" ]; then
    echo "ERROR: Configuration file not found at $CONFIG_FILE"
    exit 1
fi

source "$CONFIG_FILE"

# Set up date and time variables
TIMESTAMP=$(date +"%Y-%m-%d %H:%M:%S")

# The name of the backup file
BACKUP_FILENAME="backup_${TIMESTAMP}.tar.gz"

# The full path where the backup file will be saved
BACKUP_DESTINATION="${BACKUP_DIR}/${BACKUP_FILENAME}"

# The log file where every action will be recorded
LOG_FILE="${LOG_DIR}/backup.log"

# Logging function
log_message() {
    local MESSAGE="$1" #first argument passed to this function
    local TIMESTAMP_LOG=$(date +"%Y-%m-%d %H:%M:%S")
    echo "[$TIMESTAMP_LOG] $MESSAGE" | tee -a "$LOG_FILE"
    #'tee' prints to screen AND write to file at the same time and -a means append
}

# ---Start Backup ---
log_message "=========================================="
log_message "BACKUP STARTED"
log_message "Source: $SOURCE_DIR"
log_message "Destination: $BACKUP_DESTINATION"

# Check if source directory exists....

if [ ! -d "$SOURCE_DIR" ]; then
    log_message "ERROR: Source directory '$SOURCE_DIR' does not exist. Aborting..."
    exit 1
fi

# Check if backup destination exists
if [ ! -d  "$BACKUP_DIR" ]; then
    log_message "Backup directory not found. Creating: $BACKUP_DIR"
    mkdir -p "$BACKUP_DIR"
fi


# Perform the backup
log_message "Compressing files...."

tar -czf "$BACKUP_DESTINATION" -C "$(dirname "$SOURCE_DIR")" "$(basename "$SOURCE_DIR")" 2>>"$LOG_FILE"

# $? holds the exit code of the LAST command that ran 0=Success, anything else=failure
if [ $? -eq 0 ]; then
    #Get the size of the backup file we just created
    BACKUP_SIZE=$(du -sh "$BACKUP_DESTINATION" | cut -f1)
    log_message "SUCCESS: Backup created - $BACKUP_FILENAME (Size: $BACKUP_SIZE)"
else
    log_message "ERROR: Backup Failed. Check the log above for details."
    exit 1
fi

#------Rotate old Backups --------
# This section deletes all backups older than  RETENTION_DAYS
#'find searches for files, -name "backup_*.tar.gz"matches our backup files (* is a wildcard)
# -mtime +N find files modified more than N days ago, deletes and  removes them.
log_message "Removing backups older than $RETENTION_DAYS days..."
find "$BACKUP_DIR" -name "backup_*.tar.gz" -mtime +$RETENTION_DAYS -delete

log_message "BACKUP COMPLETED SUCCESSFULLY"
log_message "============================================="

exit 0    # This means everything was successful
