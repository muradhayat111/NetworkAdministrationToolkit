function Get-RoutingInformation {

    $Routes = Get-NetRoute

    foreach ($Route in $Routes) {

        [PSCustomObject]@{
            DestinationPrefix = $Route.DestinationPrefix
            NextHop           = $Route.NextHop
            InterfaceAlias    = $Route.InterfaceAlias
            InterfaceIndex    = $Route.InterfaceIndex
            RouteMetric       = $Route.RouteMetric
            AddressFamily     = $Route.AddressFamily
            State             = $Route.State
        }

    }

}

function Get-DefaultGatewayInformation {

    $Gateways = Get-NetIPConfiguration |
        Where-Object { $_.IPv4DefaultGateway }

    foreach ($Gateway in $Gateways) {

        [PSCustomObject]@{
            InterfaceAlias = $Gateway.InterfaceAlias
            InterfaceIndex = $Gateway.InterfaceIndex
            GatewayAddress = $Gateway.IPv4DefaultGateway.NextHop
            IPv4Address    = $Gateway.IPv4Address.IPAddress -join ", "
            DNSServers     = $Gateway.DNSServer.ServerAddresses -join ", "
        }

    }

}