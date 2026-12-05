<#
Returns Snapshots from all connections
#>

Get-VM | Get-Snapshot | Format-Table Name,VM,Created,SizeMB,PowerState,Description