#
# Get-PerennialDisks.ps1 - RDM PerennialDisks retrieval
#
param (
    [Parameter(Mandatory = $true)][string]$ParamVM,
    [switch]$Reserved = $false
)

#
$PerenniallyReserved = if ($Reserved) { "true" } Else { "false" }

$VM = Get-VM $ParamVM
 
# Collecting the various pieces of information
$Cluster= $VM | Get-Cluster
 
$VMHosts= $Cluster | Get-VMHost
 
# Here I look for Physical RDMs, but you can change it to RawVirtual if you like
$SCSINames = $VM | Get-HardDisk -DiskType RawPhysical
$SCSIHost = $VM | Get-VMHost
 
$CLIHost = Get-EsxCli -VMHost $SCSIHost
 
# Checks the scsinames against the host to see if they are perennially reserved or not
# If Not places them in the variable $devices
$Devices = $SCSINames | Select -Expand ScsiCanonicalName | % { $CLIHost.storage.core.device.list("$_") } | ? { $_.isperenniallyreserved -like $PerenniallyReserved }| Select -Expand Device

#ForEach of the hosts, set the device to be perennially reserved.
ForEach ($VMHost in $VMHosts) {
    $CLIHost = Get-EsxCli -VMHost $VMHost
    Write-Host "ESXi Host:" $VMHost.name

    ForEach ($Device in $Devices) {
        Write-Host "Device:" $Device 
    }
}