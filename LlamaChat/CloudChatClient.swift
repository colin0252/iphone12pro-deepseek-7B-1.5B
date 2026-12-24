import Foundation
import Combine

/// 「在线 API」模式：任何 OpenAI 兼容接口（DeepSeek / OpenAI / Kimi / 硅基流动 / 通义 / OpenRouter …）
/// 填 一个 baseURL + API Key + 模型名 就能聊（SSE 流式）。
@MainActor
final class CloudChatClient: ObservableObject {
    @Published var isBusy = false
    @Published var errorText: String? = nil

    private func cleanBase(_ base: String) -> String {
        var s = base.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.isEmpty { return "" }
        if !s.hasPrefix("http://") && !s.hasPrefix("https://") { s = "https://" + s }
        while s.hasSuffix("/") { s.removeLast() }
        if s.hasSuffix("/chat/completions") { s.removeLast("/chat/completions".count) }
        return s
    }

    private func chatURL(_ base: String) -> URL? {
        let b = cleanBase(base)
        if b.isEmpty { return nil }
        return URL(string: b + "/chat/completions")
    }

    /// GET {base}/models → 200 就算通
    func check(baseURL: String, apiKey: String) async -> Bool {
        let b = cleanBase(baseURL)
        guard let url = URL(string: b + "/models") else { errorText = "baseURL 不对"; return false }
        var req = URLRequest(url: url)
        req.timeoutInterval = 15
        if !apiKey.isEmpty { req.setValue("Bearer " + apiKey, forHTTPHeaderField: "Authorization") }
        do {
            let (_, resp) = try await URLSession.shared.data(for: req)
            let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
            if code == 200 { errorText = nil; return true }
            errorText = "HTTP \(code)  → 检查 API Key / baseURL"
            return false
        } catch {
            errorText = error.localizedDescription
            return false
        }
    }

    func send(baseURL: String, apiKey: String, model: String, prompt: String,
              onDelta: @escaping (String) -> Void) async {
        guard let url = chatURL(baseURL) else { errorText = "baseURL 不对"; return }
        if apiKey.isEmpty { errorText = "先填 API Key"; return }
        if model.trimmingCharacters(in: .whitespaces).isEmpty { errorText = "先填模型名"; return }

        isBusy = true
        errorText = nil
        defer { isBusy = false }

        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.timeoutInterval = 600
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("Bearer " + apiKey, forHTTPHeaderField: "Authorization")
        let payload: [String: Any] = [
            "model": model,
            "messages": [["role": "user", "content": prompt]],
            "stream": true,
            "temperature": 0.6,
        ]
        req.httpBody = try? JSONSerialization.data(withJSONObject: payload)

        do {
            let (bytes, resp) = try await URLSession.shared.bytes(for: req)
            guard let http = resp as? HTTPURLResponse else { errorText = "无响应"; return }
            guard http.statusCode == 200 else {
                errorText = "HTTP \(http.statusCode)（Key 错 / 模型名错 / 余额不足）"
                return
            }
            for try await line in bytes.lines {
                guard line.hasPrefix("data:") else { continue }
                let json = line.dropFirst(5).trimmingCharacters(in: .whitespaces)
                if json == "[DONE]" { break }
                guard let data = json.data(using: .utf8),
                      let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                      let choices = obj["choices"] as? [[String: Any]],
                      let delta = choices.first?["delta"] as? [String: Any] else { continue }
                if let c = delta["content"] as? String, !c.isEmpty { onDelta(c) }
                if let r = delta["reasoning_content"] as? String, !r.isEmpty { onDelta(r) }
            }
        } catch {
            errorText = error.localizedDescription
        }
    }
}
