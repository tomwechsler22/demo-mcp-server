# Anleitung: Windows Services Inspector (PowerShell GUI)

Diese Anleitung beschreibt, wie Sie das PowerShell-Skript `inspect-services.ps1` im Verzeichnis ausführen und nutzen können. Das Skript zeigt installierte Windows-Dienste an und erlaubt Start / Stop / Restart sowie Detailansicht.

## Voraussetzungen

- Windows 10/11 oder Windows Server
- PowerShell (Windows PowerShell 5.1 oder PowerShell 7.x). Das Script verwendet Windows Forms und läuft am besten unter Windows PowerShell 5.1. Unter PowerShell 7 kann Windows.Forms eingeschränkt sein.
- Administratorrechte für Aktionen wie Start/Stop/Restart von Diensten.

## Dateien

- `inspect-services.ps1` — Das Hauptskript mit GUI.
- `anleitung.md` — Diese Anleitung.

## Schritt 1 — PowerShell als Administrator starten

1. Öffnen Sie das Startmenü.
2. Tippen Sie `powershell`.
3. Rechtsklick auf `Windows PowerShell` und wählen Sie `Als Administrator ausführen`.

> Hinweis: Einige Service-Aktionen erfordern Administratorrechte.

## Schritt 2 — Execution Policy prüfen (optional)

Um das Skript ausführen zu können, stellen Sie sicher, dass die Execution Policy das Ausführen lokal gespeicherter Skripte erlaubt.

In der Administrator-PowerShell können Sie temporär die Policy für die aktuelle Sitzung anpassen:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

Dies ändert die Policy nur für die laufende PowerShell-Instanz.

## Schritt 3 — Skript ausführen

Wechseln Sie in das Verzeichnis, in dem sich `inspect-services.ps1` befindet, z.B.:

```powershell
cd 'C:\GitHub\demo-mcp-server'
```

Dann führen Sie das Skript aus:

```powershell
.\inspect-services.ps1
```

Das GUI-Fenster "Windows Services Inspector" sollte erscheinen.

## Benutzung des GUIs

- Suchfeld: Tippen Sie Teile eines Service-Namens oder der Anzeige-Namen ein und drücken Sie Enter oder klicken Sie `Refresh`.
- Liste: Wählen Sie eine Zeile aus, um sie zu markieren.
- Buttons:
  - `Start`: Startet den ausgewählten Dienst.
  - `Stop`: Stoppt den ausgewählten Dienst (mit Force).
  - `Restart`: Startet den Dienst neu.
  - `Details`: Zeigt erweiterte Informationen (Pfad, Start-Modus, Logon-Account, Beschreibung).
- Doppelklick auf einen Eintrag zeigt ebenfalls die Details.

## Fehlersuche und Tipps

- Falls die GUI nicht startet, prüfen Sie, ob `System.Windows.Forms` geladen werden kann (nur Windows PowerShell 5.1 garantiert volle Unterstützung).
- Aktionen können fehlschlagen, wenn der Dienst systemkritisch ist oder besondere Rechte benötigt werden.
- Für automatisierte Abfragen ohne GUI können Sie `Get-Service` direkt in der Konsole verwenden.

## Sicherheitshinweis

- Starten/Stoppen von Diensten kann die Stabilität des Systems beeinflussen. Führen Sie Änderungen vorsichtig aus und nur wenn Sie die Auswirkungen kennen.

## Optionale Verbesserungen

- Protokollierung von Aktionen in eine Logdatei.
- Filtern nach StartType, Status oder LogOnAccount.
- Export-Funktion (CSV/JSON) für die Diensteliste.

---

Wenn Sie möchten, kann ich das Skript erweitern (z.B. zusätzliche Filter, Export oder eine Suche über Remote-Computer). Sagen Sie mir, welche Features Sie als nächstes möchten.