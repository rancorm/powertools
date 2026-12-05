#
# Get-VMToolsVersion.ps1
#
Get-VM | 
    ForEach-Object { Get-View $_.id } |
    Select-Object Name,
        @{ Name="ToolsVersion"; Expression={ $_.Config.Tools.ToolsVersion } } |
    Sort ToolsVersion