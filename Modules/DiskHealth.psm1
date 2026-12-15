function Get-DiskHealth {
    [CmdletBinding()]
    param()

    try {
        $disks = Get-CimInstance Win32_LogicalDisk `
            -Filter "DriveType = 3" -ErrorAction Stop

        foreach ($disk in $disks) {
            if ($disk.Size -le 0) {
                continue
            }

            $total = [math]::Round($disk.Size / 1GB, 2)
            $free = [math]::Round($disk.FreeSpace / 1GB, 2)
            $used = [math]::Round(
                ($disk.Size - $disk.FreeSpace) / 1GB, 2
            )
            $freePct = [math]::Round(
                ($disk.FreeSpace / $disk.Size) * 100, 2
            )

            $status = if ($freePct -lt 10) {
                "Critical"
            }
            elseif ($freePct -lt 20) {
                "Warning"
            }
            else {
                "Healthy"
            }

            [PSCustomObject]@{
                Drive       = $disk.DeviceID
                Label       = $disk.VolumeName
                FileSystem  = $disk.FileSystem
                TotalGB     = $total
                UsedGB      = $used
                FreeGB      = $free
                FreePercent = $freePct
                Status      = $status
            }
        }
    }
    catch {
        throw "Disk health collection failed: $($_.Exception.Message)"
    }
}

Export-ModuleMember -Function Get-DiskHealth
