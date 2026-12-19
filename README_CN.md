<h1 align="center">ShellCrash</h1>

<p align="center">
  <a target="_blank" href="https://github.com/MetaCubeX/mihomo/releases">
    <img src="https://img.shields.io/github/release/MetaCubeX/mihomo.svg?style=flat-square&label=Core">
  </a>
  <a target="_blank" href="https://github.com/DWX256OnGitHub/ShellClash/releases">
    <img src="https://img.shields.io/github/release/DWX256OnGitHub/ShellCrash.svg?style=flat-square&label=ShellCrash&colorB=green">
  </a>
</p>

<p align="center">
  <strong>一款在 Shell 环境下便捷部署与管理 mihomo/sing-box 内核的脚本工具</strong>
</p>

<p align="center">
  简体中文 | <a href="README.md">English</a>
</p>

---

## :rocket: 核心特性

- **多内核支持**：在 Shell 环境下便捷管理及切换 **mihomo** 与 **sing-box** 内核。
- **灵活配置管理**：支持在线导入订阅链接及配置文件，简化配置流程。
- **自动化任务**：支持配置定时任务，实现配置文件与规则的自动定时更新。
- **图形化面板**：支持在线安装并使用本地 Web 面板（Dashboard），直观管理内置规则与流量。
- **多模式运行**：支持路由模式、本机模式及应用代理服务器模式（纯代理，不劫持流量）等。
- **账号与权限管理**：支持代理端口多账号用户名/密码认证及面板访问 Secret 管理。
- **一键维护**：内置脚本在线更新功能，保持版本与功能的及时更迭。

## :computer: 设备支持

ShellCrash 旨在兼容绝大多数基于 Linux 内核的网络设备：

* **路由器设备**：支持各种基于 OpenWrt 或其二次开发固件（如 小米路由、网件路由等设备）。
* **Linux 服务器**：支持运行标准 Linux/GNU发行版（如 Debian、CentOS、Armbian、Ubuntu 等）的设备。
* **第三方固件**：兼容 Padavan（保守模式）、潘多拉固件以及华硕/梅林固件。
* **其他设备**：兼容各种基于Linux/GNU或者Linux/busybox开发的设备。
* **Docker**：部分可能不兼容的设备（如群辉、PVE），支持docker环境运行。

