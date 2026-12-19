
function Get-DHCPInformation {

    $Adapters = Get-CimInstance -ClassName Win32_NetworkAdapterConfiguration -Filter "IPEnabled = True"

    foreach ($Adapter in $Adapters) {

        [PSCustomObject]@{
            Description      = $Adapter.Description
            MACAddress       = $Adapter.MACAddress
            DHCPEnabled      = $Adapter.DHCPEnabled
            DHCPServer       = $Adapter.DHCPServer
            DHCPLeaseObtained = $Adapter.DHCPLeaseObtained
            DHCPLeaseExpires  = $Adapter.DHCPLeaseExpires
            IPAddress        = $Adapter.IPAddress -join ", "
            SubnetMask       = $Adapter.IPSubnet -join ", "
        }

    }

}
