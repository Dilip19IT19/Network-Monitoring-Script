#!/bin/bash

site_to_be_checked=$1

if [[ -z $site_to_be_checked ]]; then 
    echo "input url can't be empty!"
    exit 1
fi

# Network data
status=$(ip -br addr show | awk '/wl|en/ {print $2}' | head -n 1)
public_ip=$(curl -s --max-time 3 "https://ifconfig.me")
private_ip=$(ip -br route | awk 'NR==1 {print $9}')
router_ip=$(ip -br route | awk 'NR==1 {print $3}') 

# Folder setup
LOG_DIR="/home/dilip/Projects/Bash Scripting/Network Stability Monitor/logs"
mkdir -p "${LOG_DIR}/traces"
LOG_FILE="$LOG_DIR/net_monitor.csv"
timestamp=$(date "+%d-%m-%Y %H:%M:%S")

# Default values
latency="N/A"    
status_code="000"  
dns_status="OK"  
log_line=""
trace_triggered="NO"
connection_count=$(ss -tun  | grep -c "ESTAB")

if [[ ! -f "${LOG_FILE}" ]]; then
    echo "Timestamp,Connection_Status,Latency_In_Ms,HTTP_Status,DNS_Status,Socket_Count,Gateway_Ip,Trace_File" > "$LOG_FILE"
fi



if [[ ${#private_ip} -eq 0 ]]; then
    echo "Alert: Check WiFi/Ethernet Cable!"
    
elif [[ ${#public_ip} -eq 0 ]]; then
    echo "Alert: Router has no internet!"
    
fi

if [[ $status != "UP" ]]; then
    echo "Not connected, kindly connect to wifi or ethernet!" 
    echo "$timestamp,DOWN,$latency,$status_code,FAIL,$connection_count,$router_ip,NO" >> "$LOG_FILE"
    exit 1
fi

loss=$(ping -c 1 "${site_to_be_checked}"  2>/dev/null | grep -oP '\d+(?=% packet loss)' )
if [[ "${loss:-0}" -eq 100 ]]; then
    echo " Network is unreachable or Permission denied!"
    latency="ERROR"
else
    latency=$(ping -c 1 "$site_to_be_checked" | awk -F'time=' '/time=/ {print $2}' | awk '{printf "%.0f",$1}')
    status_code=$(curl -s -I -w "%{http_code}" -o /dev/null --max-time 3 "${site_to_be_checked}")
fi

dns_result=$(dig +short "${site_to_be_checked}")
if ping -c 1 8.8.8.8 > /dev/null 2>&1  && [[ -z $dns_result ]]; then
    echo "CRITICAL: Internet is ALIVE, but DNS is BROKEN."
    dns_status="FAIL"
fi


if [[ "$latency" == "ERROR" ]] || [[ "$latency" -gt 100 ]] || [[ "$status_code" -ne 200 ]]; then
    TRACE_FILE="trace_$(date "+%d_%m_%Y-%H_%M_%S").txt"
    traceroute -n -m 10 "${site_to_be_checked}" > "$LOG_DIR/traces/$TRACE_FILE"
    trace_triggered="YES ($TRACE_FILE)"
fi

echo "$timestamp,$status,$latency,$status_code,$dns_status,$connection_count,$router_ip,$trace_triggered" >> "$LOG_FILE"
echo "Monitoring complete, check the logs"