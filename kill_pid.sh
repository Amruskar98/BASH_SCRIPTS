#!/bin/bash

# Check if PID is provided
if [ $# -eq 0 ]; then
    echo "Usage: $0 <PID>"
    exit 1
fi

pid=$1

# Check if process exists
if ! ps -p "$pid" > /dev/null 2>&1; then
    echo "No process running with PID $pid"
    exit 1
fi

# Kill the process
echo "Killing process with PID $pid"
kill "$pid"

if [ $? -eq 0 ]; then
    echo "Process killed successfully."
else
    echo "Failed to kill the process."
fi

