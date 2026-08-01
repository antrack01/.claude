$msiPath = 'C:\Users\spect\Documents\rtraderpro-Apex.msi'
$installer = New-Object -ComObject WindowsInstaller.Installer
$db = $installer.GetType().InvokeMember('OpenDatabase', [System.Reflection.BindingFlags]::InvokeMethod, $null, $installer, @($msiPath, 0))

# Check VsdLaunchCondition for .NET version requirement
$view = $db.GetType().InvokeMember('OpenView', [System.Reflection.BindingFlags]::InvokeMethod, $null, $db, @("SELECT Key,Value FROM VsdLaunchCondition"))
try {
    $view.GetType().InvokeMember('Execute', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view, $null)
    $r = $view.GetType().InvokeMember('Fetch', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view, $null)
    Write-Host "=== VSD LAUNCH CONDITIONS ==="
    while ($r -ne $null) {
        $k = $r.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r, @(1))
        $v = $r.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r, @(2))
        Write-Host "$k = $v"
        $r = $view.GetType().InvokeMember('Fetch', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view, $null)
    }
} catch { Write-Host 'No VsdLaunchCondition table' }

# Check Signature table for file prereqs
$view5 = $db.GetType().InvokeMember('OpenView', [System.Reflection.BindingFlags]::InvokeMethod, $null, $db, @("SELECT Signature_,FileName,MinVersion FROM Signature"))
try {
    $view5.GetType().InvokeMember('Execute', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view5, $null)
    $r5 = $view5.GetType().InvokeMember('Fetch', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view5, $null)
    Write-Host "`n=== SIGNATURES (file prereqs) ==="
    while ($r5 -ne $null) {
        $sig = $r5.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r5, @(1))
        $fn = $r5.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r5, @(2))
        $mv = $r5.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r5, @(3))
        Write-Host "Sig: $sig | FileName: $fn | MinVersion: $mv"
        $r5 = $view5.GetType().InvokeMember('Fetch', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view5, $null)
    }
} catch { Write-Host 'No Signature table' }

# Check DrLocator
$view4 = $db.GetType().InvokeMember('OpenView', [System.Reflection.BindingFlags]::InvokeMethod, $null, $db, @("SELECT Signature_,Parent,Path,Depth FROM DrLocator"))
try {
    $view4.GetType().InvokeMember('Execute', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view4, $null)
    $r4 = $view4.GetType().InvokeMember('Fetch', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view4, $null)
    Write-Host "`n=== DIRECTORY LOCATORS ==="
    while ($r4 -ne $null) {
        $sig = $r4.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r4, @(1))
        $par = $r4.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r4, @(2))
        $path = $r4.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r4, @(3))
        $dep = $r4.GetType().InvokeMember('IntegerData', [System.Reflection.BindingFlags]::GetProperty, $null, $r4, @(4))
        Write-Host "Sig: $sig | Parent: $par | Path: $path | Depth: $dep"
        $r4 = $view4.GetType().InvokeMember('Fetch', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view4, $null)
    }
} catch { Write-Host 'No DrLocator table' }

# Check CustomAction
$view3 = $db.GetType().InvokeMember('OpenView', [System.Reflection.BindingFlags]::InvokeMethod, $null, $db, @("SELECT Action,Type,Source,Target FROM CustomAction"))
try {
    $view3.GetType().InvokeMember('Execute', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view3, $null)
    $r3 = $view3.GetType().InvokeMember('Fetch', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view3, $null)
    Write-Host "`n=== CUSTOM ACTIONS ==="
    while ($r3 -ne $null) {
        $act = $r3.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r3, @(1))
        $type = $r3.GetType().InvokeMember('IntegerData', [System.Reflection.BindingFlags]::GetProperty, $null, $r3, @(2))
        $src = $r3.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r3, @(3))
        $tgt = $r3.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r3, @(4))
        Write-Host "Action: $act | Type: $type | Source: $src | Target: $tgt"
        $r3 = $view3.GetType().InvokeMember('Fetch', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view3, $null)
    }
} catch { Write-Host 'No CustomAction table' }

# Check MsiAssemblyName for merge module info
try {
    $view6 = $db.GetType().InvokeMember('OpenView', [System.Reflection.BindingFlags]::InvokeMethod, $null, $db, @("SELECT Component_,Name,Value FROM MsiAssemblyName"))
    $view6.GetType().InvokeMember('Execute', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view6, $null)
    $r6 = $view6.GetType().InvokeMember('Fetch', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view6, $null)
    Write-Host "`n=== MSI ASSEMBLY NAMES ==="
    while ($r6 -ne $null) {
        $comp = $r6.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r6, @(1))
        $name = $r6.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r6, @(2))
        $val = $r6.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r6, @(3))
        Write-Host "Component: $comp | $name = $val"
        $r6 = $view6.GetType().InvokeMember('Fetch', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view6, $null)
    }
} catch { Write-Host 'No MsiAssemblyName table' }

# Check for binaries that might have VC++ dependency
Write-Host "`n=== PE DEPENDENCY CHECK ==="
$extractPath = [System.IO.Path]::Combine($env:TEMP, "rtrader_msi_extract")
if (!(Test-Path $extractPath)) { New-Item -ItemType Directory -Path $extractPath -Force | Out-Null }

# Extract the main exe for analysis
$view7 = $db.GetType().InvokeMember('OpenView', [System.Reflection.BindingFlags]::InvokeMethod, $null, $db, @("SELECT `File`,FileName FROM File"))
try {
    $view7.GetType().InvokeMember('Execute', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view7, $null)
    $r7 = $view7.GetType().InvokeMember('Fetch', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view7, $null)
    while ($r7 -ne $null) {
        $fid = $r7.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r7, @(1))
        $fnameRaw = $r7.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r7, @(2))
        $fname = $fnameRaw
        if ($fnameRaw -match '.+\|(.+)') { $fname = $matches[1] }
        Write-Host "FileId: $fid -> $fname"
        $r7 = $view7.GetType().InvokeMember('Fetch', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view7, $null)
    }
} catch { Write-Host 'File table query error' }

