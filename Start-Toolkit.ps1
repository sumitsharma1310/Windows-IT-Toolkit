# Windows IT Toolkit
# Author: Sumit Sharma
# Version: 0.1.0
# Read-only Windows administration and diagnostics toolkit

$ErrorActionPreference = "Stop"

# Import diagnostic modules
$modulePath = Join-Path $PSScriptRoot "Modules"

Import-Module "$modulePath\SystemHealth.psm1" -Force
Import-Module "$modulePath\DiskHealth.psm1" -Force
Import-Module "$modulePath\PendingReboot.psm1" -Force
Import-Module "$modulePath\NetworkHealth.psm1" -Force

function Show-Header {
    param([string]$Title)

    Write-Host "`n================================================" -ForegroundColor Cyan
    Write-Host " $Title" -ForegroundColor Cyan
    Write-Host "================================================" -ForegroundColor Cyan
}

function Show-SystemHealth {
    Show-Header "SYSTEM HEALTH DIAGNOSTICS"
    Get-SystemHealth | Format-List | Out-Host
}

function Show-DiskHealth {
    Show-Header "DISK HEALTH DIAGNOSTICS"
    Get-DiskHealth | Format-Table -AutoSize | Out-Host
}

function Show-PendingReboot {
    Show-Header "PENDING REBOOT CHECK"

    $reboot = Get-PendingReboot

    $reboot | Format-List | Out-Host

    if ($reboot.RebootRequired) {
        Write-Host "Pending reboot detected." -ForegroundColor Yellow
    }
    else {
        Write-Host "No pending reboot detected." -ForegroundColor Green
    }
}

function Show-NetworkHealth {
    Show-Header "NETWORK DIAGNOSTICS"

    $network = Get-NetworkHealth

    $network | Select-Object InternetTarget, InternetPing,
        DNSStatus, DNSPassed, DNSFailed, CheckedAt |
        Format-List | Out-Host

    Write-Host "DNS TEST RESULTS" -ForegroundColor Cyan

    $network.DNSResults |
        Format-Table -AutoSize | Out-Host

    Write-Host "NETWORK ADAPTERS" -ForegroundColor Cyan

    $network.Adapters |
        Format-Table Adapter, AdapterType, LinkSpeed,
        IPv4Address, GatewayReachable -AutoSize | Out-Host
}

function Invoke-Diagnostic {
    param([scriptblock]$Action)

    try {
        & $Action
    }
    catch {
        Write-Host "Diagnostic failed: $($_.Exception.Message)" `
            -ForegroundColor Red
    }
}

do {
    Clear-Host

    Show-Header "WINDOWS IT TOOLKIT"

    Write-Host " Version 0.1.0 | Developed by Sumit Sharma"
    Write-Host ""

    Write-Host " [1] System Health Diagnostics"
    Write-Host " [2] Disk Health Diagnostics"
    Write-Host " [3] Pending Reboot Check"
    Write-Host " [4] Network Diagnostics"
    Write-Host " [5] Run All Diagnostics" -ForegroundColor Green
    Write-Host " [0] Exit Toolkit" -ForegroundColor Red

    Write-Host ""
    $choice = Read-Host "Select an option"

    switch ($choice) {
        "1" {
            Invoke-Diagnostic { Show-SystemHealth }
        }
        "2" {
            Invoke-Diagnostic { Show-DiskHealth }
        }
        "3" {
            Invoke-Diagnostic { Show-PendingReboot }
        }
        "4" {
            Invoke-Diagnostic { Show-NetworkHealth }
        }
        "5" {
            Invoke-Diagnostic { Show-SystemHealth }
            Invoke-Diagnostic { Show-DiskHealth }
            Invoke-Diagnostic { Show-PendingReboot }
            Invoke-Diagnostic { Show-NetworkHealth }
        }
        "0" {
            Write-Host "Thank you for using Windows IT Toolkit." `
                -ForegroundColor Cyan
        }
        default {
            Write-Host "Invalid selection. Please try again." `
                -ForegroundColor Yellow
        }
    }

    if ($choice -ne "0") {
        Read-Host "`nPress Enter to return to the main menu" |
            Out-Null
    }

} while ($choice -ne "0")
