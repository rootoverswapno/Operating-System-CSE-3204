#!/bin/bash

APP_NAME="Smart System Health Monitor"
LOG_FILE="$HOME/system_health_report.log"
BACKUP_DIR="$HOME/system_health_backups"
BACKUP_SOURCE="$HOME/Documents"
ALERT_EMAIL="swapnomoy.cse@gmail.com"
WEBSITE_DEFAULT="https://google.com"

CPU_LIMIT=80
RAM_LIMIT=80
DISK_LIMIT=85
TEMP_DAYS=2
REFRESH_TIME=5

CPU_LOCK="/tmp/smart_cpu_alert.lock"
BACKUP_LOCK="/tmp/smart_backup.lock"

line() {
    echo "------------------------------------------------------------"
}

pause_screen() {
    echo ""
    read -p "Press Enter to return to the main menu..."
}

log_event() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') | $1" >> "$LOG_FILE"
}

ready_to_run_again() {
    local file="$1"
    local gap="$2"

    if [ ! -f "$file" ]; then
        return 0
    fi

    local now
    local old
    now=$(date +%s)
    old=$(stat -c %Y "$file" 2>/dev/null)

    if [ -z "$old" ]; then
        return 0
    fi

    if [ $((now - old)) -ge "$gap" ]; then
        return 0
    fi

    return 1
}

get_cpu_usage() {
    read -r cpu user nice system idle iowait irq softirq steal guest guest_nice < /proc/stat

    idle_one=$((idle + iowait))
    non_idle_one=$((user + nice + system + irq + softirq + steal))
    total_one=$((idle_one + non_idle_one))

    sleep 1

    read -r cpu user nice system idle iowait irq softirq steal guest guest_nice < /proc/stat

    idle_two=$((idle + iowait))
    non_idle_two=$((user + nice + system + irq + softirq + steal))
    total_two=$((idle_two + non_idle_two))

    total_diff=$((total_two - total_one))
    idle_diff=$((idle_two - idle_one))

    if [ "$total_diff" -eq 0 ]; then
        echo 0
    else
        echo $((100 * (total_diff - idle_diff) / total_diff))
    fi
}

get_ram_usage() {
    free | awk '/Mem:/ {printf "%d", $3/$2 * 100}'
}

get_disk_usage() {
    df "$HOME" | awk 'NR==2 {print $5}' | sed 's/%//'
}

get_internet_status() {
    ping -c 1 google.com > /dev/null 2>&1

    if [ $? -eq 0 ]; then
        echo "Connected"
    else
        echo "Disconnected"
    fi
}

send_cpu_alert() {
    local cpu="$1"

    if ! ready_to_run_again "$CPU_LOCK" 3600; then
        echo "CPU alert was already sent recently."
        return
    fi

    if [ "$ALERT_EMAIL" = "your_email@gmail.com" ] || [ -z "$ALERT_EMAIL" ]; then
        echo "CPU is high, but alert email is not configured yet."
        log_event "CPU alert skipped because email is not configured"
        touch "$CPU_LOCK"
        return
    fi

    if command -v mail > /dev/null 2>&1; then
        echo "Your CPU usage is now ${cpu}%. Please check your system." | mail -s "High CPU Alert from System Monitor" "$ALERT_EMAIL"
        echo "Email alert sent to $ALERT_EMAIL."
        log_event "High CPU email alert sent to $ALERT_EMAIL"
        touch "$CPU_LOCK"
    else
        echo "CPU is high, but mail command is not installed."
        log_event "CPU alert skipped because mail command is missing"
        touch "$CPU_LOCK"
    fi
}

create_backup() {
    local mode="$1"

    mkdir -p "$BACKUP_DIR"

    if [ ! -d "$BACKUP_SOURCE" ]; then
        BACKUP_SOURCE="$HOME"
    fi

    local backup_file
    backup_file="$BACKUP_DIR/backup_$(date '+%Y%m%d_%H%M%S').tar.gz"

    tar --exclude="$BACKUP_DIR" -czf "$backup_file" "$BACKUP_SOURCE" 2>/dev/null

    if [ $? -eq 0 ]; then
        echo "$mode backup completed successfully."
        echo "Backup file: $backup_file"
        log_event "$mode backup created: $backup_file"
        touch "$BACKUP_LOCK"
    else
        echo "$mode backup failed."
        log_event "$mode backup failed"
    fi
}

