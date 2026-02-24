# Environment Variables Setup

## Overview

The PM reporting system uses environment variables to securely store sensitive credentials (webhooks, API tokens).

**DO NOT commit secrets to the repository!** Use environment variables instead.

---

## Required Environment Variables

### 1. `SLACK_WEBHOOK_URL` (Required)

Slack incoming webhook URL for sending reports to #dev-daily channel.

**How to get:**
1. Go to: https://api.slack.com/apps
2. Select your app or create new one
3. Navigate to: **Incoming Webhooks**
4. Create New Webhook to Workspace
5. Select channel: `#dev-daily`
6. Copy Webhook URL

**Set on Windows:**

```powershell
# PowerShell as Admin - for current user only
[Environment]::SetEnvironmentVariable(
    "SLACK_WEBHOOK_URL",
    "https://hooks.slack.com/services/T03KN318C/...",
    "User"
)

# Or for entire machine
[Environment]::SetEnvironmentVariable(
    "SLACK_WEBHOOK_URL",
    "https://hooks.slack.com/services/T03KN318C/...",
    "Machine"
)

# Verify it was set
echo $env:SLACK_WEBHOOK_URL
```

### 2. `SHORTCUT_TOKEN` (Required)

Shortcut (formerly Clubhouse) API token for querying project metrics.

**How to get:**
1. Go to: https://app.shortcut.com/settings/account
2. Section: **API Tokens**
3. Create new token or use existing
4. Copy the token

**Set on Windows:**

```powershell
# PowerShell as Admin
[Environment]::SetEnvironmentVariable(
    "SHORTCUT_TOKEN",
    "sk_test_xxxxx...",
    "User"
)

# Verify
echo $env:SHORTCUT_TOKEN
```

---

## Verification

After setting environment variables, restart your applications for changes to take effect:

```powershell
# Restart PowerShell or Command Prompt
# Or restart your computer for machine-level variables

# Verify in new PowerShell window:
echo "Slack Webhook: $env:SLACK_WEBHOOK_URL"
echo "Shortcut Token: $env:SHORTCUT_TOKEN"
```

---

## For Windows Task Scheduler

When Task Scheduler runs the batch script, it should inherit the environment variables from the system.

If the script fails to find variables when run by Task Scheduler:

**Option A: Set as Machine-level variables (Recommended)**
```powershell
# Run as Admin - sets for entire system
[Environment]::SetEnvironmentVariable("VAR_NAME", "value", "Machine")
```

**Option B: Create a config file**
```powershell
# Create C:\Work\pm-reports\.env (not in git)
# Content:
# SLACK_WEBHOOK_URL=https://hooks.slack.com/services/...
# SHORTCUT_TOKEN=sk_test_...

# Then update pm-daily-report.ps1 to load this file
```

**Option C: Edit run-pm-report.bat**
```batch
@echo off
set SLACK_WEBHOOK_URL=https://hooks.slack.com/services/...
set SHORTCUT_TOKEN=sk_test_...
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\Work\pm-reports\pm-daily-report.ps1"
```

---

## Security Notes

✅ **DO:**
- Use environment variables for all secrets
- Set variables at Machine or User level
- Regularly rotate API tokens

❌ **DON'T:**
- Commit secrets to git repository
- Hardcode credentials in scripts
- Share webhook URLs or tokens in messages

---

## Troubleshooting

### "Slack webhook URL not provided"

```
Error: Slack webhook URL not provided. Set SLACK_WEBHOOK_URL environment variable.
```

**Solution:**
1. Verify environment variable is set: `echo $env:SLACK_WEBHOOK_URL`
2. If empty, set it again (may need restart)
3. For Task Scheduler, set as Machine-level variable

### "Cannot find Shortcut API token"

```
Error: Error querying Shortcut: [error details]
```

**Solution:**
1. Verify token is set: `echo $env:SHORTCUT_TOKEN`
2. Test token at: https://api.app.shortcut.com/api/v3/me
3. If expired, generate new token in Shortcut settings

---

**Last Updated:** 2026-02-24
**Status:** Ready to use ✅
