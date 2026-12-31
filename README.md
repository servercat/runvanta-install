# Runvanta Linux VPS

## 邮箱账号与 Telegram

在官网注册一次。VPS 安装和 Telegram 首次登录时使用同一邮箱和密码。在 Telegram 打开 [Runvanta Bot](https://t.me/runvanta_bot) 菜单里的工作台，核对显示的 Telegram ID 后，在官网托管的页面登录。不要将密码发送给机器人。以后直接从菜单打开即可。若先关联 Telegram，请在 VPS 安装完成后重新打开小程序。

已有 Telegram 配对继续使用原入口。新关联可在官网账号页解除。已安装独立版 v1.1.0 或 v1.1.1 的站点可在空闲时运行 `sudo runvanta update`。升级前请先做快照，升级后可用 `sudo runvanta rollback` 回到上一版。

## 一键安装

先在 [Runvanta 官网](https://runvanta.ai/login/#register) 用邮箱注册。在一台全新的 Linux x86_64 服务器上打开 SSH 终端，运行

```sh
curl -fsSL https://runvanta.ai/sh | sudo sh
```

已用 root 登录时，将末尾的 `sudo sh` 换成 `sh`。输入注册邮箱和登录密码，密码输入时不回显。请在受信任的服务器上操作。安装程序检查环境、安装缺少的依赖、核验签名、绑定账号并申请域名与公网证书。等到出现“工作台已就绪”后，去[官网登录](https://runvanta.ai/login/)打开工作台。首次签发需要等待 DNS 生效。

- 支持 systemd 环境下的 Debian 11–13、Ubuntu 22.04 / 24.04 和 CentOS Stream 9。建议至少 1 GB 内存，激活时至少需要 768 MiB 总内存和 384 MiB 可用内存。
- 需要公网 IPv4、正确的系统时间和可信系统证书。请预先安装 curl，并放行入站 TCP 80 和 443。443 被占用时需要另行开放 8443。服务器需要能访问 GitHub Releases、官网、系统软件源和证书服务。
- 适用于新安装，检测到旧部署会停止。请勿用此命令升级、迁移或覆盖旧工作台。首次激活完成后，在 Windows 客户端配置向导用相同的已验证邮箱登录，按提示配对首台电脑。已有绑定的工作台不会自动更换设备。
- 在邮箱提示处直接回车可稍后登录。遇到证书、网络或端口问题，修复后用下面的 login 命令继续，无需重装。

```sh
sudo /usr/local/bin/runvanta login
sudo /usr/local/bin/runvanta status
sudo /usr/local/bin/runvanta verify
sudo /usr/local/bin/runvanta doctor --json
```

## 已有 VPS 升级到 v1.1.2

迁移前请先保存快照，等会话、审批和多轮讨论结束，至少留出 1 GB 可用磁盘。升级会短暂停止工作台服务。

- 用 Linux 一键命令安装的 v1.0.0 可直接执行下方迁移命令。
- 用旧管理客户端安装的标准 x86_64 站点，请先在管理客户端执行 VPS OTA，确认工作台界面已更新到 1.0.64 或 1.0.65，且登录、群聊和工作台服务均已运行，再通过 SSH 执行一次迁移。仅更新界面不会安装 Rust 服务。原始 v1.0.10 8443 共存版 R2 可直接执行迁移，安装器会校验旧程序、域名和节点绑定。
- 迁移要求标准目录和域名。检测到文件不匹配、自定义群聊线路或旧回退备份冲突时会停止。请保留错误提示和已有备份，不要强行覆盖。ARM 服务器不适用。

```sh
curl -fsSL https://runvanta.ai/sh | sudo sh -s -- --migrate
sudo runvanta verify
```

迁移成功后，工作台、登录网关和群聊使用 Rust 服务。保留旧程序和 /var/backups/runvanta-wb-110 下的迁移备份。后续检查签名版本和主动更新可分别运行

```sh
sudo runvanta check-update
sudo runvanta update
```

如需撤销本次迁移，空闲时运行 `sudo runvanta rollback`。该命令切回迁移前的程序并保留当前数据。旧管理客户端的网页 OTA 需单独回退。全新安装没有上个版本可回退。

## 校验下载

[正式版 v1.1.2](https://github.com/servercat/runvanta-install/releases/tag/v1.1.2) 提供脚本、签名清单、签名、服务包及 SHA256SUMS。脚本在执行安装包前验证清单签名、版本、时效和 SHA256。可先下载并检查脚本，本版 install.sh 的 SHA256 为

```text
aba50251bd2224919b5f797561b74491a03abb07e17757c42cb5029f35933363
```
