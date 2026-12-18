#!/bin/bash

#for logging
LOG_DIR="/var/log/health_checker"
LOG_FILE="$LOG_DIR/health_checker.log"
mkdir -p "$LOG_DIR"
touch "$LOG_FILE"
exec >> "$LOG_FILE" 2>&1

check_health(){
    date_and_uptime
    echo ""
    check_memory
    echo ""
    echo "Disk: "
    check_disk
    echo ""
    echo "CPU: "
    check_CPU
    echo ""
    check_services
    echo ""
    check_network
    echo ""
    echo "---END---"
    echo ""
}

date_and_uptime(){
    echo "Date: " $(date '+%c')
    echo "Uptime: " $(uptime | awk '{print $1}')
}

calculate_Mem_Used_Percent(){
    #$1 = total, $2 = available

    local multiple=$((($1 - $2) * 100))
    global_mem_percent=$((multiple / $1))
}

check_memory(){
    a=$(free -m)

    used=$(echo "$a" | grep "Mem" | awk '{print $3}')
    available=$(echo "$a" | grep "Mem" | awk '{print $7}')
    total=$(echo "$a" | grep "Mem" | awk '{print $2}')

    calculate_Mem_Used_Percent "$total" "$available"
	
    echo "Mem: $used MB / $total MB ($available MB available)"
   
    if [ "$global_mem_percent" -ge 90 ]; then
        echo "High memory usage detected: $gobal_mem_percent %"
    else
        echo "Memory usage within limits: $global_mem_percent %"
    fi

    swap_total=$(echo "$a" | grep "Swap" | awk '{print $2}')
    swap_used=$(echo "$a" | grep "Swap" | awk '{print $3}')
    swap_free=$(echo "$a" | grep "Swap" | awk '{print $4}')

    calculate_Mem_Used_Percent "$swap_total" "$swap_free"

    echo "Swap: $swap_used MB / $swap_total MB ($swap_free available)"

    if [ "$global_mem_percent" -ge 90 ]; then
        echo "High Swap memory usage detected: $gobal_mem_percent %"
    else
        echo "Swap memory usage within limits: $global_mem_percent %"
    fi

}

check_CPU(){
    cpu=$(top -bn1 | grep "%Cpu(s)")

    # 2: user, 4: system, 8: idle
    user=$(echo "$cpu" | awk '{for(x=1;x<=NF;x++) if($x=="us,") print $(x-1)}')
    system=$(echo "$cpu" | awk '{for(x=1;x<=NF;x++) if($x=="sy,") print $(x-1)}')
    idle=$(echo "$cpu" | awk '{for(x=1;x<=NF;x++) if($x=="id,") print $(x-1)}')

    echo "user: $user %"
    echo "system: $system %"
    echo "idle: $idle %"
}

check_fs_usage(){
    percentNum=$(echo $3 | tr --delete %)
	
    if [ "$percentNum" -ge 90 ]; then
	echo "$1 WARNING: High disk usage on mount $4 ($2): $3"
    else
	echo "$1 Disk usage OK on mount $4 ($2): $3"
    fi
}

check_disk(){	
    dir=$(df -hT)

    echo "$dir" | tail -n +2 | while read -r fs type size used avail usedPercent mount; do
    
        case "$type" in
	    btrfs)
		check_fs_usage "$fs" "$type" "$usedPercent" "$mount"
		;;
	    ext4)	
		check_fs_usage "$fs" "$type" "$usedPercent" "$mount"
		;;
	    zfs)
		check_fs_usage "$fs" "$type" "$usedPercent" "$mount"
		;;
	    vfat)
		check_fs_usage "$fs" "$type" "$usedPercent" "$mount"
		;;
	    NTFS)
		check_fs_usage "$fs" "$type" "$usedPercent" "$mount"
		;;
	    *)
		;;
	esac

    done
}

check_Internet_Connectivity(){
    if ping -c 3 cloudflare.com > /dev/null 2>/dev/null; then
	 echo "Internet is reachable"
	 return
    #fallback
    elif ping -c 3 google.com > /dev/null 2>/dev/null; then
	echo "Internet is reachable"
    else
    	echo "Internet is not reachable"
    fi	
}

check_DNS_Resolution(){
    if getent hosts cloudflare.com > /dev/null 2>/dev/null; then
	echo "DNS resolution success"
	return
    #fallback
    elif getent hosts google.com > /dev/null 2>/dev/null; then
	echo "DNS resolution success"
    else
	echo "DNS resolution failed"
    fi
}

check_network(){
    echo "Checking TCP connectivity..."
    if timeout 5 bash -c '>/dev/tcp/cloudflare.com/443' 2>/dev/null; then
        echo "TCP active"
    else
        echo "TCP failed"
    fi

    echo "Checking internet connectivity..."
    check_Internet_Connectivity

    echo "Checking DNS resolution..."
    check_DNS_Resolution
}

check_services(){
    echo "Checking for essential services..."
    echo "Cron: " $(systemctl is-active cron)
    echo "Network Manager: " $(systemctl is-active NetworkManager)
    echo "Journald: " $(systemctl is-active systemd-journald)
    echo "Timesync: " $(systemctl is-active systemd-timesyncd)
    echo "SSH Server: " $(systemctl is-active sshd)
}

check_health
