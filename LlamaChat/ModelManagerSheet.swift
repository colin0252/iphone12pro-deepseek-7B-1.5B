import SwiftUI
import UniformTypeIdentifiers

// MARK: - 推荐模型（供「一键下载」）

struct ModelPreset: Identifiable {
    let id = UUID()
    let name: String
    let detail: String
    let url: String
}

enum ModelPresets {
    static let all: [ModelPreset] = [
        ModelPreset(name: "DeepSeek-R1-Distill-Qwen-1.5B · Q4_K_M",
                    detail: "1.12 GB · 会输出思考过程的蒸馏模型（默认推荐）",
                    url: "https://huggingface.co/bartowski/DeepSeek-R1-Distill-Qwen-1.5B-GGUF/resolve/main/DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf?download=true"),
        ModelPreset(name: "Qwen2.5-1.5B-Instruct · Q4_K_M",
                    detail: "约 1.0 GB · 通用对话，不输出思考",
                    url: "https://huggingface.co/bartowski/Qwen2.5-1.5B-Instruct-GGUF/resolve/main/Qwen2.5-1.5B-Instruct-Q4_K_M.gguf?download=true"),
        ModelPreset(name: "Llama-3.2-1B-Instruct · Q4_K_M",
                    detail: "约 0.8 GB · 超小、快",
                    url: "https://huggingface.co/bartowski/Llama-3.2-1B-Instruct-GGUF/resolve/main/Llama-3.2-1B-Instruct-Q4_K_M.gguf?download=true"),
        ModelPreset(name: "Qwen2.5-3B-Instruct · Q4_K_M",
                    detail: "约 1.9 GB · 质量更好（6GB 内存勉强）",
                    url: "https://huggingface.co/bartowski/Qwen2.5-3B-Instruct-GGUF/resolve/main/Qwen2.5-3B-Instruct-Q4_K_M.gguf?download=true"),
    ]
}

// MARK: - 模型管理页（列表 + 添加模型）

