#!/bin/bash

# ------------------------------
# Variables
# ------------------------------
MOUNT_POINT="/dev/nvme0n1p1"  # Your actual mount point
TARGET_DIR="/home/ec2-user/sre_scripts/parasharam/Direct-Journey/backup"  # Directory to check for old files
TMP_DIR="/tmp"                 # Temporary directory to move zipped files
THRESHOLD=70                   # Disk usage percentage threshold
DAYS_OLD_ZIP=7                 # Files older than this will be zipped
DAYS_OLD_DELETE=90             # Files older than this will be deleted

# ------------------------------
# Check disk usage
# ------------------------------
# Get usage percentage for the mount point (without % sign)
usage=$(df -h "$MOUNT_POINT" | awk 'NR==2 {gsub("%","",$5); print $5}')

echo "Current disk usage at $MOUNT_POINT: $usage%"

# ------------------------------
# Check if usage is above threshold
# ------------------------------
if [ "$usage" -ge "$THRESHOLD" ]; then
    echo "Disk usage at $MOUNT_POINT is above threshold ($THRESHOLD%). Processing old files..."

    # 1️⃣ Zip files older than DAYS_OLD_ZIP days
    find "$TARGET_DIR" -type f -mtime +"$DAYS_OLD_ZIP" -print0 | while IFS= read -r -d '' file; do
        zip_file="$TMP_DIR/$(basename "$file").zip"
        zip -j "$zip_file" "$file" && echo "Zipped $file → $zip_file"
        # Optional: remove original file after zipping
        # rm -f "$file"
    done

    # 2️⃣ Delete files older than DAYS_OLD_DELETE days
    echo "Deleting files older than $DAYS_OLD_DELETE days from $TARGET_DIR..."
    find "$TARGET_DIR" -type f -mtime +"$DAYS_OLD_DELETE" -print -exec rm -f {} \;
    echo "Old files deleted."

    echo "Processing complete."
else
    echo "Disk usage at $MOUNT_POINT ($usage%) is below threshold ($THRESHOLD%). Nothing to do."
fi

