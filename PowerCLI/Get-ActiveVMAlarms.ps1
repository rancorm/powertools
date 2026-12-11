param(
    [Parameter(Mandatory = $true)]
    [string]$ClusterName
)

$cluster = Get-Cluster -Name $ClusterName -ErrorAction Stop

$results = foreach ($vm in Get-VM -Location $cluster) {
    $view = Get-View -Id $vm.Id

    foreach ($state in $view.TriggeredAlarmState) {
        if ($state.OverallStatus -ne "green") {
            $alarm = Get-View -Id $state.Alarm

            [pscustomobject]@{
                VM     = $vm.Name
                Alarm  = $alarm.Info.Name
                Status = $state.OverallStatus
                Since  = $state.Time
            }
        }
    }
}

$results | Sort-Object Status, VM, Alarm | Format-Table -AutoSize
