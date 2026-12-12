
# Linux System Monitoring Tool

## Overview
A Bash-based Linux system monitoring tool that
automatically collects system health information.

## Features
- CPU usage monitoring
- Memory usage monitoring
- Disk usage monitoring
- System load average monitoring
- Top CPU-consuming processes
- Threshold-based alerts
- Automatic report generation
- Log file generation
- Cron-based scheduling (every 5 minutes)

## Technologies
- Bash Scripting
- Linux
- /proc filesystem
- awk
- ps
- df
- vmstat
- Cron

## Installation

```bash
git clone YOUR_REPOSITORY_URL
cd linux-system-monitor
chmod +x system_monitor.sh
```

## Usage

```bash
./system_monitor.sh
```

## Cron Automation

Runs automatically every 5 minutes.

```bash
*/5 * * * * /bin/bash /path/to/system_monitor.sh
```

## Logs

Monitoring logs are stored in:

`logs/system-monitor.log`

## Author
MD. Siam
