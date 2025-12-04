#!/bin/bash

# Function to check the status of a service
check_status() {
    if systemctl is-active --quiet "$1"; then
        echo "$1 is running"
    else
        echo "$1 is not running"
    fi
}

# Function to start a service
start_service() {
    sudo systemctl start "$1"
    echo "$1 started"
}

# Function to stop a service
stop_service() {
    sudo systemctl stop "$1"
    echo "$1 stopped"
}

# Function to restart a service
restart_service() {
    sudo systemctl restart "$1"
    echo "$1 restarted"
}

# Main logic
if [ $# -lt 2 ]; then
    echo "Usage: $0 {status|start|stop|restart} <service_name>"
    exit 1
fi

action=$1
service=$2

case $action in
    status)
        check_status "$service"
        ;;
    start)
        start_service "$service"
        ;;
    stop)
        stop_service "$service"
        ;;
    restart)
        restart_service "$service"
        ;;
    *)
        echo "Invalid option! Use: status | start | stop | restart"
        ;;
esac

