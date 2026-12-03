<#
.SYNOPSIS
    Windows Server 2025 一键初始化脚本 / One-click initialization for Windows Server 2025.

.DESCRIPTION
    新装系统后常用的初始化操作：开启远程桌面、修改 RDP 端口、放行防火墙、
    关闭 IE 增强安全配置、关闭登录时自动打开服务器管理器、关闭关机事件跟踪、
    设置时区、切换高性能电源计划、允许 Ping 等。每一项都可单独跳过。

.PARAMETER RdpPort
    新的远程桌面端口，默认 3389（不修改）。

.PARAMETER TimeZone
    时区 ID，默认 "China Standard Time"。用 Get-TimeZone -ListAvailable 查看全部。

.PARAMETER Skip
    要跳过的步骤名称，可选：Rdp, RdpPort, IEEsc, ServerManager, ShutdownTracker,
    TimeZone, PowerPlan, Ping, FileExt

.EXAMPLE
    .\Initialize-Server.ps1 -RdpPort 33890

.EXAMPLE
    .\Initialize-Server.ps1 -Skip IEEsc,Ping
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidateRange(1, 65535)]
    [int]$RdpPort = 3389,

    [string]$TimeZone = 'China Standard Time',

    [ValidateSet('Rdp', 'RdpPort', 'IEEsc', 'ServerManager', 'ShutdownTracker',
                 'TimeZone', 'PowerPlan', 'Ping', 'FileExt')]
    [string[]]$Skip = @()
)

$ErrorActionPreference = 'Stop'

function Assert-Admin {
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    $p  = New-Object Security.Principal.WindowsPrincipal($id)
    if (-not $p.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw '请以管理员身份运行 PowerShell / Please run as Administrator.'
    }
}

function Invoke-Step {
    param([string]$Name, [string]$Title, [scriptblock]$Action)
    if ($Skip -contains $Name) {
        Write-Host "[跳过] $Title" -ForegroundColor DarkGray
        return
    }
    try {
        & $Action
        Write-Host "[完成] $Title" -ForegroundColor Green
    } catch {
        Write-Host "[失败] $Title : $($_.Exception.Message)" -ForegroundColor Red
    }
}

Assert-Admin
$needRestart = $false

Invoke-Step 'Rdp' '开启远程桌面（启用 NLA）' {
    Set-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server' -Name fDenyTSConnections -Value 0
    Set-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' -Name UserAuthentication -Value 1
    Enable-NetFirewallRule -DisplayGroup 'Remote Desktop' -ErrorAction SilentlyContinue
}

if ($RdpPort -ne 3389) {
    Invoke-Step 'RdpPort' "修改 RDP 端口为 $RdpPort 并放行防火墙" {
        Set-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' -Name PortNumber -Value $RdpPort
        foreach ($proto in 'TCP', 'UDP') {
            $rule = "RDP-Custom-$proto-$RdpPort"
            if (-not (Get-NetFirewallRule -Name $rule -ErrorAction SilentlyContinue)) {
                New-NetFirewallRule -Name $rule -DisplayName "Remote Desktop ($proto $RdpPort)" `
                    -Direction Inbound -Protocol $proto -LocalPort $RdpPort -Action Allow | Out-Null
            }
        }
        $script:needRestart = $true
        Write-Host "  注意：云服务器还需要在控制台安全组里放行 $RdpPort 端口！" -ForegroundColor Yellow
    }
}

Invoke-Step 'IEEsc' '关闭 IE 增强的安全配置' {
    $keys = @(
        'HKLM:\SOFTWARE\Microsoft\Active Setup\Installed Components\{A509B1A7-37EF-4b3f-8CFC-4F3A74704073}',
        'HKLM:\SOFTWARE\Microsoft\Active Setup\Installed Components\{A509B1A8-37EF-4b3f-8CFC-4F3A74704073}'
    )
    foreach ($k in $keys) {
        if (Test-Path $k) { Set-ItemProperty $k -Name IsInstalled -Value 0 }
    }
}

Invoke-Step 'ServerManager' '关闭登录时自动打开服务器管理器' {
    Get-ScheduledTask -TaskName ServerManager -ErrorAction SilentlyContinue |
        Disable-ScheduledTask | Out-Null
    New-Item 'HKLM:\SOFTWARE\Microsoft\ServerManager' -Force | Out-Null
    Set-ItemProperty 'HKLM:\SOFTWARE\Microsoft\ServerManager' -Name DoNotOpenServerManagerAtLogon -Value 1
}

Invoke-Step 'ShutdownTracker' '关闭关机事件跟踪程序' {
    $k = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Reliability'
    New-Item $k -Force | Out-Null
    Set-ItemProperty $k -Name ShutdownReasonOn -Value 0
    Set-ItemProperty $k -Name ShutdownReasonUI -Value 0
}

Invoke-Step 'TimeZone' "设置时区为 $TimeZone" {
    Set-TimeZone -Id $TimeZone
}

Invoke-Step 'PowerPlan' '切换为高性能电源计划' {
    powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c | Out-Null
}

Invoke-Step 'Ping' '允许 ICMPv4 Ping' {
    if (-not (Get-NetFirewallRule -Name 'Allow-ICMPv4-In' -ErrorAction SilentlyContinue)) {
        New-NetFirewallRule -Name 'Allow-ICMPv4-In' -DisplayName 'Allow ICMPv4 Echo Request' `
            -Protocol ICMPv4 -IcmpType 8 -Direction Inbound -Action Allow | Out-Null
    }
}

Invoke-Step 'FileExt' '资源管理器显示文件扩展名和隐藏文件' {
    $k = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
    Set-ItemProperty $k -Name HideFileExt -Value 0
    Set-ItemProperty $k -Name Hidden -Value 1
}

Write-Host ''
if ($needRestart) {
    Write-Host '部分设置（RDP 端口）需要重启后生效：Restart-Computer' -ForegroundColor Yellow
} else {
    Write-Host '全部完成。' -ForegroundColor Cyan
}
