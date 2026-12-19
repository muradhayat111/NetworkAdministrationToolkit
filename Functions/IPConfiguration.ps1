
function Get-IPConfiguration {

    $Configurations = Get-NetIPConfiguration

    foreach ($Configuration in $Configurations) {

        [PSCustomObject]@{
            InterfaceAlias  = $Configuration.InterfaceAlias
            InterfaceIndex  = $Configuration.InterfaceIndex
            IPv4Address     = ($Configuration.IPv4Address.IPAddress -join ", ")
            IPv6Address     = ($Configuration.IPv6Address.IPAddress -join ", ")
            IPv4DefaultGateway = ($Configuration.IPv4DefaultGateway.NextHop -join ", ")
            IPv6DefaultGateway = ($Configuration.IPv6DefaultGateway.NextHop -join ", ")
            DNSServer       = ($Configuration.DNSServer.ServerAddresses -join ", ")
            NetProfile      = $Configuration.NetProfile.Name
        }

    }

}
