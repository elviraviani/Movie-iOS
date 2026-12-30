import SwiftUI
import UIKit
import WebKit

struct YouTubePlayerSection: View {
    let video: MovieVideo
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            YouTubeWebView(videoKey: video.key)
                .aspectRatio(16 / 9, contentMode: .fit)
                .frame(maxWidth: .infinity)
                .background(MovieTheme.surfaceVariant)
                .clipShape(RoundedRectangle(cornerRadius: 14))

            HStack(spacing: 8) {
                Text(video.name)
                    .font(.caption)
                    .foregroundColor(MovieTheme.textSecondary)
                    .lineLimit(1)

                Spacer()

                if let watchURL = URL(string: "https://www.youtube.com/watch?v=\(video.key)") {
                    Button {
                        openURL(watchURL)
                    } label: {
                        Label("Open in YouTube", systemImage: "arrow.up.right.square")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(MovieTheme.primary)
                    }
                }
            }
        }
    }
}

struct YouTubeWebView: UIViewRepresentable {
    let videoKey: String

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.backgroundColor = UIColor(red: 32 / 255, green: 38 / 255, blue: 51 / 255, alpha: 1)
        webView.isOpaque = false
        webView.scrollView.isScrollEnabled = false
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-_"))
        let sanitizedKey = videoKey.addingPercentEncoding(withAllowedCharacters: allowed) ?? ""
        guard !sanitizedKey.isEmpty else { return }

        let embedURL = "https://www.youtube-nocookie.com/embed/\(sanitizedKey)?playsinline=1&rel=0"
        let html = """
        <!DOCTYPE html>
        <html>
        <head>
          <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
          <style>
            html, body { margin: 0; padding: 0; width: 100%; height: 100%; background-color: #202633; overflow: hidden; }
            iframe { position: absolute; top: 0; left: 0; width: 100%; height: 100%; border: 0; }
          </style>
        </head>
        <body>
          <iframe src="\(embedURL)"
                  allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
                  allowfullscreen>
          </iframe>
        </body>
        </html>
        """
        uiView.loadHTMLString(html, baseURL: URL(string: "https://www.youtube-nocookie.com"))
    }
}

struct TrailerUnavailableView: View {
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "video.slash")
                .foregroundColor(MovieTheme.textSecondary)
            Text("No YouTube trailer available for this movie.")
                .font(.subheadline)
                .foregroundColor(MovieTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .padding(.horizontal, 16)
        .background(MovieTheme.surfaceVariant)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
