# Linux Server Automation Toolkit
# Linux Server Automation Toolkit

Bash scripts for server health checks, backups and log cleanup, deployed to EC2 with no stored AWS keys.

## Architecture
```
git push/merge -> GitHub Actions -> AWS (OIDC) -> SSM Run Command -> tagged EC2
```

## Scripts
| Script | Purpose | Schedule (UTC) |
|---|---|---|
| health_check.sh | Disk, memory and service checks | Every 5 minutes |
| backup.sh | Archive, checksum, 7-day retention | 01:00 |
| log_cleanup.sh | Compress after 7 days, delete after 30 | 01:30 |

## Setup
1. EC2 (Ubuntu) with an SSM instance role and tag `App=devops-toolkit`.
2. AWS OIDC provider and a deploy role limited to this repo's `main` branch.
3. Repository variable `AWS_ROLE_ARN`.
4. Run the deploy workflow.
5. Install the schedule:
```bash
sudo mkdir -p /var/log/devops-toolkit
sudo install -m 644 /opt/linux-automation-toolkit/config/devops-toolkit.cron /etc/cron.d/devops-toolkit
```

## Security
- No AWS access keys in GitHub (OIDC).
- No inbound SSH (SSM Session Manager).
- SSM commands limited to tagged instances.

## Troubleshooting
- Pipeline: GitHub Actions logs
- Server commands: SSM Run Command history
- Schedules: `journalctl -u cron` and `/var/log/devops-toolkit/`

## Limitations
- Backups stay on the same server.
- Alerts are only written to logs.
- The cron file is installed manually on each new server.
