import Foundation
import SwiftUI

struct ContentView: View {
    @StateObject private var state = LlamaState()
    @StateObject private var downloader = ModelDownloader()
    @State private var question = ""

    private let modelFileName = "DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf"

    private var modelURL: URL {
        URL(string: "https://huggingface.co/bartowski/DeepSeek-R1-Distill-Qwen-1.5B-GGUF/resolve/main/DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf?download=true")!
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                modelSection
                Divider()
                chatSection
            }
            .navigationTitle("LlamaChat")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { state.refreshModels() }
        }
    }

    private var modelSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("模型").font(.headline)
                Spacer()
                Button("刷新") { state.refreshModels() }
            }
            Text(state.statusText)
                .font(.footnote)
                .foregroundStyle(.secondary)

            ForEach(state.models) { file in
                HStack {
                    VStack(alignment: .leading) {
                        Text(file.name).font(.subheadline).lineLimit(1)
                        Text(file.sizeText).font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button("加载") { state.loadModel(file) }
                        .buttonStyle(.bordered)
                        .disabled(state.isBusy)
                }
            }

            if state.models.isEmpty {
                Text("没有模型：可以把 .gguf 放进「文件」App → 我的 iPhone → LlamaChat，然后点「刷新」；或者直接下载。")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            if downloader.isDownloading {
                ProgressView(value: downloader.progress)
                Text("下载中 \(Int(downloader.progress * 100))%  \(downloadedText)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Button("下载 DeepSeek-R1-Distill-Qwen-1.5B · Q4_K_M（1.12 GB）") {
                    let dest = state.documentsDirectory().appendingPathComponent(modelFileName)
                    downloader.start(url: modelURL, destination: dest) { url in
                        if url != nil {
                            Task { @MainActor in state.refreshModels() }
                        }
                    }
                }
                .buttonStyle(.bordered)
            }

            if let err = downloader.errorMessage {
                Text("下载失败：\(err)").font(.caption).foregroundStyle(.red)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    private var downloadedText: String {
        let done = ByteCountFormatter.string(fromByteCount: downloader.downloadedBytes, countStyle: .file)
        if downloader.totalBytes > 0 {
            let total = ByteCountFormatter.string(fromByteCount: downloader.totalBytes, countStyle: .file)
            return "\(done) / \(total)"
        }
        return done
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

                Button("发送") {
                    let q = question.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !q.isEmpty else { return }
                    question = ""
                    state.send(q)
                }
                .buttonStyle(.borderedProminent)
                .disabled(state.isBusy || state.loadedModelName == nil)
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
            }
            .padding(.bottom, 4)
        }
    }
}
