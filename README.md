# PM Daily Reports

Automated PM reporting system that generates daily critical project status reports and sends them to Slack and GitHub.

## Overview

This repository stores automated PM reports generated daily at **9:10 AM** containing:

- ⏰ At-risk iterations and their deadlines
- 👥 Developers at critical capacity with workload metrics
- ⚡ Immediate actions required today
- 📊 Key metrics (overdue tickets, critical developers, blockers)

Each report is:
1. Generated with timestamp: `YYYY-MM-DD_HH-MM-SS.md`
2. Sent to Slack `#dev-daily` channel
3. Committed to this repository with message: `Reporte YYYY-MM-DD HH-MM-SS`

## Files

- `pm-daily-report.ps1` - Main script (PowerShell) that:
  - Queries Shortcut API for metrics
  - Generates markdown report
  - Saves to disk with timestamp
  - Sends to Slack
  - Pushes to GitHub

- `run-pm-report.bat` - Batch wrapper for Windows Task Scheduler

- `AUTOMATION_SETUP.md` - Complete setup guide for automation

- `.gitignore` - Git ignore rules

## Setup

See `AUTOMATION_SETUP.md` for full installation instructions.

Quick setup:
```powershell
# Configure Windows Task Scheduler
# Task: Run C:\Work\pm-reports\run-pm-report.bat
# Time: 09:10 AM Daily
```

## Reports

All daily reports are stored in this repository with automatic commit and push.

Example report structure:
```
2026-02-24_11-11-59.md
├─ Project Status Header
├─ At-Risk Iterations
├─ Critical Developers
├─ Immediate Actions
└─ Key Metrics
```

## Configuration

Required environment variable:
```powershell
SHORTCUT_TOKEN=sk_test_xxxxx
```

GitHub remote is pre-configured:
```
origin → https://github.com/felipeubidots/pm-reports.git
```

## Requirements

- Windows 10+ with PowerShell 5.0+
- Git installed and configured
- GitHub credentials configured (token or SSH)
- Shortcut API token
- Slack webhook URL

## Workflow

```
Daily 09:10 AM
    ↓
pm-daily-report.ps1
    ↓
Generate Report → Save markdown → Push to GitHub → Send to Slack
    ↓
Report available in:
  - C:\Work\pm-reports\{timestamp}.md
  - https://github.com/felipeubidots/pm-reports
  - Slack #dev-daily
```

## Support

For setup assistance, see `AUTOMATION_SETUP.md` troubleshooting section.

---

**Status:** Active ✅
**Last Report:** See commit history
**Next Report:** Daily 09:10 AM
