<#
.SYNOPSIS
    安装 IIS 网站服务（可选 ASP.NET 4.8 / CGI(PHP) / URL 重写所需组件）。

.EXAMPLE
    .\Install-IIS.ps1
.EXAMPLE
    .\Install-IIS.ps1 -AspNet -Cgi
#>
[CmdletBinding()]
param(
    [switch]$AspNet,
    [switch]$Cgi
)
$ErrorActionPreference = 'Stop'

$features = @(
    'Web-Server', 'Web-Mgmt-Console', 'Web-Static-Content', 'Web-Default-Doc',
    'Web-Http-Errors', 'Web-Http-Logging', 'Web-Stat-Compression', 'Web-Filtering'
)
if ($AspNet) { $features += 'Web-Asp-Net45', 'Web-Net-Ext45', 'Web-ISAPI-Ext', 'Web-ISAPI-Filter' }
if ($Cgi)    { $features += 'Web-CGI' }

$result = Install-WindowsFeature -Name $features -IncludeManagementTools
$result | Format-Table Success, RestartNeeded, ExitCode -AutoSize

foreach ($port in 80, 443) {
    $name = "IIS-HTTP-$port"
    if (-not (Get-NetFirewallRule -Name $name -ErrorAction SilentlyContinue)) {
        New-NetFirewallRule -Name $name -DisplayName "IIS ($port)" -Direction Inbound `
            -Protocol TCP -LocalPort $port -Action Allow | Out-Null
    }
}

Write-Host '安装完成，浏览器访问 http://<服务器IP>/ 查看默认页面。' -ForegroundColor Green
Write-Host '云服务器请在安全组放行 80 / 443 端口。' -ForegroundColor Yellow
