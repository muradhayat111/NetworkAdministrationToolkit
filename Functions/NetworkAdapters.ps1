
function Get-NetworkAdapters {

    $Adapters = Get-NetAdapter

    foreach ($Adapter in $Adapters) {

        [PSCustomObject]@{
            Name             = $Adapter.Name
            InterfaceDescription = $Adapter.InterfaceDescription
            InterfaceIndex   = $Adapter.InterfaceIndex
            MACAddress       = $Adapter.MacAddress
            Status           = $Adapter.Status
            LinkSpeed        = $Adapter.LinkSpeed
            MediaType        = $Adapter.MediaType
            DriverInformation = $Adapter.DriverInformation
        }

    }

}
