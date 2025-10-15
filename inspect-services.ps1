# Windows Services Inspector with GUI (WinForms)
# Filename: inspect-services.ps1
# Usage: Run in PowerShell (preferably elevated). The script shows installed Windows services,
# allows filtering, and provides Start / Stop / Restart and Details actions.

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Helper: get services
function Get-ServiceList {
    param(
        [string]$NameFilter = ''
    )
    if ([string]::IsNullOrWhiteSpace($NameFilter)) {
        Get-Service | Sort-Object -Property Status, Name
    } else {
        Get-Service | Where-Object { $_.Name -like "*$NameFilter*" -or $_.DisplayName -like "*$NameFilter*" } | Sort-Object -Property Status, Name
    }
}

# Build form
$form = New-Object System.Windows.Forms.Form
$form.Text = "Windows Services Inspector"
$form.Size = New-Object System.Drawing.Size(900,600)
$form.StartPosition = "CenterScreen"

# Search box
$txtSearch = New-Object System.Windows.Forms.TextBox
$txtSearch.Location = New-Object System.Drawing.Point(10,10)
$txtSearch.Size = New-Object System.Drawing.Size(400,25)
$form.Controls.Add($txtSearch)

$btnRefresh = New-Object System.Windows.Forms.Button
$btnRefresh.Text = "Refresh"
$btnRefresh.Location = New-Object System.Drawing.Point(420,8)
$btnRefresh.Size = New-Object System.Drawing.Size(80,28)
$form.Controls.Add($btnRefresh)

# Services list (ListView)
$listView = New-Object System.Windows.Forms.ListView
$listView.Location = New-Object System.Drawing.Point(10,45)
$listView.Size = New-Object System.Drawing.Size(860,420)
$listView.View = 'Details'
$listView.FullRowSelect = $true
$listView.GridLines = $true
$listView.MultiSelect = $false

# Columns: Name, DisplayName, Status, StartType, ServiceType, MachineName
$listView.Columns.Add("Name",200) > $null
$listView.Columns.Add("Display Name",300) > $null
$listView.Columns.Add("Status",80) > $null
$listView.Columns.Add("Start Type",100) > $null
$listView.Columns.Add("Service Type",100) > $null
$listView.Columns.Add("Log On As",150) > $null

$form.Controls.Add($listView)

# Action buttons
$btnStart = New-Object System.Windows.Forms.Button
$btnStart.Text = "Start"
$btnStart.Location = New-Object System.Drawing.Point(10,480)
$btnStart.Size = New-Object System.Drawing.Size(100,30)
$form.Controls.Add($btnStart)

$btnStop = New-Object System.Windows.Forms.Button
$btnStop.Text = "Stop"
$btnStop.Location = New-Object System.Drawing.Point(120,480)
$btnStop.Size = New-Object System.Drawing.Size(100,30)
$form.Controls.Add($btnStop)

$btnRestart = New-Object System.Windows.Forms.Button
$btnRestart.Text = "Restart"
$btnRestart.Location = New-Object System.Drawing.Point(230,480)
$btnRestart.Size = New-Object System.Drawing.Size(100,30)
$form.Controls.Add($btnRestart)

$btnDetails = New-Object System.Windows.Forms.Button
$btnDetails.Text = "Details"
$btnDetails.Location = New-Object System.Drawing.Point(340,480)
$btnDetails.Size = New-Object System.Drawing.Size(100,30)
$form.Controls.Add($btnDetails)

$lblStatus = New-Object System.Windows.Forms.Label
$lblStatus.Location = New-Object System.Drawing.Point(10,520)
$lblStatus.Size = New-Object System.Drawing.Size(860,30)
$lblStatus.Text = "Ready"
$form.Controls.Add($lblStatus)

# Populate list
function Populate-ListView {
    param([string]$filter = '')
    $listView.Items.Clear()
    $services = Get-ServiceList -NameFilter $filter
    foreach ($s in $services) {
        # Try to read additional info like StartType and LogOn
        $startType = ''
        $logOnAs = ''
        $serviceType = ''
        try {
            $wmi = Get-CimInstance -ClassName Win32_Service -Filter "Name='$($s.Name)'" -ErrorAction Stop
            $startType = $wmi.StartMode
            $serviceType = $wmi.ServiceType
            $logOnAs = $wmi.StartName
        } catch {
            $startType = 'Unknown'
            $logOnAs = 'Unknown'
            $serviceType = 'Unknown'
        }

        $item = New-Object System.Windows.Forms.ListViewItem($s.Name)
        $item.SubItems.Add($s.DisplayName) > $null
        $item.SubItems.Add($s.Status.ToString()) > $null
        $item.SubItems.Add($startType) > $null
        $item.SubItems.Add($serviceType) > $null
        $item.SubItems.Add($logOnAs) > $null
        $listView.Items.Add($item) > $null
    }
    $lblStatus.Text = "Found $($listView.Items.Count) services"
}

