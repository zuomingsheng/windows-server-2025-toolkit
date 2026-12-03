# Windows Server 2025 Toolkit

English | [简体中文](README.md)

![Windows Server 2025](https://img.shields.io/badge/Windows%20Server-2025-0078D6?logo=windows)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-5391FE?logo=powershell)
![License](https://img.shields.io/badge/license-MIT-green)

**ISO download + install guide + one-click setup scripts** for Windows Server 2025. Get Remote Desktop and a web server ready on a fresh VPS or dedicated server in minutes.

## 📥 Download

| Source | Notes |
| --- | --- |
| **Cloud drive (fast)** | 👉 [Windows_Server_2025_Updated_202611](https://s.ig7b.com/s/JDkhc)<br>Includes the November 2026 cumulative update, so there's no hours-long patching after install. You need a free account to download. |
| Microsoft Evaluation | [Microsoft Evaluation Center](https://www.microsoft.com/en-us/evalcenter/download-windows-server-2025) (180-day trial) |

> **Disclosure:** the cloud-drive link is a referral link. If you sign up through it, the author gets a reward. It costs you nothing. Thanks for the support ❤️
>
> Verify the SHA256 with [`Test-IsoHash.ps1`](scripts/Test-IsoHash.ps1) after downloading. This repo contains no activation tools or keys. Please use a valid license.

## ⚡ Quick setup

Run PowerShell **as Administrator**:

```powershell
Set-ExecutionPolicy -Scope Process Bypass -Force
irm https://raw.githubusercontent.com/<your-username>/windows-server-2025-toolkit/main/scripts/Initialize-Server.ps1 -OutFile Initialize-Server.ps1
.\Initialize-Server.ps1 -RdpPort 33890 -TimeZone "UTC"
```

What it does (step names can be passed to `-Skip`):

| Step | Name |
| --- | --- |
| Enable Remote Desktop + NLA | `Rdp` |
| Change RDP port & open firewall | `RdpPort` |
| Disable IE Enhanced Security Configuration | `IEEsc` |
| Don't open Server Manager at logon | `ServerManager` |
| Disable Shutdown Event Tracker | `ShutdownTracker` |
| Set time zone | `TimeZone` |
| High-performance power plan | `PowerPlan` |
| Allow ICMP ping | `Ping` |
| Show file extensions & hidden files | `FileExt` |

> ⚠️ After changing the RDP port, **allow it in your cloud provider's security group** before rebooting.

## 🌐 IIS

```powershell
.\scripts\Install-IIS.ps1 -AspNet -Cgi
```

## License

[MIT](LICENSE). Windows is a trademark of Microsoft Corporation. This project is not affiliated with Microsoft.
