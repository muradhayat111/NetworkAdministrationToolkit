function Get-NetworkHealth {

    $Adapters = Get-NetAdapter

    $IPConfiguration = Get-NetIPConfiguration

    $DNS = Get-DnsClientServerAddress

    $Gateway = $IPConfiguration |
        Where-Object { $_.IPv4DefaultGateway } |
        Select-Object -First 1

    $InternetConnection = Test-NetConnection `
        -ComputerName "www.microsoft.com" `
        -Port 443 `
        -InformationLevel Quiet `
        -WarningAction SilentlyContinue

    [PSCustomObject]@{
        ComputerName       = $env:COMPUTERNAME
        ActiveAdapters     = ($Adapters | Where-Object { $_.Status -eq "Up" }).Count
        IPv4Address        = ($IPConfiguration.IPv4Address.IPAddress -join ", ")
        DefaultGateway     = $Gateway.IPv4DefaultGateway.NextHop
        DNSServers         = ($DNS.ServerAddresses | Where-Object { $_.ServerAddresses } | Select-Object -ExpandProperty ServerAddresses -Unique) -join ", "
        InternetConnection = if ($InternetConnection) { "Available" } else { "Unavailable" }
        OverallStatus      = if ($InternetConnection -and $Gateway) { "Healthy" } else { "Check Required" }
    }

}

function Generate-NetworkHealthSummary {

    $Health = Get-NetworkHealth

    $Summary = @()

    $Summary += "NETWORK HEALTH SUMMARY"
    $Summary += "======================"
    $Summary += "Computer Name: $($Health.ComputerName)"
    $Summary += "Active Adapters: $($Health.ActiveAdapters)"
    $Summary += "IPv4 Address: $($Health.IPv4Address)"
    $Summary += "Default Gateway: $($Health.DefaultGateway)"
    $Summary += "DNS Servers: $($Health.DNSServers)"
    $Summary += "Internet Connection: $($Health.InternetConnection)"
    $Summary += "Overall Status: $($Health.OverallStatus)"

    $Summary -join "`r`n"

}