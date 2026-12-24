# Windows 侧 · llama-server 服务端（ThinkPad X260）

这个文件夹放在 Windows 上（例如 D:\llama），双击脚本就能把 X260 变成「推理服务器」，
让 iPhone 上的 LlamaChat 通过 Wi-Fi 调它：同一 Wi-Fi → http://本机IP:8080。

## 第一次：按顺序双击

| 步骤 | 文件 | 做什么 |
| --- | --- | --- |
| 1 | 1_下载llama-server.bat | 下 llama.cpp Windows CPU 版 26MB（b13368），解压出 llama-server.exe |
| 2 | 2_下载模型.bat | 从 hf-mirror 下 DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf（1.12GB，可断点续传） |
| 3 | 4_防火墙放行.bat | **右键 → 以管理员身份运行**，放行 TCP 8080 入站 |
| 4 | 3_启动llama-server.bat | 启动服务（窗口别关） |
| 5 | 查IP.bat | 看本机 IPv4，例如 192.168.1.23 → iPhone 上填 http://192.168.1.23:8080 |
| 6 | 5_自测.bat | 可选：看 /health 返回 ok |

> 所有文件必须和 llama-server.exe、gguf 放在同一个文件夹（脚本用 %~dp0 取自己所在目录）。

## iPhone 上

1. 打开 LlamaChat（新版：顶部多了「本机模型 / Windows 服务器」切换）
2. 切到「Windows 服务器」→ 地址填 http://192.168.1.23:8080 → 点「测试连接」→ 显示「连接成功」
3. 输入问题点「发送」→ 回答从 Windows 流式过来（会带「【Windows 服务器】」标记）
4. 想「组合输出」：先「本机模型」问一遍（带【本机】），再 Windows 服务器问一遍 → 点「导出组合输出」→
   Documents 里多出 组合输出-yyyyMMdd-HHmmss.md（爱思助手→应用→LlamaChat→文件 里能拿出来）

## 连不上时按这个排查

1. 手机和 X260 是不是同一个 Wi-Fi？（路由器开了「AP 隔离」就不通 → 换手机热点：
   iPhone 开个人热点 → 电脑连该热点 → 查IP.bat 一般给 172.20.10.x）
2. 3_启动llama-server.bat 的窗口还开着吗？要等它打出 listening ... http://0.0.0.0:8080
3. 4_防火墙放行.bat 是用管理员身份跑的吗？（或控制面板→Windows Defender 防火墙→入站规则）
4. 5_自测.bat 在本机通吗？通 → 问题在防火墙/网络；不通 → 服务没起。
5. IP 有没有变？（DHCP 会换，重跑 查IP.bat）

## 常用参数

- llama-server.exe -m <模型> --host 0.0.0.0 --port 8080 -c 2048 -t 4 -np 1
  - -c 2048 上下文；-t 4 线程（4 线程=2核4线程满载）；-np 1 只留 1 个并发槽
  - 想限制思考长度可加 --reasoning-budget 512 试试（新版支持）
- 给别的问题：/v1/chat/completions（OpenAI 兼容）里 messages 数组；也可以直接浏览器开 http://localhost:8080 用它的 web 界面。
- 停止：在 llama-server 窗口按 Ctrl+C。
