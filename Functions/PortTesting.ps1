function Test-TCPPortConnectivity {

    param(
        [string]$ComputerName = "google.com",
        [int]$Port = 443
    )

    $Client = New-Object System.Net.Sockets.TcpClient

    try {

        $AsyncResult = $Client.BeginConnect(
            $ComputerName,
            $Port,
            $null,
            $null
        )

        $Connected = $AsyncResult.AsyncWaitHandle.WaitOne(2000, $false)

        if ($Connected -and $Client.Connected) {
            $Client.EndConnect($AsyncResult)
            $Status = "Open"
        }
        else {
            $Status = "Closed or Timed Out"
        }

    }
    catch {
        $Status = "Closed or Unreachable"
    }
    finally {
        $Client.Close()
    }

    [PSCustomObject]@{
        ComputerName = $ComputerName
        Port         = $Port
        Protocol     = "TCP"
        Status       = $Status
    }

}


function Test-CommonNetworkPorts {

    param(
        [string]$ComputerName = "localhost"
    )

    $Ports = @(
        @{ Name = "HTTP"; Port = 80 }
        @{ Name = "HTTPS"; Port = 443 }
        @{ Name = "RDP"; Port = 3389 }
        @{ Name = "SMB"; Port = 445 }
        @{ Name = "SSH"; Port = 22 }
        @{ Name = "DNS"; Port = 53 }
    )

    foreach ($PortInfo in $Ports) {

        $Client = New-Object System.Net.Sockets.TcpClient

        try {

            $AsyncResult = $Client.BeginConnect(
                $ComputerName,
                $PortInfo.Port,
                $null,
                $null
            )

            $Connected = $AsyncResult.AsyncWaitHandle.WaitOne(2000, $false)

            if ($Connected -and $Client.Connected) {
                $Client.EndConnect($AsyncResult)
                $Status = "Open"
            }
            else {
                $Status = "Closed or Timed Out"
            }

        }
        catch {
            $Status = "Closed or Unreachable"
        }
        finally {
            $Client.Close()
        }

        [PSCustomObject]@{
            ComputerName = $ComputerName
            Service      = $PortInfo.Name
            Port         = $PortInfo.Port
            Status       = $Status
        }

    }

}