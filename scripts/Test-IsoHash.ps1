<#
.SYNOPSIS
    校验 ISO 镜像的 SHA256，确认下载完整、未被篡改。

.EXAMPLE
    .\Test-IsoHash.ps1 -Path D:\WindowsServer2025.iso -Expected 0123ABCD...
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Path,
    [string]$Expected
)
$ErrorActionPreference = 'Stop'

Write-Host "正在计算 SHA256（大文件需要几分钟）..."
$hash = (Get-FileHash -Path $Path -Algorithm SHA256).Hash
Write-Host "SHA256: $hash"

if ($Expected) {
    if ($hash -eq $Expected.Trim().ToUpper()) {
        Write-Host '校验通过 ✔' -ForegroundColor Green
    } else {
        Write-Host '校验失败 ✘ 文件可能损坏或被修改，请重新下载！' -ForegroundColor Red
        exit 1
    }
}
