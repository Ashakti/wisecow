
#!/bin/bash

echo "================================="
echo "     SYSTEM HEALTH MONITOR"
echo "================================="

# CPU usage calculate karo
read cpu user nice system idle iowait irq softirq steal rest < /proc/stat
idle_before=$((idle + iowait))
total_before=$((user + nice + system + idle + iowait + irq + softirq + steal))

sleep 1

read cpu user nice system idle iowait irq softirq steal rest < /proc/stat
idle_after=$((idle + iowait))
total_after=$((user + nice + system + idle + iowait + irq + softirq + steal))

cpu_usage=$(awk -v t1="$total_before" -v t2="$total_after" -v i1="$idle_before" -v i2="$idle_after" 'BEGIN {printf "%.2f", (1-(i2-i1)/(t2-t1))*100}')

# Memory usage calculate karo
memory_usage=$(awk '/MemTotal/ {total=$2} /MemAvailable/ {available=$2} END {printf "%.2f", (total-available)/total*100}' /proc/meminfo)

# Disk usage calculate karo
disk_usage=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')

echo ""
echo "CPU Usage:    $cpu_usage%"
echo "Memory Usage: $memory_usage%"
echo "Disk Usage:   $disk_usage%"

echo ""
echo "Health Check:"

awk -v value="$cpu_usage" 'BEGIN {if(value > 80) print "WARNING: High CPU usage"; else print "CPU: Normal"}'

awk -v value="$memory_usage" 'BEGIN {if(value > 80) print "WARNING: High Memory usage"; else print "Memory: Normal"}'

if [ "$disk_usage" -gt 80 ]; then
    echo "WARNING: High Disk usage"
else
    echo "Disk: Normal"
fi

echo ""
echo "Monitoring completed."
