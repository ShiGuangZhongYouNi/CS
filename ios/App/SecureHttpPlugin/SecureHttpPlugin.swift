import Foundation
import Capacitor

/// Native HTTP bridge for CeruMusic on iOS.
/// Mirrors the Android SecureHttp plugin so source plugins can fetch remote
/// JSON/audio without WKWebView CORS restrictions.
@objc(SecureHttpPlugin)
public class SecureHttpPlugin: CAPPlugin, @unchecked Sendable {

    @objc public func request(_ call: CAPPluginCall) {
        guard let urlString = call.getString("url"),
              let url = URL(string: urlString),
              let scheme = url.scheme?.lowercased(),
              scheme == "http" || scheme == "https" else {
            call.reject("Invalid HTTP(S) URL")
            return
        }

        let method = (call.getString("method") ?? "GET").uppercased()
        let headers = call.getObject("headers") as? [String: String] ?? [:]
        let body = call.getString("body")
        let timeoutMs = max(1000, min(60000, call.getInt("timeoutMs") ?? 30000))
        let asBase64 = call.getString("responseType") == "arraybuffer"

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.timeoutInterval = Double(timeoutMs) / 1000.0
        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }
        if let body = body, method != "GET", method != "HEAD" {
            request.httpBody = body.data(using: .utf8)
        }

        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                call.reject(error.localizedDescription)
                return
            }
            guard let http = response as? HTTPURLResponse else {
                call.reject("Invalid HTTP response")
                return
            }
            var responseHeaders: [String: String] = [:]
            for (key, value) in http.allHeaderFields {
                if let name = key as? String, let val = value as? String {
                    responseHeaders[name.lowercased()] = val
                }
            }
            let payload = data ?? Data()
            let bodyString: String
            if asBase64 {
                bodyString = payload.base64EncodedString()
            } else {
                let contentType = responseHeaders["content-type"] ?? ""
                let charset = contentType.range(of: "charset=", options: .caseInsensitive)
                    .flatMap { String(contentType[$0.upperBound...].split(separator: ";").first ?? "")
                        .trimmingCharacters(in: CharacterSet(charactersIn: " \"'")) }
                var encoding = String.Encoding.utf8
                if let charset = charset {
                    let cfEncoding = CFStringConvertIANACharSetNameToEncoding(charset as CFString)
                    if cfEncoding != kCFStringEncodingInvalidId {
                        let nsEncoding = CFStringConvertEncodingToNSStringEncoding(cfEncoding)
                        encoding = String.Encoding(rawValue: nsEncoding)
                    }
                }
                bodyString = String(data: payload, encoding: encoding)
                    ?? String(decoding: payload, as: UTF8.self)
            }
            call.resolve([
                "status": http.statusCode,
                "headers": responseHeaders,
                "body": bodyString,
                "url": http.url?.absoluteString ?? urlString
            ])
        }
        task.resume()
    }
}
