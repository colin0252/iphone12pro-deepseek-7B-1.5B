import Foundation
import Combine

struct ModelFile: Identifiable {
    let id = UUID()
    let url: URL

    var name: String { url.lastPathComponent }

    var sizeText: String {
        let attrs = try? FileManager.default.attributesOfItem(atPath: url.path)
        let size = (attrs?[.size] as? NSNumber)?.int64Value ?? 0
        return ByteCountFormatter.string(fromByteCount: size, countStyle: .file)
    }
}

@MainActor
final class LlamaState: ObservableObject {
    @Published var messageLog: String = ""
    @Published var isBusy: Bool = false
    @Published var statusText: String = "未加载模型"
    @Published var loadedModelName: String? = nil
    @Published var models: [ModelFile] = []

    private var llamaContext: LlamaContext?

    func documentsDirectory() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    func refreshModels() {
        let dir = documentsDirectory()
        let files = (try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles])) ?? []
        models = files
            .filter { $0.pathExtension.lowercased() == "gguf" }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
            .map { ModelFile(url: $0) }
    }

    func loadModel(_ file: ModelFile) {
        guard !isBusy else { return }
        isBusy = true
        statusText = "正在加载 \(file.name) …"
        let path = file.url.path

        Task {
            do {
                let ctx = try await Task.detached(priority: .userInitiated) {
                    try LlamaContext.create_context(path: path)
                }.value
                self.llamaContext = ctx
                self.loadedModelName = file.name
                self.statusText = "已加载：\(file.name)"
            } catch {
                self.statusText = "加载失败：\(error.localizedDescription)"
            }
            self.isBusy = false
        }
    }

    func deleteModel(_ file: ModelFile) {
        guard !isBusy else { return }
        if loadedModelName == file.name {
            statusText = "该模型正在使用，先在「模型管理」里加载别的模型再删"
            return
        }
        do {
            try FileManager.default.removeItem(at: file.url)
            refreshModels()
            statusText = "已删除：\(file.name)"
        } catch {
            statusText = "删除失败：\(error.localizedDescription)"
        }
    }

    func send(_ text: String) {
        guard let llamaContext, !isBusy else { return }
        let prompt = "<｜begin▁of▁sentence｜><｜User｜>\(text)<｜Assistant｜>"
        isBusy = true
        messageLog += "\n\n>>> \(text)\n"

        Task {
            await llamaContext.completion_init(text: prompt)
            while await !llamaContext.is_done {
                let piece = await llamaContext.completion_loop()
                self.messageLog += piece
            }
            await llamaContext.clear()
            self.isBusy = false
        }
    }

    func stop() {
        guard let llamaContext else { return }
        Task { await llamaContext.request_stop() }
    }

    func clearChat() {
        messageLog = ""
    }
}
