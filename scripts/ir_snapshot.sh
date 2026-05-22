#!/usr/bin/env bash
# Capture system state snapshot at time of incident
set -uo pipefail
INCIDENT_ID="${1:-INC-$(date +%Y%m%d%H%M%S)}"
EVIDENCE_DIR="/tmp/ir-${INCIDENT_ID}-$(hostname)"
mkdir -p "$EVIDENCE_DIR"

echo "[$(date)] IR Snapshot started — Incident: $INCIDENT_ID"

# Running processes
ps auxwww > "$EVIDENCE_DIR/processes.txt"
# Network connections
ss -tulnpa > "$EVIDENCE_DIR/network_connections.txt"
netstat -rn > "$EVIDENCE_DIR/routing.txt"
# Logged in users
w > "$EVIDENCE_DIR/who_is_logged_in.txt"
last -50 > "$EVIDENCE_DIR/last_logins.txt"
lastb -50 > "$EVIDENCE_DIR/failed_logins.txt" 2>/dev/null || true
# Open files
lsof -n > "$EVIDENCE_DIR/open_files.txt" 2>/dev/null || true
# Disk and memory
df -h > "$EVIDENCE_DIR/disk.txt"
free -h > "$EVIDENCE_DIR/memory.txt"
mount > "$EVIDENCE_DIR/mounts.txt"
# Recent file changes
find /etc /bin /sbin /usr/bin /usr/sbin -newer /tmp -type f > "$EVIDENCE_DIR/recently_modified.txt" 2>/dev/null || true
# Cron jobs
for user in $(cut -d: -f1 /etc/passwd); do
    crontab -l -u "$user" 2>/dev/null | grep -v '^$\|^#' |         awk -v u="$user" '{print u": "$0}'
done > "$EVIDENCE_DIR/crontabs.txt"
# System logs (last 1000 lines)
tail -1000 /var/log/messages > "$EVIDENCE_DIR/messages.txt" 2>/dev/null || true
tail -1000 /var/log/secure   > "$EVIDENCE_DIR/secure.txt"   2>/dev/null || true
# Package changes
rpm -qa --last 2>/dev/null | head -50 > "$EVIDENCE_DIR/recent_packages.txt"
# Loaded kernel modules
lsmod > "$EVIDENCE_DIR/kernel_modules.txt"
# Environment of all processes
ls /proc/*/environ 2>/dev/null | head -20 |     xargs -I{} sh -c 'echo "--- {} ---"; cat {} | tr "\0" "\n"' > "$EVIDENCE_DIR/proc_env.txt" 2>/dev/null || true

TARBALL="/tmp/ir-${INCIDENT_ID}.tar.gz"
tar -czf "$TARBALL" -C /tmp "$(basename $EVIDENCE_DIR)"
echo "[OK] Evidence package: $TARBALL ($(du -sh $TARBALL | cut -f1))"
rm -rf "$EVIDENCE_DIR"
