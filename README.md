# LlamaChat · llama.cpp iOS 云编译（GitHub Actions → 未签名 IPA）

不用 Mac：用 GitHub Actions 的 macOS runner 把 llama.cpp 的 iOS 版（XCFramework）+ 一个最小 SwiftUI App 编译成未签名 IPA，
再用爱思助手签名，装到 iPhone 12 Pro。

## 仓库内容

| 路径 | 作用 |
| --- | --- |
| .github/workflows/build-ipa.yml | 一键云编译：下载 llama.cpp 官方 XCFramework → xcodegen → xcodebuild → 打包未签名 IPA |
| project.yml | XcodeGen 工程描述（不用手写 .xcodeproj） |
| LlamaChat/LlamaContext.swift | llama.cpp C API 的 Swift 封装（照官方 examples/llama.swiftui，加了 Metal offload） |
| LlamaChat/LlamaState.swift | 模型加载 + 流式生成 |
| LlamaChat/ModelDownloader.swift | 从 HuggingFace 直接下载 gguf |
| LlamaChat/ContentView.swift | 界面：模型列表 / 下载 / 对话框 |
| LlamaChat/Info.plist | 打开「文件」App 共享（方便把 gguf 放进 App 的 Documents） |

## 怎么跑

### 1) 把本文件夹传到 GitHub 仓库

在 GitHub 新建一个仓库（带 README 的空仓库就行），然后本地：

~~~bash
cd llama-ios-github
git init
git add .
git commit -m "init"
git branch -M main
git remote add origin https://github.com/<你的用户名>/<仓库名>.git
git push -u origin main
~~~

也可以用网页：Add file → Upload files，把整个文件夹拖进去（注意 .github 下的文件也要传）。

### 2) 运行 workflow

仓库页 → Actions → 左边 **Build unsigned iOS IPA** → **Run workflow** → llama_build 保持默认 b13368 → Run workflow。
第一次大约 5～10 分钟（下载 76MB 的 xcframework + brew install xcodegen + xcodebuild）。

### 3) 下载 IPA

Run 跑完 → 页面最下面 **Artifacts** → 下载 LlamaChat-unsigned-ipa → 解压得到 LlamaChat-unsigned.ipa。

### 4) 爱思助手签名 + 安装

1. iPhone 12 Pro 数据线连电脑，打开爱思助手。
2. 工具箱 → IPA 签名 → 选 LlamaChat-unsigned.ipa。
3. 用 Apple ID 签名（输入自己的 Apple ID）→ 开始签名 → 成功后「安装到设备」。
4. iPhone：设置 → 通用 → VPN 与设备管理 → 开发者 App → 信任你的 Apple ID 证书。
5. 回桌面打开 LlamaChat。免费签名 7 天过期，过期重新签一次就行（不用重新编译）。

### 5) App 里加载模型

- 打开 App → 「模型」区 → 点 **下载 DeepSeek-R1-Distill-Qwen-1.5B · Q4_K_M（1.12 GB）** → 等进度 100%。
- 或者 iPhone Safari 下好 gguf → 「文件」App → 长按 → 拷贝 → 存到「我的 iPhone → LlamaChat」→ 回 App 点「刷新」。
- 模型出现在列表后点「加载」→ 等 5～20 秒 → 输入问题 → 发送。

> DeepSeek-R1 会先输出一段思考文字，再给答案，都是正常文本。

## 可改的参数

- 换 llama.cpp 版本：Run workflow 时改 llama_build（去 https://github.com/ggml-org/llama.cpp/releases 找最新的 bXXXX）。
- 换模型：改 LlamaChat/ContentView.swift 里的 modelURL / modelFileName；或直接把 .gguf 放进 App 的 Documents。
- 上下文长度：LlamaContext.create_context(path:) 的 n_ctx（默认 2048）；n_len 默认 1024 是单次最多生成 token 数。
- 改 bundle id：project.yml 的 PRODUCT_BUNDLE_IDENTIFIER。

## 常见问题

| 现象 | 处理 |
| --- | --- |
| 下载 xcframework 404 | llama_build 的 tag 不对；换一个新的 nightly build tag |
| 构建失败 | Run 页面下 Artifacts 里会自动上传 xcodebuild-log，看最后几行报错 |
| 打开 App 闪退 | 模型文件不完整（重新下载）；或内存不够（只能用 1.5B，别用 7B） |
| 签名后打不开 | 设置 → 通用 → VPN 与设备管理 里要信任证书；免费签名 7 天到期要重签 |
| 找不到模型 | 放到「文件」App → 我的 iPhone → LlamaChat，然后点 App 里的「刷新」 |

## 注意

- 公开仓库的 Actions 完全免费；私有仓库的 macOS runner 按 10 倍分钟计费（免费额度 2000 分钟/月 → 实际约 200 分钟）。
- 本 workflow 产出的是**未签名** IPA（CODE_SIGNING_ALLOWED=NO），必须用爱思助手 IPA 签名后才能装。

## 双设备协同（Windows llama-server 模式）

App 顶部多了「本机模型 / Windows 服务器」切换：在 Windows 上跑 llama-server（见 windows/ 的脚本：1_下载 → 2_下载模型 → 4_防火墙放行 → 3_启动 → 查IP），
iPhone 里切「Windows 服务器」填 http://<电脑IP>:8080 → 测试连接 → 提问，回答从 Windows 流式过来。
「本机模型」也问一遍后点「导出组合输出」，Documents 里会有 组合输出-时间.md。
详见 ../双设备协同-方案.md。


## v2.3 · 模型管理（可添加模型）

主界面「模型」处现在有「＋ 添加 / 管理模型」按钮，打开 **模型管理** 页（LlamaChat/ModelManagerSheet.swift）：

- 已下载的模型列表：名称 / 大小 / 「使用中」标记，每行可「加载」；左滑可删除（正在用的模型不让删）
- 添加模型 ① **推荐列表**（点一下直接下载）：DeepSeek-R1-Distill-Qwen-1.5B Q4_K_M、Qwen2.5-1.5B-Instruct Q4_K_M、
  Llama-3.2-1B-Instruct Q4_K_M、Qwen2.5-3B-Instruct Q4_K_M
- 添加模型 ② **粘贴下载链接**：支持任意 .gguf 直链；自动把 href 的 /blob/ 改成 /resolve/；
  开了「走 hf-mirror.com」开关会把 huggingface.co 换成 hf-mirror.com；文件名可留空自动取
- 添加模型 ③ **从「文件」App 选择 .gguf**（fileImporter，支持多选，直接拷进 Documents）
- 下载中显示进度百分比 + 已下/总量，可「取消下载」


## v2.6 · 三个模式（在线 API）

顶部 Picker 现在是三分段：本机模型 / Windows 服务器 / **API 接口**。
新文件 LlamaChat/CloudChatClient.swift：OpenAI 兼容 /chat/completions（Bearer Key、SSE 流式、/models 测试连接）。
API 接口页：供应商菜单（DeepSeek 官方 / OpenAI / Kimi / 硅基流动 / 阿里百炼 / OpenRouter / Ollama）+ baseURL + API Key + 模型名 输入。
另外 3_start_llama_server.bat 支持可选的 --api-key（在 windows/ 放 api_key.txt 即启用，别的 App 用 http://IP:8080/v1 接入时要带 Key）。
详见 ../在线API-说明.md