# Button events
$btnRefresh.Add_Click({
    Populate-ListView -filter $txtSearch.Text
})

$txtSearch.Add_KeyDown({
    if ($_.KeyCode -eq 'Enter') { Populate-ListView -filter $txtSearch.Text }
})

# Selected service helper
function Get-SelectedService {
    if ($listView.SelectedItems.Count -eq 0) { return $null }
    $sel = $listView.SelectedItems[0].Text
    return Get-Service -Name $sel -ErrorAction SilentlyContinue
}

# Start
$btnStart.Add_Click({
    $svc = Get-SelectedService
    if (-not $svc) { [System.Windows.Forms.MessageBox]::Show('Please select a service.','Info') | Out-Null; return }
    try {
        Start-Service -InputObject $svc -ErrorAction Stop
        $lblStatus.Text = "Service '$($svc.Name)' gestartet"
        Populate-ListView -filter $txtSearch.Text
    } catch {
        [System.Windows.Forms.MessageBox]::Show("Fehler beim Starten: $($_.Exception.Message)",'Error') | Out-Null
    }
})

# Stop
$btnStop.Add_Click({
    $svc = Get-SelectedService
    if (-not $svc) { [System.Windows.Forms.MessageBox]::Show('Please select a service.','Info') | Out-Null; return }
    try {
        Stop-Service -InputObject $svc -Force -ErrorAction Stop
        $lblStatus.Text = "Service '$($svc.Name)' gestoppt"
        Populate-ListView -filter $txtSearch.Text
    } catch {
        [System.Windows.Forms.MessageBox]::Show("Fehler beim Stoppen: $($_.Exception.Message)",'Error') | Out-Null
    }
})

# Restart
$btnRestart.Add_Click({
    $svc = Get-SelectedService
    if (-not $svc) { [System.Windows.Forms.MessageBox]::Show('Please select a service.','Info') | Out-Null; return }
    try {
        Restart-Service -InputObject $svc -Force -ErrorAction Stop
        $lblStatus.Text = "Service '$($svc.Name)' neu gestartet"
        Populate-ListView -filter $txtSearch.Text
    } catch {
        [System.Windows.Forms.MessageBox]::Show("Fehler beim Neustarten: $($_.Exception.Message)",'Error') | Out-Null
    }
})

# Details
$btnDetails.Add_Click({
    $svc = Get-SelectedService
    if (-not $svc) { [System.Windows.Forms.MessageBox]::Show('Please select a service.','Info') | Out-Null; return }
    try {
        $wmi = Get-CimInstance -ClassName Win32_Service -Filter "Name='$($svc.Name)'"
        $details = @()
        $details += "Name: $($wmi.Name)"
        $details += "DisplayName: $($wmi.DisplayName)"
        $details += "State: $($wmi.State)"
        $details += "Status: $($wmi.Status)"
        $details += "StartMode: $($wmi.StartMode)"
        $details += "StartName: $($wmi.StartName)"
        $details += "ServiceType: $($wmi.ServiceType)"
        $details += "PathName: $($wmi.PathName)"
        $details += "ExitCode: $($wmi.ExitCode)"
        $details += "ServiceSpecificExitCode: $($wmi.ServiceSpecificExitCode)"
        $details += "Description: $($wmi.Description)"
        [System.Windows.Forms.MessageBox]::Show(($details -join "`n"),"Service Details") | Out-Null
    } catch {
        [System.Windows.Forms.MessageBox]::Show("Fehler beim Lesen der Details: $($_.Exception.Message)",'Error') | Out-Null
    }
})

# Double click to show details
$listView.Add_DoubleClick({
    $btnDetails.PerformClick()
})

# Initial populate
Populate-ListView

# Run form
[void]$form.ShowDialog()
