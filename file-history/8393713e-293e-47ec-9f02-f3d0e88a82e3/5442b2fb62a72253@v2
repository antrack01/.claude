$msiPath = 'C:\Users\spect\Documents\rtraderpro-Apex.msi'

try {
    $installer = New-Object -ComObject WindowsInstaller.Installer
    $db = $installer.GetType().InvokeMember('OpenDatabase', [System.Reflection.BindingFlags]::InvokeMethod, $null, $installer, @($msiPath, 0))

    # Properties
    $view = $db.GetType().InvokeMember('OpenView', [System.Reflection.BindingFlags]::InvokeMethod, $null, $db, @('SELECT Property,Value FROM Property'))
    $view.GetType().InvokeMember('Execute', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view, $null)
    Write-Host "=== PROPERTIES ==="
    $r = $view.GetType().InvokeMember('Fetch', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view, $null)
    while ($r -ne $null) {
        $prop = $r.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r, @(1))
        $val = $r.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r, @(2))
        Write-Host "$prop = $val"
        $r = $view.GetType().InvokeMember('Fetch', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view, $null)
    }

    # Launch conditions
    $view2 = $db.GetType().InvokeMember('OpenView', [System.Reflection.BindingFlags]::InvokeMethod, $null, $db, @('SELECT * FROM LaunchCondition'))
    $view2.GetType().InvokeMember('Execute', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view2, $null)
    Write-Host "`n=== LAUNCH CONDITIONS ==="
    $r2 = $view2.GetType().InvokeMember('Fetch', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view2, $null)
    while ($r2 -ne $null) {
        $cond = $r2.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r2, @(1))
        $desc = $r2.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r2, @(2))
        Write-Host "Condition: $cond"
        Write-Host "Description: $desc"
        Write-Host "---"
        $r2 = $view2.GetType().InvokeMember('Fetch', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view2, $null)
    }

    # Files
    $view3 = $db.GetType().InvokeMember('OpenView', [System.Reflection.BindingFlags]::InvokeMethod, $null, $db, @('SELECT File,FileName,FileSize FROM File'))
    $view3.GetType().InvokeMember('Execute', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view3, $null)
    Write-Host "`n=== FILES ==="
    $count = 0
    $r3 = $view3.GetType().InvokeMember('Fetch', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view3, $null)
    while ($r3 -ne $null -and $count -lt 100) {
        $fid = $r3.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r3, @(1))
        $fnameRaw = $r3.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r3, @(2))
        $fsize = $r3.GetType().InvokeMember('IntegerData', [System.Reflection.BindingFlags]::GetProperty, $null, $r3, @(3))
        # Clean up filename - remove short name prefix
        if ($fnameRaw -match '.+\|(.+)$') {
            $fname = $matches[1]
        } else {
            $fname = $fnameRaw.TrimStart('?')
        }
        Write-Host "$fname ($fsize bytes)"
        $count++
        $r3 = $view3.GetType().InvokeMember('Fetch', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view3, $null)
    }

    # RegLocator - prerequisite detection
    $view4 = $db.GetType().InvokeMember('OpenView', [System.Reflection.BindingFlags]::InvokeMethod, $null, $db, @('SELECT Signature_,RegKey,Name FROM RegLocator'))
    $view4.GetType().InvokeMember('Execute', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view4, $null)
    Write-Host "`n=== PREREQ REGISTRY CHECKS ==="
    $r4 = $view4.GetType().InvokeMember('Fetch', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view4, $null)
    while ($r4 -ne $null) {
        $sig = $r4.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r4, @(1))
        $key = $r4.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r4, @(2))
        $name = $r4.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r4, @(3))
        Write-Host "Sig: $sig"
        Write-Host "Key: $key"
        Write-Host "Name: $name"
        Write-Host "---"
        $r4 = $view4.GetType().InvokeMember('Fetch', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view4, $null)
    }

    # Check for .NET Framework search
    $view5 = $db.GetType().InvokeMember('OpenView', [System.Reflection.BindingFlags]::InvokeMethod, $null, $db, @('SELECT Signature_,PropertyName FROM CompLocator'))
    if ($view5 -ne $null) {
        $view5.GetType().InvokeMember('Execute', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view5, $null)
        Write-Host "`n=== COMPONENT LOCATORS ==="
        $r5 = $view5.GetType().InvokeMember('Fetch', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view5, $null)
        while ($r5 -ne $null) {
            $sig = $r5.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r5, @(1))
            $cid = $r5.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r5, @(2))
            Write-Host "Sig: $sig -> $cid"
            $r5 = $view5.GetType().InvokeMember('Fetch', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view5, $null)
        }
    }

    # Check for VC++ Redist search
    $view6 = $db.GetType().InvokeMember('OpenView', [System.Reflection.BindingFlags]::InvokeMethod, $null, $db, @('SELECT Signature_,Property FROM AppSearch'))
    if ($view6 -ne $null) {
        $view6.GetType().InvokeMember('Execute', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view6, $null)
        Write-Host "`n=== APPSEARCH ==="
        $r6 = $view6.GetType().InvokeMember('Fetch', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view6, $null)
        while ($r6 -ne $null) {
            $sig = $r6.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r6, @(1))
            $prop = $r6.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r6, @(2))
            Write-Host "Sig: $sig -> Property: $prop"
            $r6 = $view6.GetType().InvokeMember('Fetch', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view6, $null)
        }
    }

    # Check MsiAssembly table (for VC++ merge modules)
    try {
        $view7 = $db.GetType().InvokeMember('OpenView', [System.Reflection.BindingFlags]::InvokeMethod, $null, $db, @('SELECT ComponentId FROM MsiAssembly'))
        $view7.GetType().InvokeMember('Execute', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view7, $null)
        Write-Host "`n=== MSI ASSEMBLIES ==="
        $r7 = $view7.GetType().InvokeMember('Fetch', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view7, $null)
        while ($r7 -ne $null) {
            $cid = $r7.GetType().InvokeMember('StringData', [System.Reflection.BindingFlags]::GetProperty, $null, $r7, @(1))
            Write-Host "ComponentId: $cid"
            $r7 = $view7.GetType().InvokeMember('Fetch', [System.Reflection.BindingFlags]::InvokeMethod, $null, $view7, $null)
        }
    } catch {
        Write-Host "No MsiAssembly table"
    }

    # Check TargetPlatform info
    try {
        $view8 = $db.GetType().InvokeMember('OpenView', [System.Reflection.BindingFlags]::InvokeMethod, $null, $db, @('SELECT Platform,PlatformVersion FROM BBControl'))
        Write-Host "(BBControl check skipped - may not exist)"
    } catch {
        Write-Host "No BBControl table"
    }

} catch {
    Write-Host "ERROR: $_"
}
