# Windows Server 2025 Toolkit

[English](README_EN.md) | 简体中文

![Windows Server 2025](https://img.shields.io/badge/Windows%20Server-2025-0078D6?logo=windows)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-5391FE?logo=powershell)
![License](https://img.shields.io/badge/license-MIT-green)

Windows Server 2025 **镜像下载 + 安装教程 + 一键初始化脚本**。适合刚拿到云服务器或独立服务器、想快速配好远程桌面和网站环境的新手。

- [镜像下载](#-镜像下载)
- [一键初始化](#-一键初始化)
- [安装 IIS 网站环境](#-安装-iis-网站环境)
- [安装教程](docs/install-guide.md)
- [常见问题](docs/faq.md)

---

## 📥 镜像下载

| 来源 | 说明 |
| --- | --- |
| **网盘高速下载（推荐）** | 👉 [Windows_Server_2025_Updated_202611](https://s.ig7b.com/s/JDkhc)<br>已集成 2026 年 11 月累积更新，装完不用再等几个小时打补丁。注册账号后即可下载。 |
| 微软官方评估版 | [Microsoft Evaluation Center](https://www.microsoft.com/zh-cn/evalcenter/download-windows-server-2025)（180 天评估期，需填写信息） |

> **说明**：网盘链接是作者的分享链接，通过它注册账号作者会获得奖励，对你没有任何额外费用，感谢支持 ❤️
>
> 下载后建议用 [`Test-IsoHash.ps1`](scripts/Test-IsoHash.ps1) 校验 SHA256。本仓库不提供任何激活工具或序列号，请使用正版授权。

---

## ⚡ 一键初始化

以**管理员身份**打开 PowerShell：

```powershell
Set-ExecutionPolicy -Scope Process Bypass -Force
irm https://raw.githubusercontent.com/zuomingsheng/windows-server-2025-toolkit/main/scripts/Initialize-Server.ps1 -OutFile Initialize-Server.ps1
.\Initialize-Server.ps1 -RdpPort 33890
```

脚本会依次完成：

| 步骤 | 名称（用于 `-Skip`） |
| --- | --- |
| 开启远程桌面 + NLA | `Rdp` |
| 修改 RDP 端口并放行防火墙（防爆破） | `RdpPort` |
| 关闭 IE 增强的安全配置 | `IEEsc` |
| 登录时不自动打开服务器管理器 | `ServerManager` |
| 关闭关机事件跟踪程序 | `ShutdownTracker` |
| 设置时区（默认北京时间） | `TimeZone` |
| 高性能电源计划 | `PowerPlan` |
| 允许 Ping | `Ping` |
| 显示文件扩展名和隐藏文件 | `FileExt` |

跳过某些步骤：

```powershell
.\Initialize-Server.ps1 -Skip IEEsc,Ping
```

> ⚠️ 修改 RDP 端口后，**先在云服务器控制台的安全组里放行新端口**再重启，否则会连不上。

---

## 🌐 安装 IIS 网站环境

```powershell
.\scripts\Install-IIS.ps1            # 基础 IIS
.\scripts\Install-IIS.ps1 -AspNet    # + ASP.NET 4.8
.\scripts\Install-IIS.ps1 -Cgi       # + CGI（用于 PHP）
```

---

## 📚 文档

- [从 ISO 安装 Windows Server 2025（含版本选择）](docs/install-guide.md)
- [常见问题：远程桌面连不上、中文语言包、.NET 3.5 等](docs/faq.md)

## 🤝 贡献

欢迎提 Issue 和 PR。觉得有用的话点个 ⭐ Star 吧！

## 📄 License

[MIT](LICENSE)。Windows 是 Microsoft Corporation 的商标，本项目与微软无关。
