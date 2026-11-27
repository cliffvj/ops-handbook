# PB-006 Bad patch / rollback

| Field | Value |
|---|---|
| Owner | <security/ops lead> |
| Severity | Medium/High |
| Trigger | Post-update boot failure, app outage, performance regression, vendor advisory |
| Incident lead | <ONCALL> |
| Last reviewed | YYYY-MM-DD |
| Last exercised | YYYY-MM-DD |

## 1. Decide
- Scope: one host, one ring, or all? **Pause deployment immediately** (Intune update ring pause, WSUS decline, stop Azure Update Manager schedules).

## 2. Contain
```powershell
# Intune: pause rings in portal (Update rings > Pause) or via Graph
```
- Hold remaining rings; communicate to stakeholders.

## 3. Rollback options
| Situation | Action |
|---|---|
| Quality update causing issue | `wusa /uninstall /kb:<number> /quiet /norestart` or `DISM /Online /Remove-Package /PackageName:<pkg>` |
| Feature update (within 10 days) | Settings > Recovery > Go back, or `DISM /Online /Initiate-OSUninstall` |
| Server will not boot | Boot to WinRE > Uninstall latest quality update; or restore VM checkpoint/backup |
| Driver update | Roll back driver; block via driver update policy |

```powershell
Get-HotFix | Sort InstalledOn -Descending | Select -First 5
```

## 4. Recover and prevent
1. Validate service and application health after rollback.
2. Block the KB until a fix is released (WUfB update block, WSUS decline, hide update).
3. Report to Microsoft support if a regression; record in change log.
4. Add test cases to the pilot ring checklist.
