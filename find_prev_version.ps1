Write-Host "=== Buscando versão anterior do Rithmic Trader Pro ==="
Write-Host ""

# Method 1: Search by ProductCode GUID from the MSI log
Write-Host "1. Buscando pelo ProductCode: {5F568B5D-D04D-4D9A-B592-373622E7D17E}"
$guid = "{5F568B5D-D04D-4D9A-B592-373622E7D17E}"
$paths = @(
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Installer\UserData\*\Products\*\$guid",
    "HKLM:\SOFTWARE\Classes\Installer\Products\*\$guid",
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\$guid",
    "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\$guid"
)

$found = $false
foreach ($path in $paths) {
    if (Test-Path $path) {
        $props = Get-ItemProperty -Path $path
        Write-Host "  Encontrado em: $path"
        Write-Host "  DisplayName: $($props.DisplayName)"
        Write-Host "  DisplayVersion: $($props.DisplayVersion)"
        Write-Host "  Publisher: $($props.Publisher)"
        Write-Host "  InstallDate: $($props.InstallDate)"
        Write-Host "  UninstallString: $($props.UninstallString)"
        Write-Host ""
        $found = $true
    }
}

# Also search using the GUID as a subkey under Products
$productsPaths = @(
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Installer\UserData\S-1-5-18\Products",
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Installer\UserData\*\Products"
)

# The GUID {5F568B5D-D04D-4D9A-B592-373622E7D17E} needs to be converted to MSI format
# MSI format: each segment reversed, then no dashes
$msiGuid = "5F568B5D-D04D-4D9A-B592-373622E7D17E"
$parts = $msiGuid -split '-'
$msiFormatted = ""
for ($i = 0; $i -le 3; $i++) {
    $segment = $parts[$i]
    $reversed = ""
    for ($j = $segment.Length - 2; $j -ge 0; $j -= 2) {
        $reversed += $segment.Substring($j, 2)
    }
    $msiFormatted += $reversed
}
$msiFormatted += $parts[4]
Write-Host "  MSI format GUID: $msiFormatted"
Write-Host ""

# Method 2: Search for Rithmic / Omnesys in installed programs
Write-Host "2. Buscando programas Rithmic / Omnesys instalados..."
$lookup = @(
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*",
    "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*",
    "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*"
)

foreach ($look in $lookup) {
    $items = Get-ItemProperty -Path $look -ErrorAction SilentlyContinue
    foreach ($item in $items) {
        if ($item.DisplayName -match "(Rithmic|Omnesys|R Trader)") {
            Write-Host "  DisplayName : $($item.DisplayName)"
            Write-Host "  DisplayVersion : $($item.DisplayVersion)"
            Write-Host "  Publisher : $($item.Publisher)"
            Write-Host "  InstallLocation : $($item.InstallLocation)"
            Write-Host "  UninstallString : $($item.UninstallString)"
            Write-Host "  PSPath : $($item.PSPath)"
            Write-Host "  ProductCode : $($item.sProductCode)"
            Write-Host "---"
        }
    }
}

# Method 3: Check with WMI
Write-Host "3. Buscando com WMI..."
$wmi = Get-WmiObject Win32_Product | Where-Object { $_.Name -match "(Rithmic|Omnesys|R Trader)" } 2>$null
foreach ($p in $wmi) {
    Write-Host "  Name: $($p.Name)"
    Write-Host "  Version: $($p.Version)"
    Write-Host "  Vendor: $($p.Vendor)"
    Write-Host "  IdentifyingNumber: $($p.IdentifyingNumber)"
    Write-Host "  InstallDate: $($p.InstallDate)"
    Write-Host "  InstallLocation: $($p.InstallLocation)"
    Write-Host "---"
}

# Method 4: Check Program Files for Rithmic folders
Write-Host "4. Verificando pastas do programa..."
$folders = @(
    "C:\Program Files\Rithmic\*",
    "C:\Program Files (x86)\Rithmic\*",
    "C:\Program Files\Omnesys\*",
    "C:\Program Files (x86)\Omnesys\*"
)
foreach ($folder in $folders) {
    if (Test-Path $folder) {
        Write-Host "  Pasta encontrada: $folder"
        Get-ChildItem -Path $folder | ForEach-Object { Write-Host "    $($_.Name) - $($_.LastWriteTime)" }
        Write-Host ""
    }
}

# Method 5: Check Windows Installer for cached packages
Write-Host "5. Verificando versão anterior na pasta do instalador..."
$installerFolders = @("$env:windir\Installer", "$env:ProgramData\Package Cache")
foreach ($f in $installerFolders) {
    if (Test-Path $f) {
        $msiFiles = Get-ChildItem -Path $f -Filter "*.msi" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 20
        foreach ($msi in $msiFiles) {
            try {
                $installer = New-Object -ComObject WindowsInstaller.Installer
                $db = $installer.GetType().InvokeMember('OpenDatabase', [System.Reflection.BindingFlags]::InvokeMethod, $null, $installer, @($msi.FullName, 32))
                $pname = $db.GetType().InvokeMember('get_Property', [System.Reflection.BindingFlags]::InvokeMethod, $null, $db, @("ProductName"))
                $pver = $db.GetType().InvokeMember('get_Property', [System.Reflection.BindingFlags]::InvokeMethod, $null, $db, @("ProductVersion"))
                if ($pname -match "(Rithmic|Omnesys|R Trader)") {
                    Write-Host "$($msi.FullName)"
                    Write-Host "  ProductName: $pname, Version: $pver"
                }
            } catch {}
        }
    }
}

Write-Host "`n=== FIM ==="
