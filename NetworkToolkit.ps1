# Get the project directory
$ProjectPath = $PSScriptRoot

# Get all function files
$FunctionFiles = Get-ChildItem -Path "$ProjectPath\Functions" -Filter "*.ps1"

# Load each function file
foreach ($File in $FunctionFiles) {

    . $File.FullName

}

# Collect all network information

$NetworkInformation = [PSCustomObject]@{

    NetworkAdapters          = Get-NetworkAdapters
    IPConfiguration          = Get-IPConfiguration
    DNSInformation            = Get-DNSInformation
    DNSResolution             = Test-DNSResolution
    DHCPInformation          = Get-DHCPInformation

    NetworkConnectivity      = Get-NetworkConnectivity
    LocalConnectivity        = Test-LocalNetworkConnectivity
    InternetConnectivity     = Test-InternetConnectivity
    DNSConnectivity          = Test-DNSConnectivity

    TCPPortConnectivity      = Test-TCPPortConnectivity
    CommonNetworkPorts       = Test-CommonNetworkPorts

    RoutingInformation       = Get-RoutingInformation
    DefaultGateway           = Get-DefaultGatewayInformation

    NetworkProfiles          = Get-NetworkProfiles
    AdapterStatistics        = Get-NetworkAdapterStatistics
    WiFiInformation          = Get-WiFiInformation
    FirewallProfiles         = Get-WindowsFirewallProfiles
    ProxyInformation         = Get-ProxyInformation
    NetworkShares            = Get-NetworkShares
    ARPTable                 = Get-ARPTable
    NetworkConnections       = Get-NetworkConnections

    Troubleshooting          = Get-NetworkTroubleshooting
    GatewayConnectivity      = Test-GatewayConnectivity
    DNSServerConnectivity    = Test-DNSServerConnectivity

    NetworkHealth            = Get-NetworkHealth
    NetworkHealthSummary     = Generate-NetworkHealthSummary

}

# Generate network reports

$ReportPath = Join-Path $ProjectPath "Reports"

$Timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"

# Export network information to separate CSV files

$NetworkInformation.PSObject.Properties |
    Where-Object {
        $_.Value -is [array] -or $_.Value -is [PSCustomObject]
    } |
    ForEach-Object {

        $ReportFile = Join-Path $ReportPath "$($_.Name)_$Timestamp.csv"

        $_.Value | Export-Csv -Path $ReportFile -NoTypeInformation

    }

# Generate text health report

$TextReport = Join-Path $ReportPath "NetworkHealth_$Timestamp.txt"

@"
NETWORK ADMINISTRATION TOOLKIT
==============================

Computer Name: $env:COMPUTERNAME
Date: $(Get-Date)

$(Generate-NetworkHealthSummary)
"@ | Out-File -FilePath $TextReport -Encoding UTF8

Write-Output "Network reports generated successfully."
Write-Output "Report location: $ReportPath"