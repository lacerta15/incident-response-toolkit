# Incident Response Runbook

## Severity Levels
| Level | Description | Response Time |
|-------|-------------|---------------|
| P1 | Production down, data loss possible | Immediate |
| P2 | Major degradation, security breach suspected | 15 min |
| P3 | Partial outage, potential issue | 1 hour |
| P4 | Minor issue, no user impact | 4 hours |

## Initial Response (first 15 minutes)
1. **Triage** — Assess impact and scope
2. **Snapshot** — `./scripts/ir_snapshot.sh INC-XXXXX`
3. **Notify** — Alert on-call and stakeholders
4. **Isolate** — If compromise suspected, isolate affected systems
5. **Document** — Start incident timeline

## Containment Checklist
```bash
# 1. Identify affected systems
./scripts/suspicious_activity.sh

# 2. Block suspicious IPs (if attack)
firewall-cmd --add-rich-rule='rule family="ipv4" source address="SUSPECT_IP" drop'

# 3. Revoke compromised credentials
passwd -l compromised_user
# Remove SSH keys if needed
rm /home/compromised_user/.ssh/authorized_keys

# 4. Preserve evidence BEFORE any remediation
./scripts/collect_evidence.sh INC-XXXXX
```

## Post-Incident
1. Root cause analysis
2. Timeline reconstruction
3. Remediation validation
4. Process improvement
5. Post-mortem document (within 5 business days)
