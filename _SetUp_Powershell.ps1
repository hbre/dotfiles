
$modulePath = '' + (Get-Location) + [System.IO.Path]::DirectorySeparatorChar + "Powershell" + [System.IO.Path]::DirectorySeparatorChar + "Modules";
$CurrentValue = [Environment]::GetEnvironmentVariable("PSModulePath", "Machine")
if (!$CurrentValue.Contains($modulePath)) {    
    $newPath = $modulePath + [System.IO.Path]::PathSeparator + $CurrentValue
    Write-Host "Set PSModulePath to $newPath"
    [Environment]::SetEnvironmentVariable("PSModulePath", $newPath, "User")
}


# Install-Module -name PowershellGet -force
# Install-Module -name PackageManagement -force
# PowerShellGet\Install-Module posh-git -Scope CurrentUser -AllowPrerelease -Force
