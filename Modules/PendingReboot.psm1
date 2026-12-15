function Get-PendingReboot {
    [CmdletBinding()]
    param()

    $cbs = Test-Path `
        "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending"

    $windowsUpdate = Test-Path `
        "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired"

    $sessionManager = Get-ItemProperty `
        -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager" `
        -ErrorAction Stop

    $pendingFileRename = [bool]$sessionManager.PendingFileRenameOperations

    $activeName = (Get-ItemProperty `
        -Path "HKLM:\SYSTEM\CurrentControlSet\Control\ComputerName\ActiveComputerName" `
        -ErrorAction Stop).ComputerName

    $configuredName = (Get-ItemProperty `
        -Path "HKLM:\SYSTEM\CurrentControlSet\Control\ComputerName\ComputerName" `
        -ErrorAction Stop).ComputerName

    $computerRename = $activeName -ne $configuredName

    $rebootRequired = $cbs -or $windowsUpdate -or `
        $pendingFileRename -or $computerRename

    [PSCustomObject]@{
        RebootRequired              = $rebootRequired
        ComponentBasedServicing     = $cbs
        WindowsUpdate               = $windowsUpdate
        PendingFileRenameOperations = $pendingFileRename
        PendingComputerRename       = $computerRename
        CheckedAt                   = Get-Date
    }
}

Export-ModuleMember -Function Get-PendingReboot
