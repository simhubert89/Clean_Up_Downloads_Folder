 <#
.SYNOPSIS
  PowerShell script to clean the Downloads folder for all users by deleting files older than a specified retention period (default: 3 days).
  Logs all deletions in a log file created in the system's temporary directory ($env:TEMP).

.NOTES
  Run as Administrator to ensure access to all user folders.
#>

$logfile = Join-Path -Path $env:TEMP -ChildPath "FileDeletion.log"
Set-Content -Path $logfile -Value "=== File Deletion Log - $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') ===`n"


$retention = 3


$users = Get-ChildItem "$env:SystemDrive\Users"

foreach ($user in $users) {
    $downloads = Join-Path -Path $user.FullName -ChildPath "Downloads"

    if (Test-Path $downloads) {
        $files = Get-ChildItem $downloads -File -Force -ErrorAction SilentlyContinue

        foreach ($file in $files) {
            if ($file.CreationTime -lt (Get-Date).AddDays(-$retention)) {
                try {
                    $message = "File deleted: $($file.FullName), User: $($user.Name), Date: $(Get-Date -Format 'yyyy-MM-dd')"
                    Add-Content -Path $logfile -Value $message
                    Remove-Item $file.FullName -Force -ErrorAction Stop
                }
                catch {
                    $err = "ERROR deleting $($file.FullName): $($_.Exception.Message)"
                    Add-Content -Path $logfile -Value $err
                }
            }
        }
    }
}