auto_backup_when_disk_high() {
    local disk="$1"

    if [ "$disk" -ge "$DISK_LIMIT" ]; then
        echo "Disk usage is high. Backup is needed."

        if ready_to_run_again "$BACKUP_LOCK" 3600; then
            create_backup "Auto"
        else
            echo "A backup was already created recently."
        fi
    fi
}

show_cpu_message() {
    local cpu="$1"

    if [ "$cpu" -lt 50 ]; then
        echo "CPU: Your processor is calm and working smoothly."
    elif [ "$cpu" -lt "$CPU_LIMIT" ]; then
        echo "CPU: Your processor is busy, but still under control."
    else
        echo "CPU: Your processor is under heavy pressure."
        send_cpu_alert "$cpu"
    fi
}

show_ram_message() {
    local ram="$1"

    if [ "$ram" -lt 50 ]; then
        echo "RAM: Memory condition looks fresh."
    elif [ "$ram" -lt "$RAM_LIMIT" ]; then
        echo "RAM: Memory usage is moderate. Closing unused apps may help."
    else
        echo "RAM: Memory usage is very high."
    fi
}

show_disk_message() {
    local disk="$1"

    if [ "$disk" -lt 60 ]; then
        echo "Disk: Storage looks comfortable."
    elif [ "$disk" -lt "$DISK_LIMIT" ]; then
        echo "Disk: Storage is filling up. Cleaning old files is a good idea."
    else
        echo "Disk: Storage is almost full."
        auto_backup_when_disk_high "$disk"
    fi
}

show_internet_message() {
    local net="$1"

    if [ "$net" = "Connected" ]; then
        echo "Internet: Connection is active."
    else
        echo "Internet: Connection is not available right now."
    fi
}

overall_status() {
    local cpu="$1"
    local ram="$2"
    local disk="$3"
    local net="$4"

    if [ "$cpu" -lt "$CPU_LIMIT" ] && [ "$ram" -lt "$RAM_LIMIT" ] && [ "$disk" -lt "$DISK_LIMIT" ] && [ "$net" = "Connected" ]; then
        echo "Overall Status: Your system feels healthy and ready to work."
    else
        echo "Overall Status: Your system needs attention."
    fi
}

live_monitor() {
    while true
    do
        clear

        cpu=$(get_cpu_usage)
        ram=$(get_ram_usage)
        disk=$(get_disk_usage)
        net=$(get_internet_status)

        echo "============================================================"
        echo "              $APP_NAME"
        echo "============================================================"
        echo "Time: $(date)"
        line
        echo "CPU Usage      : ${cpu}%"
        echo "RAM Usage      : ${ram}%"
        echo "Disk Usage     : ${disk}%"
        echo "Internet       : $net"
        line
        echo ""

        show_cpu_message "$cpu"
        show_ram_message "$ram"
        show_disk_message "$disk"
        show_internet_message "$net"

        echo ""
        line
        overall_status "$cpu" "$ram" "$disk" "$net"
        line

        log_event "CPU: ${cpu}% | RAM: ${ram}% | Disk: ${disk}% | Internet: $net"

        echo ""
        echo "Health report is being saved in: $LOG_FILE"
        echo "Refreshing every $REFRESH_TIME seconds."
        echo "Press CTRL + C to stop live monitoring."

        sleep "$REFRESH_TIME"
    done
}

