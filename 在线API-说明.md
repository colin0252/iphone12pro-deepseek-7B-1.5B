# 不止本地：两种「接进来 / 接出去」

App 的顶部现在有 **三个标签**：`本机模型` · `Windows 服务器` · **`API 接口`**（新增）。

---

## A. App 里填 API Key → 接外面的在线 API（OpenAI 兼容）

选 **「API 接口」** 标签 → 「选供应商」菜单选一个，或手填三样：

| 供应商 | baseURL | 模型名示例 |
|---|---|---|
| DeepSeek 官方 | https://api.deepseek.com/v1 | deepseek-chat / deepseek-reasoner |
| OpenAI | https://api.openai.com/v1 | gpt-4o-mini |
| Moonshot Kimi | https://api.moonshot.cn/v1 | moonshot-v1-8k |
| 硅基流动 SiliconFlow | https://api.siliconflow.cn/v1 | deepseek-ai/DeepSeek-R1-Distill-Qwen-7B |
| 阿里云百炼 DashScope | https://dashscope.aliyuncs.com/compatible-mode/v1 | qwen-plus |
| OpenRouter | https://openrouter.ai/api/v1 | deepseek/deepseek-r1:free |
| Ollama（局域网另一台机器） | http://192.168.1.23:11434/v1 | qwen2.5:7b |

1. 填 **baseURL**、**API Key**（SecureField，隐藏显示）、**模型名**
2. 点 **「测试连接」**（GET {baseURL}/models，200 就通过）
3. 输入问题 → 发送 —— 和本地模式一样流式出字（会标【API 接口 · 模型名】）

要点：
- 支持**任何 OpenAI 兼容**的 `/chat/completions`（`stream: true`）接口 —— 上面只是预设。
- `baseURL` 写不写 `/v1`、结尾带不带 `/` 都行；如果粘的是完整 `/chat/completions` 地址也会被自动削掉。
- Key 存在本机 `UserDefaults`（@AppStorage）明文里，不会上传；走 HTTPS 直连。
- 发送按钮：没填 Key 或模型名时不可点。
- 状态码提示：HTTP 401/402/404 → 提示「Key 错 / 模型名错 / 余额不足」。

---

## B. 反过来：别的 App 接你的 Windows llama-server（也是 OpenAI 兼容）

Windows 的 llama-server 本身就是 OpenAI 兼容服务器，**同一 Wi-Fi 的任何 App/脚本都能用**：

- Base URL: `http://192.168.1.23:8080/v1`（`check_ip.bat` 查 IP）
- API Key: 默认**不校验**（不用填，或随便填一个）
- 模型名: 随便填（如 `deepseek-r1-1.5b`）
- 接口: `POST /v1/chat/completions`、`GET /v1/models`，也支持 `/v1/completions`

常见接法：Chatbox / Cherry Studio → 设置 → 模型提供方 → 选「OpenAI API 兼容」→ 填上面三项；
沉浸式翻译 → 自定义 API；SillyTavern、Open WebUI、Python 的 openai 包：

```python
from openai import OpenAI
c = OpenAI(base_url="http://192.168.1.23:8080/v1", api_key="anything")
print(c.chat.completions.create(model="llama", messages=[{"role":"user","content":"你好"}]).choices[0].message.content)
```

### 想让它先验 Key（防止别人蹭）

在 `windows/` 里新建 `api_key.txt`，写一行自己的 key（例如 `sk-local-123456`），
然后跑 `3_start_llama_server.bat` —— 它会读 api_key.txt 并加 `--api-key 那个key`。
此后其他 App 必须带 `Authorization: Bearer sk-local-123456` 才能调用（iPhone App 的「Windows 服务器」模式没填 key 就会 401）。

（`api_key.txt.example` 是模板；删掉 api_key.txt 就回到「不验 key」。）

---

## C. 本机模型 模式 = 完全离线

「本机模型」= iPhone 本地 llama.cpp，不联网。
「Windows 服务器」= 局域网服务器（0.0.0.0:8080）。
「API 接口」= 互联网上的 OpenAI 兼容服务（填 Key）。
