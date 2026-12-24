# 下载太慢 / 生成太慢 怎么办

## 一、下载慢（截图：curl 13 KB/s，剩余 29 分钟）

原因：直连 github.com 在国内被限速。**已改脚本：自动走镜像，按顺序试，失败自动换下一个。**

### 新版 `0_deploy.bat` 会自动试这些地址

llama.cpp 包（26 MB）：

| 顺序 | 地址 |
|---|---|
| 1 | `https://gh-proxy.com/https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-cpu-x64.zip` |
| 2 | `https://ghfast.top/https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-cpu-x64.zip` |
| 3 | `https://ghproxy.net/https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-cpu-x64.zip` |
| 4 | 直连 github（最后兜底） |

模型（1.12 GB）：

| 顺序 | 地址 |
|---|---|
| 1 | `https://hf-mirror.com/bartowski/DeepSeek-R1-Distill-Qwen-1.5B-GGUF/resolve/main/DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf?download=true` |
| 2 | `https://modelscope.cn/models/unsloth/DeepSeek-R1-Distill-Qwen-1.5B-GGUF/resolve/master/DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf` |
| 3 | huggingface.co 直连（兜底） |

判速规则（写在 try_download.bat 里）：`--speed-limit 30000 --speed-time 20`
→ 连续 20 秒低于 30 KB/s 就自动放弃这个镜像、换下一个。

### 用法（和以前一样）

1. 删掉旧 windows 文件夹 → 用新 zip 解压（多了 `try_download.bat`）
2. 双击 **0_deploy.bat** —— 这次每一行前面会有 `[try]` / `[ok]` / `[fail]` 提示，看到 `[ok]` 就是成了

### 还能更快 / 镜像全挂时

- 重跑同一个 bat：curl 有 `-C -`，**已下载的部分不会重下**，接着续传
- 浏览器下载也行（把上面的镜像地址粘到地址栏）；迅雷/IDM 多线程更快
- 手机热点/换网络：有时是运营商限速，换网（比如手机热点）就快
- GitHub 代理每天会换：搜「github 加速 每日检测」；用法都一样——在 github url 前面加镜像前缀

## 二、如果说的「慢」是回答速度（4~8 token/s）

i5-6300U（2 核 4 线程，2016 年 CPU）跑 1.5B Q4_K_M 的物理上限大概就是 4~8 t/s。能做的：

1. **-t 4 已经满线程**（3_start_llama_server.bat 里）；别再开浏览器等吃 CPU 的东西
2. **换更小的量化**：Q3_K_M（0.92 GB，快 ~1.3 倍）或 IQ4_XS（1.02 GB）
3. **缩短上下文**：-c 2048 → -c 1024（首 token 更省时）
4. **少让模型想太久**：llama-server 新版有 `--reasoning-budget 256`（默认不限，DeepSeek-R1 的思考段又长又慢），
   加到 3_start_llama_server.bat 的命令行末尾试试；或者提问时写「一句话回答」
5. 开 Flash Attention（可能小幅加速）：命令行加 `-fa on`
6. 备选：**用 iPhone 的「本机模型」模式**（A14 + Metal，15~25 t/s，比 X260 快 3~5 倍）；
   Windows 服务器只在手机不想装模型 / 电量低时用
7. 看谁拖后腿：同时开任务管理器 → 性能，看 CPU 是否 100%（是 = 已尽全力）


---

## 2026-12-24 追加：连镜像都只有 4-6 KB/s 怎么办

截图显示 4 个镜像全部 [fail]：ghfast.top 6 KB/s、gh-proxy.com 4 KB/s、ghproxy.net 4 KB/s、github 直连 4 KB/s。
说明这条网络到 GitHub 的线路整体被限速，不是某个镜像的问题。按顺序试：

### 方案 1（最快）：winget 装 llama.cpp —— 走微软 CDN

双击 **winget_llama_server.bat**（= 在 cmd 里执行 `winget install --id ggml.llamacpp -e`）。
它从微软的 CDN 下载，国内通常几十 MB/s。装完脚本会把 llama-server.exe 拷到当前文件夹。
（没有 winget：Microsoft Store 搜并安装「App Installer」。）

装好后双击 3_start_llama_server.bat 即可（新脚本会自动找 PATH 里的 llama-server）。

### 方案 2：模型单独下（hf-mirror 是国内站，一般快）

双击 **2_download_model.bat**（先试 hf-mirror.com，再 modelscope.cn）。
模型和 llama-server 互不影响，可以分开来。

### 方案 3：耐心版（不设速度阈值）

双击 **0_deploy_patient.bat**：去掉 --speed-limit 限速阈值的判断，慢也照样下（curl -C - 断点续传，
中途 Ctrl+C 或断网都没事，重跑就接着下）。4~6 KB/s 就挂着让它跑。
另外 0_deploy.bat 的 try_download.bat 阈值已从 30KB/s 降到 8KB/s（SPEED_LIMIT 环境变量可调）。

### 方案 4：换网络

- 手机开「个人热点」→ X260 连热点 → 重试
- 或者换个 Wi-Fi / 用手机数据线 USB 共享网络

### 方案 5：浏览器 + 迅雷/IDM 多线程

把镜像链接粘到浏览器或迅雷/IDM（多线程能显著提速）：
- https://gh-proxy.com/https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-cpu-x64.zip
- https://ghfast.top/https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-cpu-x64.zip
下载到 D:\llama 后直接双击 0_deploy.bat（会跳过已下载的部分）。
