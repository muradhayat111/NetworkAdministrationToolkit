function Get-NetworkTroubleshooting {

    $IPConfiguration = Get-NetIPConfiguration

    $Adapters = Get-NetAdapter

    $DNS = Get-DnsClientServerAddress

    [PSCustomObject]@{
        ComputerName         = $env:COMPUTERNAME
        ActiveAdapters       = ($Adapters | Where-Object { $_.Status -eq "Up" }).Count
        DisconnectedAdapters = ($Adapters | Where-Object { $_.Status -ne "Up" }).Count
        IPv4Addresses        = ($IPConfiguration.IPv4Address.IPAddress -join ", ")
        DefaultGateways      = ($IPConfiguration.IPv4DefaultGateway.NextHop -join ", ")
        DNSServers           = ($DNS.ServerAddresses | Where-Object { $_ } | Select-Object -Unique) -join ", "
    }

}


function Test-DNSServerConnectivity {

    $DNSServers = Get-DnsClientServerAddress |
        Where-Object { $_.ServerAddresses }

    foreach ($Server in $DNSServers) {

        foreach ($DNSServer in $Server.ServerAddresses) {

            $Client = New-Object System.Net.Sockets.TcpClient

            try {

                $AsyncResult = $Client.BeginConnect(
                    $DNSServer,
                    53,
                    $null,
                    $null
                )

                $Connected = $AsyncResult.AsyncWaitHandle.WaitOne(2000, $false)

                if ($Connected -and $Client.Connected) {
                    $Client.EndConnect($AsyncResult)
                    $Status = "Reachable"
                }
                else {
                    $Status = "Unreachable or Timed Out"
                }

            }
            catch {
                $Status = "Unreachable"
            }
            finally {
                $Client.Close()
            }

            [PSCustomObject]@{
                InterfaceAlias = $Server.InterfaceAlias
                DNSServer      = $DNSServer
                Port           = 53
                Status         = $Status
            }

        }

    }

}
function Test-GatewayConnectivity {

    $Gateways = Get-NetIPConfiguration |
        Where-Object { $_.IPv4DefaultGateway }

    foreach ($Gateway in $Gateways) {

        $GatewayAddress = $Gateway.IPv4DefaultGateway.NextHop

        $Connection = Test-Connection `
            -ComputerName $GatewayAddress `
            -Count 4 `
            -Quiet `
            -ErrorAction SilentlyContinue

        [PSCustomObject]@{
            InterfaceAlias = $Gateway.InterfaceAlias
            GatewayAddress = $GatewayAddress
            Status         = if ($Connection) { "Reachable" } else { "Unreachable" }
        }

    }

}