struct ModelManagerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var state: LlamaState
    @ObservedObject var downloader: ModelDownloader

    @State private var link = ""
    @State private var name = ""
    @State private var useMirror = true
    @State private var showFilePicker = false
    @State private var info = ""
    @State private var pendingDelete: ModelFile?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if state.models.isEmpty {
                        Text("还没有模型，用下面的方式添加。")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    ForEach(state.models) { file in
                        modelRow(file)
                    }
                    .onDelete { offsets in
                        if let i = offsets.first { pendingDelete = state.models[i] }
                    }
                } header: {
                    Text("已下载的模型（\(state.models.count)）")
                }

                Section("添加模型 · 推荐（点一下直接下载）") {
                    ForEach(ModelPresets.all) { p in
                        Button {
                            startDownload(urlString: p.url, preferredName: nil)
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(p.name).font(.subheadline)
                                Text(p.detail).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                        .disabled(downloader.isDownloading)
                    }
                }

                Section("添加模型 · 粘贴下载链接") {
                    TextField("https://.../xxx.gguf", text: $link)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.URL)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                    TextField("保存的文件名（可留空，自动取链接里的）", text: $name)
                        .textFieldStyle(.roundedBorder)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                    Toggle("HuggingFace 链接走国内镜像 hf-mirror.com", isOn: $useMirror)
                    Button("开始下载") {
                        startDownload(urlString: link, preferredName: name)
                    }
                    .disabled(link.trimmingCharacters(in: .whitespaces).isEmpty || downloader.isDownloading)
                }

                Section("添加模型 · 从「文件」App 选择 .gguf") {
                    Button("选择 .gguf 文件…") { showFilePicker = true }
                    Text("也可以：文件 App → 我的 iPhone → LlamaChat 里放好 gguf，回来点主界面的「刷新」。")
                        .font(.caption).foregroundStyle(.secondary)
                }

                if downloader.isDownloading {
                    Section("下载中") {
                        ProgressView(value: downloader.progress)
                        Text("\(Int(downloader.progress * 100))%  \(sizeLine)")
                            .font(.caption).foregroundStyle(.secondary)
                        Button("取消下载", role: .destructive) { downloader.cancel() }
                    }
                }

                if let e = downloader.errorMessage {
                    Section {
                        Text("下载失败：\(e)").font(.footnote).foregroundStyle(.red)
                    }
                }

                if !info.isEmpty {
                    Section {
                        Text(info).font(.footnote)
                    }
                }
            }
            .navigationTitle("模型管理")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") { dismiss() }
                }
            }
            .onAppear { state.refreshModels() }
            .fileImporter(isPresented: $showFilePicker,
                          allowedContentTypes: [.data],
                          allowsMultipleSelection: true) { result in
                handlePicked(result)
            }
            .confirmationDialog(
                "删除 \(pendingDelete?.name ?? "")？",
                isPresented: Binding(get: { pendingDelete != nil },
                                     set: { if !$0 { pendingDelete = nil } }),
                titleVisibility: .visible
            ) {
                Button("删除", role: .destructive) {
                    if let f = pendingDelete { state.deleteModel(f) }
                    pendingDelete = nil
                }
                Button("取消", role: .cancel) { pendingDelete = nil }
            }
        }
    }

    // MARK: 行

    @ViewBuilder
    private func modelRow(_ file: ModelFile) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(file.name).font(.subheadline).lineLimit(1)
                Text(file.sizeText + (state.loadedModelName == file.name ? " · 使用中" : ""))
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            if state.loadedModelName == file.name {
                Text("✓ 已加载").font(.caption).foregroundStyle(.green)
            } else {
                Button("加载") { state.loadModel(file) }
                    .buttonStyle(.bordered)
                    .disabled(state.isBusy)
            }
        }
    }

    // MARK: 下载

    private var sizeLine: String {
        let d = ByteCountFormatter.string(fromByteCount: downloader.downloadedBytes, countStyle: .file)
        if downloader.totalBytes > 0 {
            let t = ByteCountFormatter.string(fromByteCount: downloader.totalBytes, countStyle: .file)
            return "\(d) / \(t)"
        }
        return d
    }

    private func startDownload(urlString: String, preferredName: String?) {
        var s = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !s.isEmpty else { return }
        if s.contains("/blob/") { s = s.replacingOccurrences(of: "/blob/", with: "/resolve/") }
        if useMirror { s = s.replacingOccurrences(of: "https://huggingface.co/", with: "https://hf-mirror.com/") }
        guard let url = URL(string: s) else { info = "链接格式不对"; return }

        var fname = (preferredName ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if fname.isEmpty {
            fname = (url.lastPathComponent.removingPercentEncoding ?? url.lastPathComponent)
        }
        if fname.isEmpty || !fname.lowercased().hasSuffix(".gguf") {
            info = "文件名要以 .gguf 结尾：在「保存的文件名」里填一个，例如 model.gguf"
            return
        }
        let dest = state.documentsDirectory().appendingPathComponent(fname)
        if FileManager.default.fileExists(atPath: dest.path) {
            info = "已经有同名模型：\(fname)（换个文件名，或先在列表里删掉它）"
            return
        }
        info = "开始下载 \(fname) …"
        downloader.start(url: url, destination: dest) { url in
            Task { @MainActor in
                state.refreshModels()
                if url != nil {
                    info = "下载完成：\(fname) → 回列表点「加载」"
                } else {
                    info = "下载失败，看上面的错误提示"
                }
            }
        }
    }

    // MARK: 从「文件」App 导入

    private func handlePicked(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            var ok: [String] = []
            var bad: [String] = []
            for u in urls {
                let scoped = u.startAccessingSecurityScopedResource()
                defer { if scoped { u.stopAccessingSecurityScopedResource() } }
                let dest = state.documentsDirectory().appendingPathComponent(u.lastPathComponent)
                do {
                    if FileManager.default.fileExists(atPath: dest.path) {
                        try FileManager.default.removeItem(at: dest)
                    }
                    try FileManager.default.copyItem(at: u, to: dest)
                    ok.append(u.lastPathComponent)
                } catch {
                    bad.append("\(u.lastPathComponent): \(error.localizedDescription)")
                }
            }
            state.refreshModels()
            info = ok.isEmpty ? "没有导入到文件" : "已导入：\(ok.joined(separator: ", "))"
            if !bad.isEmpty { info += "\n失败：" + bad.joined(separator: "; ") }
        case .failure(let err):
            info = "选择文件失败：\(err.localizedDescription)"
        }
    }
}
