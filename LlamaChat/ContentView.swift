import Foundation
import SwiftUI

struct ContentView: View {
    @StateObject private var state = LlamaState()
    @StateObject private var downloader = ModelDownloader()
    @StateObject private var remote = RemoteChatClient()
    @State private var question = ""
    @State private var mode = 0          // 0 = 本机模型, 1 = Windows 服务器
    @AppStorage("serverURL") private var serverURL = "http://192.168.1.5:8080"
    @State private var showExportAlert = false
    @State private var exportMessage = ""
    @State private var showModelManager = false

    private var busy: Bool { state.isBusy || remote.isBusy }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("", selection: $mode) {
                    Text("本机模型").tag(0)
                    Text("Windows 服务器").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.top, 6)

                if mode == 0 { modelSection } else { remoteSection }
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
                    .disabled(busy || (mode == 0 && state.loadedModelName == nil))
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

    private func submit() {
        let q = question.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return }
        question = ""
        if mode == 0 {
            state.send(q)
        } else {
            state.messageLog += "\n\n>>> \(q)\n【Windows 服务器】"
            Task {
                await remote.send(server: serverURL, prompt: q) { piece in
                    state.messageLog += piece
                }
                if let e = remote.errorText { state.messageLog += "\n[错误] \(e)" }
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
