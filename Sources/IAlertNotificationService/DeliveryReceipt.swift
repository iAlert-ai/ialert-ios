import Foundation

/// Tells iAlert that a push reached this device, also while the app is closed. The unguessable
/// address came with the push and confirms only this delivery, so the extension needs no key.
enum DeliveryReceipt {
    /// iOS shows the notification only after the extension is done, so a slow network must not hold it back long.
    static let timeout: TimeInterval = 4

    static func request(for ialert: [String: Any]) -> URLRequest? {
        guard let text = ialert["receipt_url"] as? String, let url = URL(string: text), url.scheme == "https" else { return nil }

        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: timeout)
        request.httpMethod = "POST"
        request.httpBody = Data(#"{"event":"delivered"}"#.utf8)
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        return request
    }

    static func send(_ request: URLRequest?) async {
        guard let request else { return }
        _ = try? await URLSession.shared.data(for: request)
    }
}