website_uptime_checker() {
    clear
    echo "Website Uptime Checker"
    line

    read -p "Enter website URL [$WEBSITE_DEFAULT]: " website

    if [ -z "$website" ]; then
        website="$WEBSITE_DEFAULT"
    fi

    if [[ "$website" != http://* && "$website" != https://* ]]; then
        website="https://$website"
    fi

    echo ""
    echo "Checking $website..."

    if command -v curl > /dev/null 2>&1; then
        code=$(curl -L -s -o /dev/null -w "%{http_code}" --max-time 10 "$website")

        if [ "$code" -ge 200 ] && [ "$code" -lt 400 ]; then
            echo "The website is online. Response code: $code"
            log_event "Website online: $website | Code: $code"
        else
            echo "The website may be down. Response code: $code"
            log_event "Website issue: $website | Code: $code"
        fi
    else
        host=$(echo "$website" | sed 's|https://||' | sed 's|http://||' | cut -d '/' -f1)

        ping -c 1 "$host" > /dev/null 2>&1

        if [ $? -eq 0 ]; then
            echo "The website host is reachable."
            log_event "Website host reachable: $host"
        else
            echo "The website host is not reachable."
            log_event "Website host unreachable: $host"
        fi
    fi

    pause_screen
}

login_user_tracker() {
    clear
    echo "Login User Tracker"
    line

    echo "Currently active users:"
    who

    echo ""
    line
    echo "Recent login history:"
    last -n 10

    log_event "Login activity checked"

    pause_screen
}

delete_temp_files() {
    clear
    echo "Temporary File Cleaner"
    line

    echo "Cleaning old temporary files from /tmp..."
    echo "Only files older than $TEMP_DAYS days will be removed."
    echo ""

    before=$(du -sh /tmp 2>/dev/null | awk '{print $1}')
    deleted=$(find /tmp -type f -mtime +"$TEMP_DAYS" -print -delete 2>/dev/null | wc -l)
    after=$(du -sh /tmp 2>/dev/null | awk '{print $1}')

    echo "Before cleanup: $before"
    echo "Deleted files : $deleted"
    echo "After cleanup : $after"

    log_event "Temporary cleanup completed | Deleted files: $deleted"

    pause_screen
}

manual_backup() {
    clear
    echo "Manual Backup"
    line

    echo "Backup source: $BACKUP_SOURCE"
    echo "Backup folder: $BACKUP_DIR"
    echo ""

    create_backup "Manual"

    pause_screen
}

view_logs() {
    clear
    echo "Latest Health Logs"
    line

    if [ -f "$LOG_FILE" ]; then
        tail -n 20 "$LOG_FILE"
    else
        echo "No log file found yet."
    fi

    pause_screen
}

show_settings() {
    clear
    echo "Project Settings"
    line

    echo "CPU alert limit       : ${CPU_LIMIT}%"
    echo "RAM warning limit     : ${RAM_LIMIT}%"
    echo "Disk backup limit     : ${DISK_LIMIT}%"
    echo "Temporary file age    : More than $TEMP_DAYS days"
    echo "Backup source         : $BACKUP_SOURCE"
    echo "Backup folder         : $BACKUP_DIR"
    echo "Alert email           : $ALERT_EMAIL"
    echo "Default website       : $WEBSITE_DEFAULT"
    echo "Refresh time          : $REFRESH_TIME seconds"
    echo "Log file              : $LOG_FILE"

    pause_screen
}

main_menu() {
    while true
    do
        clear

        echo "============================================================"
        echo "              $APP_NAME"
        echo "============================================================"
        echo "1. Start live system monitor"
        echo "2. Website uptime checker"
        echo "3. Login user tracker"
        echo "4. Auto delete temporary files"
        echo "5. Create backup now"
        echo "6. View latest health logs"
        echo "7. Show project settings"
        echo "8. Exit"
        echo "============================================================"

        read -p "Choose an option: " choice

        case "$choice" in
            1)
                live_monitor
                ;;
            2)
                website_uptime_checker
                ;;
            3)
                login_user_tracker
                ;;
            4)
                delete_temp_files
                ;;
            5)
                manual_backup
                ;;
            6)
                view_logs
                ;;
            7)
                show_settings
                ;;
            8)
                clear
                echo "Thanks for using $APP_NAME."
                echo "Your system report is saved here: $LOG_FILE"
                exit 0
                ;;
            *)
                echo "Invalid choice. Please try again."
                sleep 1
                ;;
        esac
    done
}

main_menu
