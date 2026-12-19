function Get-NetworkProfiles {

    $Profiles = Get-NetConnectionProfile

    foreach ($Profile in $Profiles) {

        [PSCustomObject]@{
            Name             = $Profile.Name
            InterfaceAlias   = $Profile.InterfaceAlias
            InterfaceIndex   = $Profile.InterfaceIndex
            NetworkCategory  = $Profile.NetworkCategory
            IPv4Connectivity = $Profile.IPv4Connectivity
            IPv6Connectivity = $Profile.IPv6Connectivity
        }

    }

}

function Get-NetworkAdapterStatistics {

    $Adapters = Get-NetAdapterStatistics

    foreach ($Adapter in $Adapters) {

        [PSCustomObject]@{
            Name                   = $Adapter.Name
            ReceivedBytes          = $Adapter.ReceivedBytes
            SentBytes              = $Adapter.SentBytes
            ReceivedUnicastPackets = $Adapter.ReceivedUnicastPackets
            SentUnicastPackets     = $Adapter.SentUnicastPackets
            ReceivedDiscarded      = $Adapter.ReceivedDiscardedPackets
            OutboundDiscarded      = $Adapter.OutboundDiscardedPackets
            ReceivedErrors         = $Adapter.ReceivedPacketErrors
            OutboundErrors         = $Adapter.OutboundPacketErrors
        }

    }

}

function Get-WiFiInformation {

    $WiFiAdapters = Get-NetAdapter |
        Where-Object { $_.NdisPhysicalMedium -eq 9 }

    foreach ($Adapter in $WiFiAdapters) {

        [PSCustomObject]@{
            Name                 = $Adapter.Name
            InterfaceDescription = $Adapter.InterfaceDescription
            Status               = $Adapter.Status
            MACAddress           = $Adapter.MacAddress
            LinkSpeed            = $Adapter.LinkSpeed
        }

    }

}

function Get-WindowsFirewallProfiles {

    $Profiles = Get-NetFirewallProfile

    foreach ($Profile in $Profiles) {

        [PSCustomObject]@{
            Name                  = $Profile.Name
            Enabled               = $Profile.Enabled
            DefaultInboundAction  = $Profile.DefaultInboundAction
            DefaultOutboundAction = $Profile.DefaultOutboundAction
            NotifyOnListen        = $Profile.NotifyOnListen
            AllowLocalFirewallRules = $Profile.AllowLocalFirewallRules
        }

    }

}

function Get-ProxyInformation {

    $InternetSettings = Get-ItemProperty `
        -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings"

    [PSCustomObject]@{
        ProxyEnabled = $InternetSettings.ProxyEnable
        ProxyServer  = $InternetSettings.ProxyServer
        ProxyOverride = $InternetSettings.ProxyOverride
        AutoConfigURL = $InternetSettings.AutoConfigURL
    }

}
function Get-NetworkShares {

    $Shares = Get-SmbShare

    foreach ($Share in $Shares) {

        [PSCustomObject]@{
            Name        = $Share.Name
            Path        = $Share.Path
            Description = $Share.Description
            ShareType   = $Share.ShareType
            ScopeName   = $Share.ScopeName
            CurrentUsers = $Share.CurrentUsers
        }

    }

}

function Get-ARPTable {

    $Entries = Get-NetNeighbor

    foreach ($Entry in $Entries) {

        [PSCustomObject]@{
            IPAddress       = $Entry.IPAddress
            LinkLayerAddress = $Entry.LinkLayerAddress
            InterfaceAlias  = $Entry.InterfaceAlias
            AddressFamily   = $Entry.AddressFamily
            State           = $Entry.State
        }

    }

}

function Get-NetworkConnections {

    $Connections = Get-NetTCPConnection

    foreach ($Connection in $Connections) {

        [PSCustomObject]@{
            LocalAddress  = $Connection.LocalAddress
            LocalPort     = $Connection.LocalPort
            RemoteAddress = $Connection.RemoteAddress
            RemotePort    = $Connection.RemotePort
            State         = $Connection.State
            OwningProcess = $Connection.OwningProcess
        }

    }

}