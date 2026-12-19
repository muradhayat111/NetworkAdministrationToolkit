
function Get-NetworkConnectivity {

    param(
        [string]$Target = "8.8.8.8"
    )

    $PingResult = Test-Connection -ComputerName $Target -Count 4 -ErrorAction SilentlyContinue

    if ($PingResult) {

        [PSCustomObject]@{
            Target          = $Target
            Status          = "Connected"
            PacketsSent     = 4
            PacketsReceived = $PingResult.Count
            AverageLatency  = [math]::Round(
                ($PingResult | Measure-Object -Property ResponseTime -Average).Average,
                2
            )
        }

    }
    else {

        [PSCustomObject]@{
            Target          = $Target
            Status          = "Unreachable"
            PacketsSent     = 4
            PacketsReceived = 0
            AverageLatency  = "N/A"
        }

    }

}


function Test-LocalNetworkConnectivity {

    $Gateway = Get-NetIPConfiguration |
        Where-Object { $_.IPv4DefaultGateway } |
        Select-Object -First 1

    if ($null -eq $Gateway) {

        [PSCustomObject]@{
            Gateway = "Not Found"
            Status  = "Failed"
            Details = "No default gateway configured"
        }

        return
    }

    $GatewayAddress = $Gateway.IPv4DefaultGateway.NextHop

    $Connection = Test-Connection -ComputerName $GatewayAddress -Count 2 -Quiet -ErrorAction SilentlyContinue

    [PSCustomObject]@{
        Gateway = $GatewayAddress
        Status  = if ($Connection) { "Connected" } else { "Unreachable" }
        Details = "Local gateway connectivity test"
    }

}

function Test-InternetConnectivity {

    param(
        [string]$Target = "www.microsoft.com",
        [int]$Port = 443
    )

    $Connection = Test-NetConnection `
        -ComputerName $Target `
        -Port $Port `
        -InformationLevel Quiet `
        -WarningAction SilentlyContinue

    [PSCustomObject]@{
        Target = $Target
        Port   = $Port
        Status = if ($Connection) { "Connected" } else { "Unreachable" }
    }

}

function Test-DNSConnectivity {

    param(
        [string]$DNSServer = "8.8.8.8"
    )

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
        DNSServer = $DNSServer
        Port      = 53
        Status    = $Status
        Protocol  = "DNS"
    }

}