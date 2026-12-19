# Linux automated health checker

A mini health checking utility that periodically logs system status in a log file.

## Installation

Installing is quite simple !

Clone the repo using:

```shell
git clone https://github.com/NexusWasLost/health_checker.git && cd health_checker
```

Next use the install script to install it (Sudo required):

```shell
sudo ./install.sh
```

If execute permission is denied use this before running the install script:

```shell
chmod +x ./install.sh
```

> [!NOTE]
> This tool uses systemd so distros that don't use systemd will not work !
> Tested on Debian 13 (Trixie)

## How does it work ?

The core of it is the `health.sh` shell script that uses built-in tools like `df`, `ping`, `free`, etc, to query system status and then writes them to a `.log` file which is stored in `/var/log/health_checker/` directory.

By default health checks run every 30 minutes. The logs are maintained and rotated using [logrotate](https://github.com/logrotate/logrotate).

The main `health.sh` script is ran using a systemd service. The service is described as `Type=oneshot`, so its not a long running service. The service running is triggered using a systemd timer.

Log Example can be found below !

## Log rotation and retention

Logs can be found in: `/var/log/health_checker/` directory.

Logs are rotated on a **daily** basis and empty logs are not rotated. A total of 7 rotated logs + 1 current log is maintained. Upon creation of a new log the oldest log is automatically removed by logrotate.

The logrotate config file is in the repo at: `/logrotate/health_checker_lr_conf`, and can be changed before installation as preferred.

## Log example

Below is an example of how a log looks like, keep in mind a single `.log` file can contain multiple of this run results as queried every 30 mins.

```shell
Date:  Saturday 19 December 2026 11:57:17 AM
Uptime:  11:57:17

Mem: 1696 MB / 11703 MB (10007 MB available)
Memory usage within limits: 14 %
Swap: 0 MB / 3129 MB (3129 available)
Swap memory usage within limits: 0 %

Disk:
/dev/nvme1n1p7 Disk usage OK on mount / (btrfs): 51%
/dev/nvme1n1p6 Disk usage OK on mount /boot/efi (vfat): 1%

CPU:
user: 0.0 %
system: 2.2 %
idle: 97.8 %

Checking for essential services...
Cron:  active
Network Manager:  active
Journald:  active
Timesync:  active
SSH Server:  active

Checking TCP connectivity...
TCP active
Checking internet connectivity...
Internet is reachable
Checking DNS resolution...
DNS resolution success

---END---
```

## References

- [https://betterstack.com/community/guides/logging/how-to-manage-log-files-with-logrotate-on-ubuntu-20-04/](https://betterstack.com/community/guides/logging/how-to-manage-log-files-with-logrotate-on-ubuntu-20-04/).

- [https://www.linuxjournal.com/content/return-values-bash-functions](https://www.linuxjournal.com/content/return-values-bash-functions).
