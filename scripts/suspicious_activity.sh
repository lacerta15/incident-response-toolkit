#!/usr/bin/env bash
# Check for signs of compromise
echo "=== Suspicious Activity Check — $(hostname) — $(date) ==="
ALERTS=()

echo ""
echo "--- Users with UID 0 ---"
awk -F: '$3==0{print "  "$1}' /etc/passwd
[ $(awk -F: '$3==0' /etc/passwd | grep -vc '^root:') -gt 0 ] &&     ALERTS+=("Non-root users with UID 0!")

echo ""
echo "--- World-writable files in /etc /bin /sbin ---"
find /etc /bin /sbin -type f -perm -0002 2>/dev/null | head -20

echo ""
echo "--- SUID/SGID files recently modified ---"
find /bin /sbin /usr/bin /usr/sbin -perm /6000 -newer /etc/passwd 2>/dev/null | head -10

echo ""
echo "--- Listening on unexpected ports ---"
ss -tlnp | grep -v ":22 \|:80 \|:443 \|:9090 \|:8080 " | grep LISTEN | head -20

echo ""
echo "--- Failed SSH logins (last 20) ---"
grep "Failed password" /var/log/secure 2>/dev/null | tail -20

echo ""
echo "--- Recently modified files in /tmp /dev/shm ---"
find /tmp /dev/shm -newer /var/log/messages -type f 2>/dev/null | head -20

echo ""
echo "--- Processes running from /tmp or /dev ---"
ls /proc/*/exe 2>/dev/null | xargs -I{} readlink {} 2>/dev/null | grep "^/tmp\|^/dev" | head -10

echo ""
echo "--- Unusual cron entries ---"
for d in /etc/cron* /var/spool/cron; do
    find "$d" -type f 2>/dev/null | xargs grep -lv '^#\|^$' 2>/dev/null | head -5
done

if [ ${#ALERTS[@]} -gt 0 ]; then
    echo ""
    echo "🚨 ALERTS:"
    for a in "${ALERTS[@]}"; do echo "  ❌ $a"; done
fi
