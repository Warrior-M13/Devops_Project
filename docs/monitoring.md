# Monitoring & Thresholds
- Script: `scripts/healthcheck.sh` (syntax-checked with `bash -n`).
- Output format: timestamped `level=OK|WARN` with `disk`, `mem`, `cpu`, `health_http`, and `warnings`.
- Log path: `/opt/devops-app/logs/healthcheck.log` (requires `appuser` group traversal).