> 更多设备支持，请提交 [Issue](https://github.com/DWX256OnGitHub/ShellClash/issues) 反馈（请附上设备型号及 `uname -a` 命令的输出信息）。

---

## :hammer_and_wrench: 安装指南

> [!TIP]
> 如果无法直接访问 GitHub，请优先使用下方的 GitHub 镜像源；镜像源可用性可能变化，失效时请更换其他源。

### 前置条件
1. 确保设备已开启 **SSH** 并获得 **Root 权限**（带图形介面的 Linux 系统可直接使用终端）。
2. 使用 SSH 工具（如 Putty、JuiceSSH、或系统自带终端）连接至设备。

### :link: GitHub 镜像源

本仓库当前维护 `dev` 分支，安装命令中的 `url` 可使用以下任一镜像源：

| 镜像源 | `url` |
| :--- | :--- |
| jsDelivr（Cloudflare，推荐） | `https://testingcf.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@dev` |
| jsDelivr（Fastly） | `https://fastly.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@dev` |
| jsDelivr（CDN） | `https://cdn.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@dev` |
| jsDelivr（国内节点） | `https://jsd.onmicrosoft.cn/gh/DWX256OnGitHub/ShellClash@dev` |
| gh-proxy 加速 | `https://gh-proxy.com/https://raw.githubusercontent.com/DWX256OnGitHub/ShellClash/dev` |
| ghproxy.imciel 加速 | `https://ghproxy.imciel.com/https://raw.githubusercontent.com/DWX256OnGitHub/ShellClash/dev` |
| raw.githack 加速 | `https://raw.githack.com/DWX256OnGitHub/ShellClash/dev` |
| GitHub 直连（海外/代理环境） | `https://raw.githubusercontent.com/DWX256OnGitHub/ShellClash/dev` |

> `gh-proxy.com` 与 `ghproxy.imciel.com` 同时支持克隆仓库：
> `git clone https://gh-proxy.com/https://github.com/DWX256OnGitHub/ShellClash.git`

### :penguin: 标准 Linux 设备安装

> [!IMPORTANT]
> 请以 root 用户进行安装。

**使用 curl：**
```sh
export url='https://testingcf.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@dev'
bash -c "$(curl -kfsSl $url/install.sh)" && . /etc/profile &> /dev/null
```

**使用 wget：**
```sh
export url='https://testingcf.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@dev'
wget -q --no-check-certificate -O /tmp/install.sh $url/install.sh \
  && bash /tmp/install.sh \
  && . /etc/profile &> /dev/null
```

### :satellite: 路由器设备安装

**使用 curl：**
```sh
export url='https://gh-proxy.com/https://raw.githubusercontent.com/DWX256OnGitHub/ShellClash/dev'
sh -c "$(curl -kfsSl $url/install.sh)" && . /etc/profile &> /dev/null
```

**使用 wget：**
```sh
export url='https://gh-proxy.com/https://raw.githubusercontent.com/DWX256OnGitHub/ShellClash/dev'
wget -q --no-check-certificate -O /tmp/install.sh $url/install.sh \
  && sh /tmp/install.sh \
  && . /etc/profile &> /dev/null
```

> 可将 `export url=...` 一行替换为上方“GitHub 镜像源”表中的任意可用地址。

### :cloud: 虚拟机
- **Alpine Linux 虚拟机**：强烈建议使用 Alpine 镜像以获得最佳兼容性
```sh
# 安装必要依赖
apk add --no-cache wget openrc ca-certificates tzdata nftables iproute2 dcron

# 执行安装命令
export url='https://testingcf.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@dev'
wget -q --no-check-certificate -O /tmp/install.sh $url/install.sh \
  && sh /tmp/install.sh \
  && . /etc/profile &> /dev/null
```

### :whale: Docker
本仓库使用 GitHub Container Registry 发布镜像：

```sh
docker pull ghcr.io/dwx256ongithub/shellcrash:latest
```

- [GitHub Container Registry](https://github.com/DWX256OnGitHub/ShellClash/pkgs/container/shellcrash)

---

## :book: 使用说明

安装完成后，在终端输入以下指令即可启动管理界面：

```shell
crash        # 启动脚本交互选单
crash -h     # 查看命令帮助列表
```

### 应用代理服务器模式（纯代理）
新手引导中选择 **应用代理服务器（仅提供代理端口，不劫持流量）** 后：
- 仅通过 Mixed 端口（默认 `7890`，同时支持 HTTP 与 SOCKS5）提供应用层代理服务，不创建 TPROXY/REDIRECT 等透明代理规则，应用不指向代理端口时流量不经过 ShellCrash
- 首次选择时会自动生成代理账号与面板访问密码，并提示一次；之后可在 `2) 设置 → 6) 自定义端口及密钥` 中管理代理账号（添加、删除、查看、随机生成）及重置面板 Secret
- 面板地址为 `http://<路由器IP>:<db_port>/ui`，访问面板 API 必须携带正确 Secret

### 更换更新源 / 使用 GitHub 镜像
- 在脚本菜单 `9) 更新 → 7) 切换安装源及版本分支` 中选择自定义源，填写上方“GitHub 镜像源”表中的 `url` 即可从本仓库的 `dev` 分支更新
- 手动下载 GitHub 文件时，可在原始地址前添加镜像前缀，例如：
  - `https://gh-proxy.com/https://raw.githubusercontent.com/...`
  - `https://ghproxy.imciel.com/https://raw.githubusercontent.com/...`
  - `https://gh-proxy.com/https://github.com/...`（支持 `git clone` 及 release 文件）

### 运行依赖说明
| 依赖组件 | 必要性 | 说明 |
| :--- | :--- | :--- |
| curl / wget | 必须 | 缺少时将无法进行节点保存、在线安装及更新操作 |
| iptables / nftables | 重要 | 运行透明代理模式时需要；应用代理服务器模式（纯代理）不需要 |
| crontab | 较低 | 缺少时定时任务功能将失效 |
| net-tools | 极低 | 缺少时无法自动检测端口占用 |
| ubus / iproute-doc | 极低 | 缺少时无法自动获取本机 Host 地址 |

---

## :link: 相关链接
- 项目主页：[DWX256OnGitHub/ShellClash](https://github.com/DWX256OnGitHub/ShellClash)
- 更新日志：[Release History](https://github.com/DWX256OnGitHub/ShellClash/releases)
- 问题反馈：[Issues](https://github.com/DWX256OnGitHub/ShellClash/issues)

---

## :scroll: 许可协议

本项目采用[GNU通用公共许可证第3.0版](LICENSE.txt)授权。
