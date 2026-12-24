import Foundation
import SwiftUI

struct ContentView: View {
    @StateObject private var state = LlamaState()
    @StateObject private var downloader = ModelDownloader()
    @StateObject private var remote = RemoteChatClient()
    @StateObject private var cloud = CloudChatClient()
    @State private var question = ""
    @State private var mode = 0          // 0 = 本机模型, 1 = Windows 服务器, 2 = 在线 API
    @AppStorage("serverURL") private var serverURL = "http://192.168.1.5:8080"
    @AppStorage("cloudBaseURL") private var cloudBaseURL = "https://api.deepseek.com/v1"
    @AppStorage("cloudAPIKey") private var cloudAPIKey = ""
    @AppStorage("cloudModel") private var cloudModel = "deepseek-chat"
    @State private var showExportAlert = false
    @State private var exportMessage = ""
    @State private var showModelManager = false

    private var busy: Bool { state.isBusy || remote.isBusy || cloud.isBusy }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("", selection: $mode) {
                    Text("本机模型").tag(0)
                    Text("Windows 服务器").tag(1)
                    Text("API 接口").tag(2)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.top, 6)

                if mode == 0 { modelSection } else if mode == 1 { remoteSection } else { cloudSection }
                Divider()
                chatSection
            }
            .navigationTitle("LlamaChat")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { state.refreshModels() }
            .alert(exportMessage, isPresented: $showExportAlert) { Button("好", role: .cancel) {} }
            .sheet(isPresented: $showModelManager) {
                ModelManagerSheet(state: state, downloader: downloader)
            }
        }
    }

    private var modelSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("模型").font(.headline)
                Spacer()
                Button("＋ 添加 / 管理模型") { showModelManager = true }
                    .buttonStyle(.bordered)
                    .font(.caption)
                Button("刷新") { state.refreshModels() }
                    .font(.caption)
            }
            Text(state.statusText)
                .font(.footnote)
                .foregroundStyle(.secondary)
            if state.models.isEmpty {
                Text("还没有模型 → 点「＋ 添加 / 管理模型」下载或从「文件」App 导入 .gguf")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else if let m = state.loadedModelName {
                Text("已加载：\(m)　·　已有 \(state.models.count) 个模型")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Text("已有 \(state.models.count) 个模型 → 「＋ 添加 / 管理模型」里点「加载」")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    private var remoteSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Windows 服务器").font(.headline)
                Spacer()
                Button("测试连接") {
                    Task {
                        let ok = await remote.checkHealth(server: serverURL)
                        state.statusText = ok ? "Windows 服务器：连接成功" : "Windows 服务器：连不上（看 IP / 端口 / 防火墙）"
                    }
                }
            }
            TextField("http://192.168.1.5:8080", text: $serverURL)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.URL)
                .autocapitalization(.none)
                .disableAutocorrection(true)
            Text("Windows 上先跑 3_start_llama_server.bat，用 check_ip.bat 拿 IP；手机和电脑要在同一个 Wi-Fi。")
                .font(.footnote)
                .foregroundStyle(.secondary)
            if let e = remote.errorText {
                Text(e).font(.caption).foregroundStyle(.red)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    // MARK: 在线 API（OpenAI 兼容）

    private var cloudSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("在线 API").font(.headline)
                Spacer()
                Menu("选供应商") {
                    Button("DeepSeek 官方") { cloudBaseURL = "https://api.deepseek.com/v1"; cloudModel = "deepseek-chat" }
                    Button("OpenAI") { cloudBaseURL = "https://api.openai.com/v1"; cloudModel = "gpt-4o-mini" }
                    Button("Moonshot Kimi") { cloudBaseURL = "https://api.moonshot.cn/v1"; cloudModel = "moonshot-v1-8k" }
                    Button("硅基流动 SiliconFlow") { cloudBaseURL = "https://api.siliconflow.cn/v1"; cloudModel = "deepseek-ai/DeepSeek-R1-Distill-Qwen-7B" }
                    Button("阿里云百炼 DashScope") { cloudBaseURL = "https://dashscope.aliyuncs.com/compatible-mode/v1"; cloudModel = "qwen-plus" }
                    Button("OpenRouter") { cloudBaseURL = "https://openrouter.ai/api/v1"; cloudModel = "deepseek/deepseek-r1:free" }
                    Button("Ollama (局域网)") { cloudBaseURL = "http://192.168.1.23:11434/v1"; cloudModel = "qwen2.5:7b" }
                }
                .font(.caption)
                Button("测试连接") {
                    Task {
                        let ok = await cloud.check(baseURL: cloudBaseURL, apiKey: cloudAPIKey)
                        state.statusText = ok ? "在线 API：连接成功（\(cloudModel)）" : "在线 API：连接失败（看下面红字）"
                    }
                }
                .font(.caption)
            }
            TextField("baseURL  例如 https://api.deepseek.com/v1", text: $cloudBaseURL)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.URL)
                .autocapitalization(.none)
                .disableAutocorrection(true)
            SecureField("API Key  sk-...", text: $cloudAPIKey)
                .textFieldStyle(.roundedBorder)
                .autocapitalization(.none)
                .disableAutocorrection(true)
            TextField("模型名  例如 deepseek-chat / deepseek-reasoner", text: $cloudModel)
                .textFieldStyle(.roundedBorder)
                .autocapitalization(.none)
                .disableAutocorrection(true)
            Text("Key 只存在本机（UserDefaults，明文）不会上传；HTTPS 直连。接口需为 OpenAI 兼容的 /chat/completions（stream=true）。")
                .font(.footnote)
                .foregroundStyle(.secondary)
            if let e = cloud.errorText {
                Text(e).font(.caption).foregroundStyle(.red)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    private var chatSection: some View {
        VStack(spacing: 8) {
            ScrollView {
                Text(state.messageLog.isEmpty ? "加载模型后，在下面输入问题并点「发送」。" : state.messageLog)
                    .font(.system(size: 15))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .textSelection(.enabled)
            }

            HStack(alignment: .bottom) {
                TextField("问点什么…", text: $question, axis: .vertical)
                    .lineLimit(1...4)
                    .textFieldStyle(.roundedBorder)

                Button("发送") { submit() }
                    .buttonStyle(.borderedProminent)
                    .disabled(sendDisabled)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 8)

            HStack(spacing: 20) {
                if state.isBusy {
                    ProgressView().controlSize(.small)
                    Button("停止") { state.stop() }
                        .font(.caption)
                }
                Button("清空对话") { state.clearChat() }
                    .font(.caption)
                Button("导出组合输出") { exportCombined() }
                    .font(.caption)
            }
            .padding(.bottom, 4)
        }
    }

    private var sendDisabled: Bool {
        if busy { return true }
        if mode == 0 && state.loadedModelName == nil { return true }
        if mode == 2 && (cloudAPIKey.isEmpty || cloudModel.trimmingCharacters(in: .whitespaces).isEmpty) { return true }
        return false
    }

    private func submit() {
        let q = question.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return }
        question = ""
        if mode == 0 {
            state.send(q)
        } else if mode == 1 {
            state.messageLog += "\n\n>>> \(q)\n【Windows 服务器】"
            Task {
                await remote.send(server: serverURL, prompt: q) { piece in
                    state.messageLog += piece
                }
                if let e = remote.errorText { state.messageLog += "\n[错误] \(e)" }
            }
        } else {
            state.messageLog += "\n\n>>> \(q)\n【API 接口 · \(cloudModel)】"
            Task {
                await cloud.send(baseURL: cloudBaseURL, apiKey: cloudAPIKey, model: cloudModel, prompt: q) { piece in
                    state.messageLog += piece
                }
                if let e = cloud.errorText { state.messageLog += "\n[错误] \(e)" }
            }
        }
    }

    private func exportCombined() {
        let f = DateFormatter()
        f.dateFormat = "yyyyMMdd-HHmmss"
        let name = "组合输出-\(f.string(from: Date())).md"
        let url = state.documentsDirectory().appendingPathComponent(name)
        let text = "# 双设备组合输出\n\n- 时间：\(Date())\n- 设备：iPhone 12 Pro（LlamaChat）\n\n" + state.messageLog
        do {
            try text.write(to: url, atomically: true, encoding: .utf8)
            exportMessage = "已保存到 Documents：\(name)"
        } catch {
            exportMessage = "保存失败：\(error.localizedDescription)"
        }
        showExportAlert = true
    }
}
