# Linux 服务器个人配置

本仓库用于普通 Linux 用户的终端环境。Mac 只编辑源码，个人设置由独立的 nix-darwin 和 Home Manager 仓库管理。非 Linux 主机忽略全部目标，仓库说明不会写入主目录。

## 新服务器

在目标用户下安装 chezmoi，使用仓库地址初始化。先检查差异，确认不会覆盖主机现有的 Shell 和 Git 设置，再应用。

```sh
chezmoi init https://github.com/likegears/dotfiles.git
chezmoi managed
chezmoi diff
chezmoi apply
chezmoi verify
```

已有服务器可用 `chezmoi git -- pull --ff-only` 更新源目录，查看 `chezmoi diff` 后运行 `chezmoi apply`。配置按目标机的命令检测结果选择，安装新的工具后重新应用即可。不会自动安装软件、配置系统服务或分发密钥。

## 主机差异

- Bash 是基础环境。Zsh、Fish、Nushell、tmux、Starship、Neovim、Helix、Yazi 等按需启用。
- Git 读取本机 chezmoi 配置的 `[data]` 中的 `name`、`email` 和 `signingkey`。签名仍开启。签名公钥与可用的签名程序要在主机单独配置，主机覆盖项放在 `~/.config/git/config.local`。
- 默认跳过 SSH 配置，不需要 1Password。主机地址、跳板、密钥路径保存在 1Password 的安全笔记中。Git 只保存引用，私钥不参与同步。
- 已有的 `SSH_AUTH_SOCK` 保持不变。无须安装 1Password 桌面应用。不要把凭据、私钥或环境变量文件加入 Git。
- 不自动删除以前部署的桌面文件。旧版本用户应先检查本机文件，再自行清理无用项。

## 可选的 SSH 同步

只在可信服务器上使用。先备份 `~/.ssh/config`，安装 `op`，并确认运行 chezmoi 的进程能通过 `OP_SERVICE_ACCOUNT_TOKEN` 读取 `op://Agent-Vault/chezmoi-server-ssh/notesPlain`。仅为该次调用提供令牌，不要放进启动文件或 Git。没有合适的只读权限时保持默认关闭。

在本机 chezmoi 配置的 `[data]` 下设置 `manageSSH = true`。已有配置还需确认 `[onepassword]` 下有 `mode = "service"`。先用 `chezmoi status` 确认变更，再执行 `chezmoi apply`。`diff` 会显示渲染后的主机信息，避免把输出写入共享日志。读取失败或笔记为空时模板会报错。生成的 `~/.ssh/config` 仅当前用户可读写，单机覆盖放在 `~/.ssh/config.local`。

修改共享主机时直接更新安全笔记。模板仅在本机有 1Password agent 套接字时，才把笔记中的 `# @optional-1password-agent` 替换为对应的 `IdentityAgent` 指令。默认不转发 SSH agent。

## 发布

在维护端审阅并提交源码后，推送到 GitHub 的 `origin/main`。服务器从同一仓库拉取。Mac 的每周维护任务不触碰此仓库。
