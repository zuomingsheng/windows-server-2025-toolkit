# 常见问题

### 远程桌面连不上？

1. 云服务器控制台的**安全组**是否放行了 RDP 端口（默认 3389）
2. 系统防火墙：`Get-NetFirewallRule -DisplayGroup 'Remote Desktop' | ft DisplayName, Enabled`
3. 确认端口在监听：`netstat -ano | findstr :3389`
4. 改过端口的话，连接时要写成 `IP:端口`，例如 `1.2.3.4:33890`

### 提示"出现身份验证错误，要求的函数不受支持"（CredSSP）

客户端和服务器补丁版本不一致。给两边都装上最新更新即可。

### 安装中文语言包

设置 → 时间和语言 → 语言和区域 → 添加语言 → 中文(简体)。也可以用 PowerShell：

```powershell
Install-Language zh-CN
Set-SystemPreferredUILanguage zh-CN
```

### 安装 .NET Framework 3.5

```powershell
# 联网安装
Install-WindowsFeature NET-Framework-Core
# 离线安装：挂载 ISO（假设为 D:）
Install-WindowsFeature NET-Framework-Core -Source D:\sources\sxs
```

### 运行脚本提示"禁止运行脚本"

```powershell
Set-ExecutionPolicy -Scope Process Bypass -Force
```

这只对当前窗口生效，关闭后恢复。

### 防止 RDP 被暴力破解

- 改掉默认 3389 端口（`Initialize-Server.ps1 -RdpPort xxxx`）
- 使用强密码，或者把 Administrator 改名
- 在安全组里只允许自己的 IP 访问 RDP 端口
