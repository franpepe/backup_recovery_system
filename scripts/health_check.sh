#!/bin/bash

# This script checks the health of the backup system and reports the status

CONFIG_FILE="$(dirname "$0")/../config/backup.conf"
source "$CONFIG_FILE"

LOG_FILE="${LOG_DIR}/health_check.log"

#Track overall health: 0 = healthy, 1 = issues found

HEALTH_STATUS=0

log_message () {
    local MESSAGE="$1"
    local TIMESTAMP_LOG=$(date +"%Y-%m-%d %H:%M:%S")
    echo "[$TIMESTAMP_LOG] $MESSAGE" | tee -a "$LOG_FILE"
}

echo ""
echo "=============================="
echo "  BACKUP SYSTEM HEALTH CHECK  "
echo "=============================="

log_message "Health check started"

# Check if the backup directory exists

echo ""
echo "[CHECK 1] Backup directory..."
if [ -d "$BACKUP_DIR" ]; then
    echo " PASS - Backup directory exists"
    log_message "CHECK 1 PASS: Backup directory exists"
else
    echo " FAIL - Backup directory MISSING: $BACKUP_DIR"
    log_message "Check 1 FAIL: Backup directory missing"
    HEALTH_STATUS=1
fi

# Check 2: Check if any backups exist at all
echo ""
echo "[CHECK 2] Existing backups..."
BACKUP_COUNT=$(ls "$BACKUP_DIR"/backup_*tar.gz 2>/dev/null | wc -l)	#wc -l count the number of lines

if [ "$BACKUP_COUNT" -gt 0 ]; then
    echo " PASS - $BACKUP_COUNT backup(s) found"
    log_message "CHECK 2 PASS: $BACKUP_COUNT backups found"
else
    echo " FAIL - No backups found!"
    log_message "CHECK 2 FAIL: No backups found"
    HEALTH_STATUS=1
fi

# Check 3: Check if there was recent backup
echo ""
echo "[CHECK 3] Recent backup (within last 24 hours)..."
RECENT_BACKUP=$(find "$BACKUP_DIR" -name "backup_*.tar.gz" -mtime -1 2>/dev/null | head -1)
#-mtime -1: modified with the last 24 HOURS

if [ -n "$RECENT_BACKUP" ]; then
    echo " PASS - Recent backup found: $(basename $RECENT_BACKUP)"
    log_message "CHECK 3 PASS: Recent backup exist"
else
    echo " WARNING - No backup created in the last 24 hours"
    log_message "CHECK 3 WARNING: No recent backup"
    HEALTH_STATUS=1
fi

# Check if disk space is available
echo ""
echo "[CHECK 4] Disk space..."

DISK_USAGE=$(df "$BACKUP_DIR" | tail -1 | awk '{print $5}' | tr -d '%')

DISK_THRESHOLD=90	#Alert if disk is more than 90% full

if [ "$DISK_USAGE" -lt "$DISK_THRESHOLD" ]; then
    echo " PASS - Disk usage at ${DISK_USAGE}% (threshold: ${DISK_THRESHOLD}%)"
    log_message "CHECK 4 PASS: Disk usage ${DISK_USAGE}%"
else
    echo " FAIL - Disk usage CRITICAL: ${DISK_USAGE}% (threshold: ${DISK_THRESHOLD}%"
    log_message "CHECK 4 FAIL: Disk usage ${DISK_USAGE}% exceeds threshold"
    HEALTH_STATUS=1
fi


# Check 5: Verify latest backup is not corrupted
echo ""
echo "[CHECK 5] Backup integrity (testing latest archive)..."
LATEST_BACKUP=$(ls -t "$BACKUP_DIR"/backup_*.tar.gz 2>/dev/null |head -1)

if [ -n "$LATEST_BACKUP" ]; then
    # tar -tzf lists contents without extracting - if it fails, archive is corrupted
    tar -tzf "$LATEST_BACKUP" > /dev/null 2>&1
    if [ $? -eq 0 ]; then
        echo " PASS - Latest backup archive is valid"
        log_message "CHECK 5 PASS: Archive integrity OK"
    else
        echo " FAIL - Latest backup archive is CORRUPTED!"
        log_message "CHECK 5 FAIL: Archive corrupted"
    fi
else
    echo "   - SKIP - No backup file to test"
fi

# Summary
echo ""
echo "======================================"
if [ $HEALTH_STATUS -eq 0 ]; then
    echo " OVERALL STATUS: HEALTHY"
    log_message "RESULT: HEALTHY - All checks passed"
else
    echo "   OVERALL STATUS: ISSUES DETECTED (see above)"
    log_message "RESULT: UNHEALTHY - One or more checks failed"
fi
echo "====================================="
echo ""

exit "$HEALTH_STATUS"

