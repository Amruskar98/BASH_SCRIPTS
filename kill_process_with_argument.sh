#!/bin/bash

# Check if the process name was provided as an argument
if [ $# -eq 0 ]; then
    echo "Usage: $0 <process_name>"
    exit 1
fi

# Get the process name from the argument
process_name=$1

# Find the process ID (PID) of the process
pid=$(pgrep -f "$process_name")

# Check if the process is running
if [ -z "$pid" ]; then
    echo "Process '$process_name' is not running."
    exit 0
fi

# Kill the process
echo "Killing process '$process_name' with PID(s): $pid"
kill $pid

# Confirm
if [ $? -eq 0 ]; then
    echo "Process '$process_name' killed successfully."
else
    echo "Failed to kill the process '$process_name'."
fi

