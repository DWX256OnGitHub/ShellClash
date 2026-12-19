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
  <strong>A powerful script tool for the convenient deployment and management of mihomo/sing-box kernels in Shell environments.</strong>
</p>

<p align="center">
  <a href="README_CN.md">简体中文</a> | English
</p>

---

## :rocket: Core Features

- **Multi-Kernel Support**: Easily manage and switch between **mihomo** and **sing-box** kernels directly within the Shell environment.
- **Flexible Configuration Management**: Supports online import of subscription links and configuration files to simplify the setup process.
- **Automated Tasks**: Configure scheduled tasks for automatic updates of configuration files and rules.
- **Graphical Dashboard**: Support for online installation and use of local Web Dashboards to intuitively manage built-in rules and traffic.
- **Multiple Operation Modes**: Supports Router mode, Local mode and App Proxy Server mode (pure proxy, no traffic hijacking).
- **Account & Permission Management**: Supports multi-account username/password authentication for the proxy port and Web Panel Secret management.
- **One-Click Maintenance**: Built-in online update functionality to keep the script and features up to date.

## :computer: Device Support

ShellCrash is designed to be compatible with the vast majority of network devices based on the Linux kernel:

* **Router Devices**: Supports various firmwares based on OpenWrt or its derivatives (e.g., Xiaomi, Netgear etc.).
* **Linux Servers**: Supports devices running standard Linux/GNU distributions (e.g., Debian, CentOS, Armbian, Ubuntu, etc.).
* **Third-Party Firmware**: Compatible with Padavan (Conservative Mode), Pandora, and ASUS/Merlin firmware.
* **Other Devices**: Compatible with other devices based on Linux/GNU or Linux/busybox.
* **Docker**：Compatible with Docker environments (e.g., Synology, PVE, etc.).

