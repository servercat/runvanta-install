# Runvanta Linux VPS

## 一键安装

先在 [Runvanta 官网](https://runvanta.ai/login/#register) 用邮箱注册。在一台全新的 Linux x86_64 服务器上打开 SSH 终端，运行

```sh
curl -fsS https://runvanta.ai/sh | sudo sh
```

已用 root 登录时，将末尾的 `sudo sh` 换成 `sh`。输入注册邮箱和登录密码，密码输入时不回显。请在受信任的服务器上操作。安装程序检查环境、安装缺少的依赖、核验签名、绑定账号并申请域名与公网证书。等到出现“工作台已就绪”后，去[官网登录](https://runvanta.ai/login/)打开工作台。首次签发需要等待 DNS 生效。

- 支持 systemd 环境下的 Debian 11–13、Ubuntu 22.04 / 24.04 和 CentOS Stream 9。建议至少 1 GB 内存，激活时至少需要 768 MiB 总内存和 384 MiB 可用内存。
- 需要公网 IPv4、正确的系统时间和可信系统证书。请预先安装 curl，并放行入站 TCP 80 和 443。443 被占用时需要另行开放 8443。服务器需要能访问 GitHub Releases、官网、系统软件源和证书服务。
- 适用于新安装，检测到旧部署会停止。请勿用此命令升级、迁移或覆盖旧工作台。Windows 本机节点配对需单独配置。
- 在邮箱提示处直接回车可稍后登录。遇到证书、网络或端口问题，修复后用下面的 login 命令继续，无需重装。

```sh
sudo /usr/local/bin/runvanta login
sudo /usr/local/bin/runvanta status
sudo /usr/local/bin/runvanta verify
sudo /usr/local/bin/runvanta doctor --json
```

## 校验下载

[正式版 v1.0.0](https://github.com/servercat/runvanta-install/releases/tag/v1.0.0) 提供脚本、签名清单、签名、服务包及 SHA256SUMS。脚本会在运行安装包前验证清单签名、版本、时效和 SHA256。也可预先下载脚本检查内容，核对该版本 install.sh 的 SHA256 后执行。

```text
d29f4cab0d78e77c0ba2ddf6d52f18401bfd6932ca93bc783e05f8fcdfd0bedb
```
