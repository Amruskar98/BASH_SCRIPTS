#!/bin/bash

# ------------------------------
# Variables
# ------------------------------
MOUNT_POINT="/your/mount/point"        # Replace with your actual mount point
TARGET_DIR="/your/target/directory"    # Directory to check for old files
TMP_DIR="/tmp"                         # Temporary directory to move zipped files
THRESHOLD=70                           # Disk usage percentage threshold
DAYS_OLD=7                             # Files older than this will be zipped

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

    # Find files older than specified days
    find "$TARGET_DIR" -type f -mtime +"$DAYS_OLD" -print0 | while IFS= read -r -d '' file; do
        # Create zip file in TMP_DIR with same basename plus .zip
        zip_file="$TMP_DIR/$(basename "$file").zip"

        # Zip the file
        zip -j "$zip_file" "$file" && echo "Zipped $file → $zip_file"

        # Optional: remove original file after zipping
        # rm -f "$file"
    done

    echo "Old files processed."
else
    echo "Disk usage at $MOUNT_POINT ($usage%) is below threshold ($THRESHOLD%). Nothing to do."
fi