> For additional device support, please submit an [Issue](https://github.com/DWX256OnGitHub/ShellClash/issues) (please include the device model and the output of the `uname -a` command).

---

## :hammer_and_wrench: Installation Guide

> [!TIP]
> If GitHub is not directly accessible, prefer one of the GitHub mirrors below. Mirror availability may change; switch to another mirror if one fails.

### Prerequisites
1. Ensure the device has **SSH** enabled and **Root privileges** obtained (Linux systems with a GUI can use the terminal directly).
2. Connect to the device using an SSH tool (such as PuTTY, JuiceSSH, or the system's built-in terminal).

### :link: GitHub Mirrors

This repository currently maintains the `dev` branch. Use any of the following as `url` in the installation commands:

| Mirror | `url` |
| :--- | :--- |
| jsDelivr (Cloudflare, recommended) | `https://testingcf.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@dev` |
| jsDelivr (Fastly) | `https://fastly.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@dev` |
| jsDelivr (CDN) | `https://cdn.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@dev` |
| jsDelivr (China node) | `https://jsd.onmicrosoft.cn/gh/DWX256OnGitHub/ShellClash@dev` |
| gh-proxy | `https://gh-proxy.com/https://raw.githubusercontent.com/DWX256OnGitHub/ShellClash/dev` |
| ghproxy.imciel | `https://ghproxy.imciel.com/https://raw.githubusercontent.com/DWX256OnGitHub/ShellClash/dev` |
| raw.githack | `https://raw.githack.com/DWX256OnGitHub/ShellClash/dev` |
| GitHub direct (overseas/proxy) | `https://raw.githubusercontent.com/DWX256OnGitHub/ShellClash/dev` |

> `gh-proxy.com` and `ghproxy.imciel.com` also support cloning repositories:
> `git clone https://gh-proxy.com/https://github.com/DWX256OnGitHub/ShellClash.git`

### :penguin: Standard Linux Device Installation

> [!IMPORTANT]
> Please perform the installation as the root user.

**Via curl:**
```sh
export url='https://testingcf.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@dev'
bash -c "$(curl -kfsSl $url/install_en.sh)" && . /etc/profile &> /dev/null
```

**Via wget:**
```sh
export url='https://testingcf.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@dev'
wget -q --no-check-certificate -O /tmp/install.sh $url/install_en.sh \
  && bash /tmp/install.sh \
  && . /etc/profile &> /dev/null
```

### :satellite: Router Device Installation

**Via curl:**
```sh
export url='https://gh-proxy.com/https://raw.githubusercontent.com/DWX256OnGitHub/ShellClash/dev'
sh -c "$(curl -kfsSl $url/install_en.sh)" && . /etc/profile &> /dev/null
```

**Via wget:**
```sh
export url='https://gh-proxy.com/https://raw.githubusercontent.com/DWX256OnGitHub/ShellClash/dev'
wget -q --no-check-certificate -O /tmp/install.sh $url/install_en.sh \
  && sh /tmp/install.sh \
  && . /etc/profile &> /dev/null
```

> Replace the `export url=...` line with any working mirror from the table above.

### :cloud: Virtual Machines
- **Alpine Linux VM**: It is highly recommended to use an Alpine image for optimal compatibility.
```sh
# Install necessary dependencies
apk add --no-cache wget openrc ca-certificates tzdata nftables iproute2 dcron
# Execute installation command
export url='https://testingcf.jsdelivr.net/gh/DWX256OnGitHub/ShellClash@dev'
wget -q --no-check-certificate -O /tmp/install.sh $url/install_en.sh \
  && sh /tmp/install.sh \
  && . /etc/profile &> /dev/null
```

### :whale: Docker
This repository publishes images to the GitHub Container Registry:

```sh
docker pull ghcr.io/dwx256ongithub/shellcrash:latest
```

- [GitHub Container Registry](https://github.com/DWX256OnGitHub/ShellClash/pkgs/container/shellcrash)

---

## :book: Usage Instructions

After installation, enter the following commands in the terminal to launch the management interface:

```shell
crash        # Launch the interactive script menu
crash -h     # View the list of command help
```

### App Proxy Server Mode (Pure Proxy)
After selecting **App proxy server (proxy port only, no traffic hijack)** in the user guide:
- Provides an application-layer proxy on the Mixed port only (default `7890`, supporting both HTTP and SOCKS5). No TPROXY/REDIRECT transparent proxy rules are created; traffic bypasses ShellCrash unless apps are configured to use the proxy port.
- A proxy account and Web Panel password are generated automatically on first setup and shown once; manage proxy accounts (add/delete/view/random) and reset the panel Secret in `2) Settings → 6) Custom ports & keys`.
- The panel URL is `http://<router-ip>:<db_port>/ui`; API requests must carry the correct Secret.

### Switching Update Source / Using GitHub Mirrors
- In `9) Update → 7) Switch source and branch`, choose a custom source and fill in any `url` from the GitHub Mirrors table above to update from this repository's `dev` branch.
- To download GitHub files manually, prefix the original URL with a mirror, for example:
  - `https://gh-proxy.com/https://raw.githubusercontent.com/...`
  - `https://ghproxy.imciel.com/https://raw.githubusercontent.com/...`
  - `https://gh-proxy.com/https://github.com/...` (supports `git clone` and release files)

### Running Dependencies
| Component | Necessity | Description |
| :--- | :--- | :--- |
| curl / wget | Mandatory | Required for node saving, online installation, and update operations. |
| iptables / nftables | Critical | Required for transparent proxy modes; not needed in App Proxy Server mode (pure proxy). |
| crontab | Low | Required for scheduled tasks; otherwise, they will not function. |
| net-tools | Very Low | Used for automatic port occupancy detection. |
| ubus / iproute-doc | Very Low | Used for automatically obtaining the local Host address. |

---

## :link: Related Links
- Repository: [DWX256OnGitHub/ShellClash](https://github.com/DWX256OnGitHub/ShellClash)
- Changelog: [Release History](https://github.com/DWX256OnGitHub/ShellClash/releases)
- Feedback: [Issues](https://github.com/DWX256OnGitHub/ShellClash/issues)

## :scroll: License

This project is licensed under the [GNU General Public License v3.0](LICENSE.txt).
