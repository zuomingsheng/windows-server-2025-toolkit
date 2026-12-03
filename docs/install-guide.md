# 从 ISO 安装 Windows Server 2025

## 1. 准备

- 镜像：见 [README 下载部分](../README.md#-镜像下载)
- 最低配置：1.4 GHz 64 位 CPU（支持 SSE4.2、POPCNT）、2 GB 内存（桌面体验版建议 4 GB 以上）、32 GB 硬盘
- 物理机：用 [Rufus](https://rufus.ie/) 或 [Ventoy](https://www.ventoy.net/) 制作启动 U 盘
- 虚拟机 / 云服务器：直接挂载 ISO（Hyper-V、VMware、Proxmox 都支持）

## 2. 选择版本

安装时会让你选择版本：

| 选项 | 说明 |
| --- | --- |
| Standard | 标准版，适合大多数场景 |
| Standard（桌面体验） | 带图形界面，**新手选这个** |
| Datacenter | 数据中心版，虚拟化授权不限 |
| Datacenter（桌面体验） | 数据中心版 + 图形界面 |

> 不带"桌面体验"的是 Server Core（只有命令行），装好后不能直接切换成图形界面。

## 3. 安装步骤

1. 从 ISO / U 盘启动，选择语言，点击"现在安装"
2. 选择版本（见上表）
3. 接受许可条款，选择"自定义：仅安装 Windows"
4. 选择分区（全新安装可删除全部分区后选未分配空间）
5. 等待安装完成，设置 Administrator 密码（需包含大小写字母、数字、符号）

## 4. 装好之后

运行 [`Initialize-Server.ps1`](../scripts/Initialize-Server.ps1) 完成初始化，然后打补丁：

```powershell
# 检查并安装更新（Windows Server 2025 自带 sconfig）
sconfig    # 选 6 "安装更新"
```

## 5. 虚拟机驱动

- Proxmox / KVM：安装 [virtio-win 驱动](https://fedorapeople.org/groups/virt/virtio-win/direct-downloads/stable-virtio/)，安装时加载 `viostor` 才能识别磁盘
- VMware：安装 VMware Tools
- Hyper-V：自带驱动，无需额外安装
