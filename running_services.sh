#!/bin/bash

echo "Listing all running services on Linux system using systemctl:"
echo "-------------------------------------------------------------"

# Check if systemctl is available
if command -v systemctl &> /dev/null; then
    # List running services
    systemctl list-units --type=service --state=running
else
    echo "systemctl is not available on this system."
fi

