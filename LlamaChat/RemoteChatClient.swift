import Foundation
import Combine

/// 调 Windows 上的 llama-server（OpenAI 兼容接口 /v1/chat/completions，SSE 流式）
@MainActor
final class RemoteChatClient: ObservableObject {
    @Published var isBusy = false
    @Published var connected: Bool? = nil
    @Published var errorText: String? = nil

    private func endpoint(_ server: String, _ path: String) -> URL? {
        var s = server.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.isEmpty { return nil }
        if !s.hasPrefix("http://") && !s.hasPrefix("https://") { s = "http://" + s }
        if s.hasSuffix("/") { s.removeLast() }
        return URL(string: s + path)
    }

    func checkHealth(server: String) async -> Bool {
        guard let url = endpoint(server, "/health") else { return false }
        var req = URLRequest(url: url)
        req.timeoutInterval = 5
        do {
            let (_, resp) = try await URLSession.shared.data(for: req)
            let ok = (resp as? HTTPURLResponse)?.statusCode == 200
            connected = ok
            return ok
        } catch {
            connected = false
            return false
        }
    }

    func send(server: String, prompt: String, onDelta: @escaping (String) -> Void) async {
        guard let url = endpoint(server, "/v1/chat/completions") else {
            errorText = "服务器地址不对"
            return
        }
        isBusy = true
        errorText = nil
        defer { isBusy = false }

        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.timeoutInterval = 600
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let payload: [String: Any] = [
            "messages": [["role": "user", "content": prompt]],
            "stream": true,
            "temperature": 0.6,
            "n_predict": 1024,
        ]
        req.httpBody = try? JSONSerialization.data(withJSONObject: payload)

        do {
            let (bytes, resp) = try await URLSession.shared.bytes(for: req)
            guard let http = resp as? HTTPURLResponse else { errorText = "无响应"; return }
            guard http.statusCode == 200 else {
                errorText = "HTTP \(http.statusCode)（服务器没启动 or 端口不对）"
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
