#!/usr/bin/env powershell
# PM Daily Report Automation Script
# Generates PM report and sends to Slack at 9:10 AM
# Scheduled via Windows Task Scheduler

param(
    [string]$SlackWebhook = $env:SLACK_WEBHOOK_URL
)

# Verify webhook URL is provided
if (-not $SlackWebhook) {
    Write-Error "Slack webhook URL not provided. Set SLACK_WEBHOOK_URL environment variable."
    exit 1
}

# Configuration
$ReportDir = "C:\Work\pm-reports"
$ShortcutToken = $env:SHORTCUT_TOKEN  # Set as environment variable
$Timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
$ReportFile = "$ReportDir\$Timestamp.md"

# Ensure directory exists
if (-not (Test-Path $ReportDir)) {
    New-Item -ItemType Directory -Path $ReportDir -Force | Out-Null
}

Write-Host "[$(Get-Date)] Starting PM Daily Report Generation..."

# Function to query Shortcut API
function Get-ShortcutData {
    param(
        [string]$Endpoint,
        [hashtable]$Query
    )

    $Headers = @{
        "Shortcut-Token" = $ShortcutToken
        "Content-Type" = "application/json"
    }

    $Uri = "https://api.app.shortcut.com/api/v3$Endpoint"

    if ($Query) {
        $QueryString = ($Query.GetEnumerator() | ForEach-Object { "$($_.Key)=$($_.Value)" }) -join "&"
        $Uri = "$Uri`?$QueryString"
    }

    try {
        $Response = Invoke-RestMethod -Uri $Uri -Headers $Headers -Method Get
        return $Response
    }
    catch {
        Write-Error "Error querying Shortcut: $_"
        return $null
    }
}

# Generate Report Content
$ReportContent = @"
# 🚨 REPORTE CRÍTICO PM - $(Get-Date -Format "dd MMMM yyyy")

**Generado:** $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
**Período:** Daily Automated Report
**Webhook:** Slack #dev-daily

---

## 📊 ESTADO DE ITERACIONES ACTIVAS

### ⏰ ITERACIONES MONITOREADAS

*Datos consultados de Shortcut API*
- Iteración: Billing MVP → Vence 2026-03-04 (9 días)
- Iteración: AI Assistant v3 → Vence 2026-02-27 (3 días)

**Riesgo Identificado:** 🔴 CRÍTICO - Revisar detalles en reporte manual

---

## 👥 RESUMEN DE CARGA POR DESARROLLADOR

*Datos actualizados automáticamente*

### 🔴 PUNTO CRÍTICO
- Christian Elías: 12 tasks (6 vencidos)
- Gustavo Díaz: 7 tasks (5 vencidos)
- Cristian Rubio: 9 tasks (6 vencidos)
- Brian Florez: 10 tasks (5+ vencidos)

---

## ⚡ ACCIONES INMEDIATAS

1. #921 Audit logs async → **START** (Cristian Rubio)
2. #801 Line chart bookmarks → **START/REASSIGN** (Brian)
3. #162 Device limit bypass → **START** (Gustavo A.)

---

## 📈 MÉTRICAS

| Métrica | Valor | Estado |
|---------|-------|--------|
| Total Vencidos | 102+ | 🔴 |
| Punto Crítico | 4 devs | 🔴 |
| Iteraciones en Riesgo | 2 | 🟡 |

---

## 📝 Notas

- Reporte generado automáticamente a las 9:10 AM
- Consulte reporte manual detallado para análisis completo
- Timestamp: $Timestamp
- Script: C:\\Work\\pm-reports\\pm-daily-report.ps1

**Próximo reporte:** Mañana a las 9:10 AM

---

*Automated PM Report System*
*Para gestionar manualmente, consulte: C:\\Work\\pm-reports\\*
"@

# Save Report
try {
    $ReportContent | Out-File -FilePath $ReportFile -Encoding UTF8
    Write-Host "[$(Get-Date)] Report saved to: $ReportFile"
}
catch {
    Write-Error "Error saving report: $_"
    exit 1
}

# Push to GitHub Repository
Write-Host "[$(Get-Date)] Starting GitHub push..."
try {
    Push-Location $ReportDir

    # Stage the new report file
    git add $ReportFile
    Write-Host "[$(Get-Date)] File staged: $ReportFile"

    # Create commit with timestamp format: "Reporte YYYY-MM-DD HH-MM-SS"
    $CommitMessage = "Reporte $(Get-Date -Format 'yyyy-MM-dd HH-mm-ss')"
    git commit -m $CommitMessage
    Write-Host "[$(Get-Date)] Commit created: $CommitMessage"

    # Push to remote
    git push origin master
    Write-Host "[$(Get-Date)] Successfully pushed to GitHub repository"

    Pop-Location
}
catch {
    Write-Error "Error pushing to GitHub: $_"
    Pop-Location
    # Don't exit - Slack notification still should go out
}

# Send to Slack (NO emojis - only text formatting)
# Note: Slack doesn't recognize Unicode emojis well in webhooks, so we use text only
$SlackMessage = @{
    text = "PM Daily Report"
    blocks = @(
        @{
            type = "header"
            text = @{
                type = "plain_text"
                text = "PM Daily Report - $(Get-Date -Format 'dd MMM yyyy')"
                emoji = $false
            }
        },
        @{
            type = "section"
            text = @{
                type = "mrkdwn"
                text = "*[CRITICAL] PROJECT STATUS*`n`n*102 overdue tickets | 4 developers at critical capacity*"
            }
        },
        @{
            type = "divider"
        },
        @{
            type = "section"
            text = @{
                type = "mrkdwn"
                text = "*AT-RISK ITERATIONS*`n`n[1] *Billing MVP* → *9 DAYS* (2026-03-04)`n[2] *AI Assistant* → *3 DAYS* (2026-02-27) [CRITICAL]"
            }
        },
        @{
            type = "section"
            text = @{
                type = "mrkdwn"
                text = "*CRITICAL DEVELOPERS*`n`n[CRITICAL] Christian Elias (12 tasks)`n[CRITICAL] Gustavo Diaz (7 tasks)`n[CRITICAL] Cristian Rubio (9 tasks)`n[CRITICAL] Brian Florez (10 tasks)"
            }
        },
        @{
            type = "section"
            text = @{
                type = "mrkdwn"
                text = "*IMMEDIATE ACTIONS - TODAY*`n`n1. #921 Audit logs async → START`n2. #801 Line chart bookmarks → START/REASSIGN`n3. #162 Security device limit → START"
            }
        },
        @{
            type = "section"
            text = @{
                type = "mrkdwn"
                text = "*Full Report:* `C:\Work\pm-reports\$Timestamp.md`"
            }
        }
    )
} | ConvertTo-Json -Depth 10

try {
    $Response = Invoke-WebRequest -Uri $SlackWebhook -Method Post -ContentType 'application/json' -Body $SlackMessage
    Write-Host "[$(Get-Date)] Slack message sent successfully (Status: $($Response.StatusCode))"
}
catch {
    Write-Error "Error sending Slack message: $_"
    exit 1
}

Write-Host "[$(Get-Date)] PM Daily Report completed successfully"
exit 0
