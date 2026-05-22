#!/usr/bin/env bash
# Collect forensic evidence (non-destructive)
CASE="${1:-case-$(date +%Y%m%d)}"
OUTPUT="/tmp/evidence-${CASE}"
mkdir -p "$OUTPUT"
echo "Collecting evidence for case: $CASE"

# Memory (if avml or LiME available)
if command -v avml &>/dev/null; then
    echo "Capturing memory..."
    avml "$OUTPUT/memory.lime" 2>/dev/null || true
fi

# Disk image of / (sparse, just MBR+partition table)
dd if=/dev/sda bs=512 count=1 of="$OUTPUT/mbr.bin" 2>/dev/null || true

# Hash all running binaries
ls /proc/*/exe 2>/dev/null | while read link; do
    bin=$(readlink "$link" 2>/dev/null)
    [ -f "$bin" ] && sha256sum "$bin" 2>/dev/null
done | sort -u > "$OUTPUT/binary_hashes.txt"

# Auth log
cp /var/log/secure "$OUTPUT/secure.log" 2>/dev/null || cp /var/log/auth.log "$OUTPUT/auth.log" 2>/dev/null || true

# Audit log
cp /var/log/audit/audit.log "$OUTPUT/audit.log" 2>/dev/null || true

# Package integrity check
echo "Checking RPM package integrity..."
rpm -Va 2>/dev/null | grep -v "^.{9}\s+[dc]" | head -50 > "$OUTPUT/rpm_integrity.txt"

TARBALL="/tmp/evidence-${CASE}.tar.gz"
tar -czf "$TARBALL" -C /tmp "$(basename $OUTPUT)"
echo "✅ Evidence: $TARBALL"
rm -rf "$OUTPUT"
