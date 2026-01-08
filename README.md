# 📶Network Stability Monitor

A lightweight, Bash utility designed for Linux (tested on Linux Mint) to monitor network health, log performance metrics in CSV format, and trigger diagnostic traceroutes during network incidents.

## 🚀 Features

- Multi-Layer Connectivity Checks: Detects failures at the hardware level (WiFi/Ethernet), router level (Gateway), or ISP level (Public IP).

- Performance Metrics: Captures real-time latency (ms), HTTP status codes, and active socket counts.

- Incident Diagnostics: Automatically triggers a traceroute if latency exceeds 100ms or if the target site returns a non-200 HTTP status.

- CSV Logging: Generates a clean, comma-separated log file (net_monitor.csv) compatible with spreadsheet software like LibreOffice Calc or Excel for long-term analysis.

- DNS Health Monitoring: Specifically identifies if the internet is "alive" but DNS resolution is failing.

## 🛠️ Prerequisites

The script utilizes standard Linux networking tools. Ensure the following are installed on your system:

```
sudo apt update
sudo apt install iputils-ping curl dnsutils iproute2 traceroute

```

## ⚙️ Installation & Setup

1. **Clone the repository:**

```
git clone https://github.com/YOUR_USERNAME/network-stability-monitor.git
cd network-stability-monitor

```
2. **Make the script executable:**

```
chmod +x network_monitor.sh

```

3. **Configure Log Directory:** 
Open network_monitor.sh and ensure the ```LOG_DIR``` variable points to your desired location. Tip: For GitHub portability, you can set it to ``` LOG_DIR="./logs".```

## 📖 Usage

Run the script manually by providing a target domain as an argument:

```
./network_monitor.sh google.com

```
