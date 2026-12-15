function Get-NetworkHealth {
    [CmdletBinding()]
    param(
        [string[]]$TestDomains = @(
            "google.com",
            "microsoft.com",
            "example.com"
        ),
        [string]$InternetTarget = "1.1.1.1"
    )

    try {
        $adapters = Get-NetAdapter -ErrorAction Stop |
            Where-Object { $_.Status -eq "Up" }

        $internet = Test-Connection `
            -ComputerName $InternetTarget `
            -Count 1 -Quiet -ErrorAction SilentlyContinue

        $dnsResults = foreach ($domain in $TestDomains) {
            try {
                Resolve-DnsName -Name $domain `
                    -Type A -DnsOnly -ErrorAction Stop |
                    Out-Null

                [PSCustomObject]@{
                    Domain = $domain
                    Success = $true
                    Error = $null
                }
            }
            catch {
                [PSCustomObject]@{
                    Domain = $domain
                    Success = $false
                    Error = $_.Exception.Message
                }
            }
        }

        $passed = @($dnsResults |
            Where-Object { $_.Success }).Count

        $failed = @($dnsResults |
            Where-Object { -not $_.Success }).Count

        $dnsStatus = if ($passed -eq 0) {
            "Failed"
        }
        elseif ($failed -gt 0) {
            "Degraded"
        }
        else {
            "Healthy"
        }

        $adapterResults = foreach ($adapter in $adapters) {
            $config = Get-NetIPConfiguration `
                -InterfaceIndex $adapter.ifIndex

            $gateway = $config.IPv4DefaultGateway.NextHop
            $gatewayReachable = $null

            if ($gateway) {
                $gatewayReachable = Test-Connection `
                    -ComputerName ($gateway |
                        Select-Object -First 1) `
                    -Count 1 -Quiet `
                    -ErrorAction SilentlyContinue
            }

            [PSCustomObject]@{
                Adapter = $adapter.Name
                Description = $adapter.InterfaceDescription
                AdapterType = if ($adapter.HardwareInterface) {
                    "Physical"
                }
                else {
                    "Virtual"
                }
                LinkSpeed = $adapter.LinkSpeed
                MACAddress = $adapter.MacAddress
                IPv4Address = (
                    $config.IPv4Address.IPAddress -join ", "
                )
                DefaultGateway = ($gateway -join ", ")
                DNSServers = (
                    $config.DNSServer.ServerAddresses -join ", "
                )
                GatewayReachable = $gatewayReachable
            }
        }

        [PSCustomObject]@{
            InternetTarget = $InternetTarget
            InternetPing = $internet
            DNSStatus = $dnsStatus
            DNSPassed = $passed
            DNSFailed = $failed
            DNSResults = @($dnsResults)
            Adapters = @($adapterResults)
            CheckedAt = Get-Date
        }
    }
    catch {
        throw "Network diagnostics failed: $($_.Exception.Message)"
    }
}

Export-ModuleMember -Function Get-NetworkHealth
