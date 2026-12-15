function Get-SystemHealth {
    [CmdletBinding()]
    param()

    try {
        $os = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
        $cpu = Get-CimInstance Win32_Processor -ErrorAction Stop
        $system = Get-CimInstance Win32_ComputerSystem -ErrorAction Stop

        $totalRAM = [math]::Round($os.TotalVisibleMemorySize / 1MB, 2)
        $freeRAM = [math]::Round($os.FreePhysicalMemory / 1MB, 2)
        $usedRAM = [math]::Round($totalRAM - $freeRAM, 2)
        $ramUsage = [math]::Round(
            (1 - ($os.FreePhysicalMemory / $os.TotalVisibleMemorySize)) * 100, 2
        )

        $uptime = (Get-Date) - $os.LastBootUpTime

        [PSCustomObject]@{
            ComputerName = $env:COMPUTERNAME
            Manufacturer = $system.Manufacturer
            Model        = $system.Model
            Windows      = $os.Caption
            Version      = $os.Version
            Build        = $os.BuildNumber
            Architecture = $os.OSArchitecture
            CPU          = ($cpu.Name -join "; ")
            CPUUsage     = [math]::Round(
                ($cpu | Measure-Object LoadPercentage -Average).Average, 2
            )
            TotalRAM_GB  = $totalRAM
            UsedRAM_GB   = $usedRAM
            FreeRAM_GB   = $freeRAM
            RAMUsage_Pct = $ramUsage
            LastBoot     = $os.LastBootUpTime
            Uptime       = "$($uptime.Days)d $($uptime.Hours)h $($uptime.Minutes)m"
            ReportTime   = Get-Date
        }
    }
    catch {
        throw "System health collection failed: $($_.Exception.Message)"
    }
}

Export-ModuleMember -Function Get-SystemHealth
