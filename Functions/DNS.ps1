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