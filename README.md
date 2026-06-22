# Automated Backup & Disaster Recovery System

A bash based automated backup system for Linux that creates timestamped, compressed backups of
specified directories, with automated scheduling, restore capability and health monitoring.

# Features

a. Automated Backups: Compresses directories into tar.gz archives with timestamps
b. Disaster Recovery: Restore any previous backup with amn interactive restore script
c. Health Monitoring: Built in health checks verify backup integrity and disk space
d. Retention Policy: Automatically deletes backups older than a week
e. Detailed logging: All operations are logged with timestamps for auditing

# Project Structure

 ─ backup_recovery_system
|
├── README.md
├── backups
│   
├── config
│   └── backup.conf
├── logs
│   ├── backup.log
│   ├── health_check.log
│   └── restore.log
├── scripts
│   ├── backup.sh
│   ├── health_check.sh
│   └── restore.sh
└── tests
    └── sample_data

# Setup and Usage
git clone https://github.com/franpepe/backup_recovery_system.git
cd backup_recovery_system

# Configure Settings
 Edit config/backup.conf and set:
- SOURCE_DIR: the directory you want to back up
- BACKUP_DIR: where to store the backup archives
- RETENTION_DAYS: number of dats to keep old backups

# Make script Executable
chmod +x scripts/*.sh

# Run manual Backup
./scripts/backup.sh

# Check system health
./scripts/health_check.sh

#Restore a Backup
./scripts/restore.sh

# Schedule Automatic Backups

crontab -e
0 2 * * * /path/to/backup_recovery_system/scripts/backup.sh

# Technologies used 
a. Bash
b. tar + gzip
c. cron
d. git version control

# Author

NWUBA FRANCIS - nchinonso87@gmail.com
