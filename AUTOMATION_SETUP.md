# 🤖 PM Daily Report - Automation Setup

## Overview

El sistema generará automáticamente un reporte PM diario a las **9:10 AM** y lo enviará a Slack.

**Archivos creados:**
- `pm-daily-report.ps1` - Script principal en PowerShell
- `run-pm-report.bat` - Wrapper para ejecutar desde Task Scheduler

---

## 🔧 Setup en Windows Task Scheduler

### Paso 1: Abrir Task Scheduler

```
Windows + R → "taskschd.msc" → Enter
```

O desde Administrador:
```
Control Panel → Administrative Tools → Task Scheduler
```

### Paso 2: Crear Nueva Tarea

1. **Panel derecho** → `Create Basic Task...`
2. **Name:** `PM Daily Report`
3. **Description:** `Generates PM report and sends to Slack at 9:10 AM`
4. Click **Next**

### Paso 3: Configurar Trigger (Cuándo ejecutar)

1. Seleccionar: `Daily`
2. **Start date:** Hoy (auto-completa)
3. **Recur every:** `1 day`
4. **Time:** `09:10:00` ⏰
5. Click **Next**

### Paso 4: Configurar Action (Qué ejecutar)

1. Seleccionar: `Start a program`
2. **Program/script:**
   ```
   C:\Work\pm-reports\run-pm-report.bat
   ```
3. **Start in (optional):**
   ```
   C:\Work\pm-reports
   ```
4. Click **Next**

### Paso 5: Completar Setup

1. **Conditions:**
   - ✅ Desmarcar "Run only when user is logged in" (si quieres que corra en background)
   - ☑ Marcar "Run with highest privileges" (para logs)

2. **Settings:**
   - ✅ "Allow task to be run on demand"
   - ✅ "If the task fails, restart every: 5 minutes"
   - ✅ "Stop the task if it runs longer than: 1 hour"

3. Click **Finish**

---

## 🔑 Configurar API Token

### 1. Obtener Token de Shortcut

```
1. Ir a: https://app.shortcut.com/settings/account
2. Sección: "API Tokens"
3. Crear nuevo token (si no existe)
4. Copiar el token
```

### 2. Guardar Token en Windows

**Opción A: Variable de Entorno (Recomendado - Seguro)**

```powershell
# Ejecutar en PowerShell como Admin:
[Environment]::SetEnvironmentVariable(
    "SHORTCUT_TOKEN",
    "sk_test_xxxxx...",
    "Machine"  # Para usuario actual: "User"
)

# Reiniciar PowerShell/CMD para que tome efecto
```

**Opción B: Editar archivo .bat directamente**

En `run-pm-report.bat`, reemplazar:
```batch
set SHORTCUT_TOKEN=YOUR_SHORTCUT_API_TOKEN
```

Con tu token real:
```batch
set SHORTCUT_TOKEN=sk_test_abc123def456...
```

---

## 🧪 Probar Manualmente

### Ejecutar Script Manualmente

```powershell
# PowerShell as Admin
cd C:\Work\pm-reports
.\pm-daily-report.ps1

# O ejecutar el batch:
.\run-pm-report.bat
```

### Verificar Logs

```powershell
# Ver último reporte generado
Get-ChildItem C:\Work\pm-reports\*.md | Sort-Object LastWriteTime -Descending | Select-Object -First 1 | Get-Content

# O en Slack - debería haber un mensaje nuevo en #dev-daily
```

---

## 📋 Verificar Tarea Programada

```powershell
# PowerShell as Admin
Get-ScheduledTask -TaskName "PM Daily Report"

# Ver detalles completos
Get-ScheduledTask -TaskName "PM Daily Report" | Get-ScheduledTaskInfo
```

---

## 🛠️ Solucionar Problemas

### Problema: Tarea no se ejecuta a las 9:10 AM

**Solución:**
1. Verificar que Windows esté encendido a las 9:10 AM
2. Verificar que Task Scheduler esté habilitado:
   ```powershell
   Get-Service -Name Schedule
   # Debe mostrar "Running"
   ```
3. En Task Scheduler, click derecho en tarea → **Run**

### Problema: Script falla silenciosamente

**Solución:**
1. Activar logs en Task Scheduler:
   - Click derecho en tarea → **Properties**
   - Ir a **Conditions** tab
   - Marcar: "Log On as" → usar cuenta con permisos

2. Verificar event log:
   ```powershell
   Get-WinEvent -LogName Microsoft-Windows-TaskScheduler/Operational | Select-Object -First 10
   ```

### Problema: Slack no recibe mensajes

**Verificar:**
1. Webhook URL es correcto en `run-pm-report.bat`
2. Webhook aún está activo (webhooks expiran a veces)
3. Ejecutar manualmente para ver errores:
   ```powershell
   .\pm-daily-report.ps1
   ```

---

## 📊 Qué Incluye el Reporte Automático

✅ **Diario a las 9:10 AM:**
- Estado de iteraciones activas
- Desarrolladores en punto crítico
- Acciones inmediatas recomendadas
- Métricas clave
- Enlace al reporte detallado

✅ **Envía a Slack:**
- Mensaje formateado con bloques (SIN emojis Unicode)
- Texto claro y legible
- Timestamp actualizado
- Link al archivo markdown generado

**Nota:** Los emojis Unicode no se renderizan bien en Slack webhooks, así que el mensaje usa solo text formatting (*negrita*, [CRITICAL], etc.)

---

## 🔄 Actualizar Frecuencia

Para cambiar la hora de ejecución:

1. Task Scheduler → Click derecho en "PM Daily Report"
2. **Properties** → **Triggers**
3. Seleccionar trigger → **Edit**
4. Cambiar **Time** a la nueva hora
5. Click **OK**

---

## 🚀 Próximos Pasos

- [ ] Copiar `SHORTCUT_TOKEN` desde Shortcut API
- [ ] Ejecutar Setup en Task Scheduler (Paso 1-5)
- [ ] Probar manualmente: `.\run-pm-report.bat`
- [ ] Verificar mensaje en Slack #dev-daily
- [ ] Esperar a mañana 9:10 AM para confirmación automática

---

## 📞 Soporte

Si necesitas modificar:
- **Hora de ejecución:** Editar en Task Scheduler → Triggers
- **Webhook de Slack:** Editar en `run-pm-report.bat`
- **Script principal:** Editar `pm-daily-report.ps1`

**Log de ejecuciones:** Ver en `C:\Work\pm-reports\*.md` (archivos con timestamp)

---

**Last Updated:** 2026-02-24
**Status:** Ready to Deploy ✅
