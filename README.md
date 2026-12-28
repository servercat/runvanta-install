# Runvanta Linux VPS 安装预览

**当前版本 v0.1.0-rc.1 仅供空白测试机验证独立安装。** 安装后可检查运行环境和文件完整性。账号登记服务尚未开放，邮箱提示处请直接按回车。工作台、聊天及公网 HTTPS 服务暂不启动。请勿用于升级现有站点。

## 一键安装

在 Debian 12 x86_64 的 SSH 终端运行，需要 curl、可信系统证书和 sudo。已是 root 时将末尾的 `sudo sh` 换为 `sh`。

```sh
curl -fsS https://runvanta.ai/sh | sudo sh
```

官网仅提供入口脚本，安装包和签名清单从 GitHub Releases 匿名下载。也可以直接下载[该版本的安装脚本](https://github.com/servercat/runvanta-install/releases/download/v0.1.0-rc.1/install.sh)。安装脚本内置发布公钥及该版本的清单摘要。安装器先验签并核对版本和有效期，再执行通过 SHA256 检查的服务包。若需在执行脚本前校验，请先下载 `install.sh`，独立确认 SHA256 为 `b384ab4be7b774357e4400fe7408b5cb2615ec81e9467cc9bc6f66febc959234`。

- 仅在缺少依赖时调用系统 apt 补齐必要软件，不做整机升级。软件安装至 `/opt/runvanta`，命令为 `/usr/local/bin/runvanta`。遇到已有站点或同名文件会停止。
- 支持检查 Debian 11–13 和 Ubuntu 24.04 的 x86_64 环境，要求 systemd、至少 256 MiB 可用内存和超过 1 GiB 可用磁盘。工作台服务另需检查可用内存和端口。
- 检查本机 80/TCP、443/TCP 和 UDP、8443/TCP。检测到已有 443 服务时可选择 8443。不会关闭已有进程、修改防火墙或索取 SSH 密码。本机端口可用不代表云防火墙已开放。
- 有交互终端时安装器会提示 Runvanta 邮箱。可随时回车跳过。账号服务开放后可用 `sudo runvanta login` 继续。账号登记只连接 Runvanta 官网，密码不会发送给 GitHub。请勿将密码写在命令行。

## 检查

```sh
sudo runvanta status
sudo runvanta verify
sudo runvanta doctor --json
```

`awaiting_account` 表示本机已安装、等待账号登记。`registered` 只表示此设备已登记。两种状态都不会开放公网服务。

## English

Installation preview for fresh Linux x86_64 test hosts only. The short URL serves a copy of the installer. GitHub hosts the signed release assets. Press Enter to skip the email prompt while account registration is unavailable. The workspace remains offline until activation. Existing deployments are never upgraded by this installer. Third-party notices are included in the archive.
