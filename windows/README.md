# Windows 侧 · llama-server 服务端（ThinkPad X260）

> ⚠️ 2026-12-24 修复：上一版 .bat 是 UTF-8 编码的中文脚本，中文 Windows 的 cmd 用 GBK 读批处理 → 中文乱码 → "不是内部或外部命令" → 闪退。
> 这一版全部改成 **纯英文 ASCII**、**英文文件名**。请删掉旧的 windows 文件夹，用新 zip 解压出来的这些文件。

## 文件（都放在同一个文件夹，例如 D:\llama）

| 文件 | 做什么 |
| --- | --- |
| 0_deploy.bat | **先点它**：下 llama-server（26MB）+ 模型（1.12GB） |
| 1_download_llama_server.bat | 单独下 llama.cpp Windows CPU 版 b13368 |
| 2_download_model.bat | 单独下 DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf |
| 4_firewall_allow_8080.bat | **右键 → 以管理员身份运行**，放行 TCP 8080 入站 |
| 3_start_llama_server.bat | 启动服务（窗口别关） |
| check_ip.bat | 看本机 IPv4 → iPhone 里填 http://这个IP:8080 |
| 5_selftest.bat | 看 http://localhost:8080/health |

## 顺序

1. 解压到 D:\llama（路径别带中文）
2. 双击 **0_deploy.bat** → 出现 llama-server.exe + DeepSeek-R1-...gguf 两行文件名 = 成功
3. 右键 **4_firewall_allow_8080.bat** → 以管理员身份运行（会显示 Done）
4. 双击 **3_start_llama_server.bat** → 等它打 main: server is listening on http://0.0.0.0:8080（别关窗口）
5. 双击 **check_ip.bat** → 记下 IPv4（如 192.168.1.23）
6. iPhone → LlamaChat → 顶部「Windows 服务器」→ 填 http://192.168.1.23:8080 → 测试连接 → 提问

## 之前闪退的另一个自查

- 双击 .bat 后黑窗口一闪就走：说明某行解析出错。现在这版是纯 ASCII，正常会停在 pause 等你按键。
- 如果还是闪：开始菜单 → 搜 cmd → 打开 → 输入 cd /d D:\llama 回车 → 输入 0_deploy.bat 回车，看报错是什么。

## 连不上排查

1. 手机和 X260 同一 Wi-Fi？路由器 AP 隔离 → 改连 iPhone 个人热点（电脑连热点后 IP 通常 172.20.10.x）
2. 3_start_llama_server 的窗口还开着吗？要等它打出 listening on http://0.0.0.0:8080
3. 4_firewall_allow_8080.bat 用管理员跑过吗
4. 5_selftest.bat 在本机通吗？通 → 问题在防火墙/网络；不通 → 服务没起
5. IP 变了 → 重跑 check_ip.bat

## 常用参数（改 3_start_llama_server.bat）

llama-server.exe -m <model> --host 0.0.0.0 --port 8080 -c 2048 -t 4 -np 1
  -c 2048 上下文；-t 4 线程（2核4线程满载）；-np 1 1 个并发槽
  改端口：把 --port 8080 改 8081，手机地址也改 8081
停止：在这个窗口按 Ctrl+C


## 下载慢？(2026-12-24 更新)
0_deploy.bat / 1_download_llama_server.bat / 2_download_model.bat 现在会自动走镜像（gh-proxy.com、ghfast.top、ghproxy.net、hf-mirror、modelscope），
via try_download.bat（速度 <30KB/s 20 秒就自动换下一个）。详见 速度优化.md。


## Clash 用户（2026-12-24 更新）
有 Clash 就简单了：开节点 → 双击 0_deploy_clash.bat（自动扫 7890/7897/10809... 端口，走你的节点直连 github+huggingface）。
- 指定端口：0_deploy_clash.bat 7890
- 先测哪个端口/节点最快：clash_speed_test.bat
- 注意：curl.exe 不走 Windows 的「系统代理」设置，所以脚本里是设 HTTP_PROXY/HTTPS_PROXY 环境变量来走 127.0.0.1:端口；
  或者在 Clash 里开 TUN 模式（全局接管）也行。


## 自己选节点：clash_pick_node.bat（2026-12-24）

双击 **clash_pick_node.bat**：
1) 自动找 Clash 的 external controller（9090 / 9097 / 9091 / 9876，找不到会让你填）
2) 列出所有 Selector 组（如「节点选择 / Proxy」）→ 选组
3) 列出组里全部节点（可先 y 测延迟：调 /proxies/{name}/delay，显示 xxx ms）
4) 选号码 → PUT /proxies/{组} {"name":"节点"} 切过去（并回读 now 确认）
5) 自动读 /configs 的 mixed-port → 问你要不要直接跑 0_deploy_clash.bat 端口

- 有 API secret（Clash Verge：设置 → 外部控制 → Secret）：clash_pick_node.bat -Secret XXX
- 指定端口：clash_pick_node.bat -Port 9097
- 纯 PowerShell 脚本 clash_pick_node.ps1，bat 只是 launcher


## 其它 App 接入（OpenAI 兼容）
llama-server 本身就是 OpenAI 兼容 API： http://IP:8080/v1/chat/completions （也可 /v1/models）
- 默认不验 key；想验：在本目录新建 api_key.txt 写一行你的 key → 3_start_llama_server.bat 会加 --api-key
- 别的 App（Chatbox / Cherry Studio / 沉浸式翻译 / Python openai）填 Base URL http://IP:8080/v1 + 任意 API Key 即可
