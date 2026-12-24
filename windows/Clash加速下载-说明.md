# 有 Clash 就简单了 · 走节点直连下载

Clash 开节点后，下载就不用折腾镜像了：`0_deploy_clash.bat` 会通过你的节点**直连** GitHub / HuggingFace。

## 怎么用（1 步）

1. Clash 里选一个能用的节点（**规则模式** 或 全局 都行）
2. 双击 **`0_deploy_clash.bat`**
   - 它会自动扫描本机代理端口（7890 / 7897 / 7891 / 7892 / 10809 / 10808 / 1080 / 2080 / 8080）
   - 找到后设 `HTTP_PROXY=http://127.0.0.1:端口`、`HTTPS_PROXY=…`，然后 curl 走代理直连
   - 依次下载 llama-server zip（26MB）→ 模型（1.12GB）→ tar 解压

**端口没自动识别到 / 想指定**：在 cmd 里跑
```
0_deploy_clash.bat 7890
```
（Clash Verge / Verge Rev 默认混合端口 **7897**；Clash for Windows 是 **7890**；v2rayN 的 http 端口 10809）

## 先测速（可选）

双击 **`clash_speed_test.bat`** —— 对每个候选端口用 5MB 样本量一次速，打印 `port XXXX : N bytes/sec`。
哪个端口数字大就用哪个（换节点后再测一次）。

## 两个关键点

1. **curl.exe 不读 Windows 的「系统代理」设置**（那是 WinINet 的）。所以脚本里必须设 `HTTP_PROXY` / `HTTPS_PROXY` 环境变量。
   在 Clash 里打开「系统代理」对浏览器有效，对 curl.exe 无效 —— 但 `0_deploy_clash.bat` 已经帮你设了。
   另一个办法是 Clash 开 **TUN 模式**（global 接管），那什么都走了。
2. 如果 Clash 规则把 github.com / huggingface.co 判成「直连(direct)」→ 下载还是慢。
   在 Clash 规则里把这两个域名指到节点（或临时切「全局(Global)」模式）。

## 代理开好了还想用别的脚本

`0_deploy.bat` 的镜像下载也会沾光（镜像+g hproxy 走代理通常也快）。但直接 `0_deploy_clash.bat` 最简单。
下载过的东西会 skip（`if exist` 判断），不会重下。
