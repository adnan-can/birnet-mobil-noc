import SwiftUI
import WebKit

struct NOCWebView: UIViewRepresentable {
    let urlString: String
    func makeUIView(context: Context) -> WKWebView {
        let cfg = WKWebViewConfiguration()
        cfg.websiteDataStore = .default() // Kalıcı çerez ve localStorage (siyah ekran / oturum kaybı yok!)
        cfg.allowsInlineMediaPlayback = true
        let wv = WKWebView(frame: .zero, configuration: cfg)
        wv.allowsBackForwardNavigationGestures = true
        wv.isOpaque = false
        wv.backgroundColor = UIColor(red: 0.04, green: 0.06, blue: 0.12, alpha: 1.0)
        return wv
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {
        guard let url = URL(string: urlString) else { return }
        if uiView.url?.absoluteString != url.absoluteString {
            uiView.load(URLRequest(url: url))
        }
    }
}

struct ContentView: View {
    @AppStorage("birnet_server_url") private var serverUrl: String = ""
    @State private var draftUrl: String = "http://192.168.1.50:8000"
    @State private var showSetup: Bool = false

    var body: some View {
        ZStack {
            if serverUrl.isEmpty || showSetup {
                VStack(spacing: 16) {
                    Text("BirNet Kurumsal NOC")
                        .font(.title2).bold().foregroundColor(.white)
                    Text("Sunucu PC LAN IP, Tailscale IP veya alan adını girin:")
                        .font(.caption).foregroundColor(.gray)
                    TextField("http://192.168.1.50:8000", text: $draftUrl)
                        .textFieldStyle(.roundedBorder)
                        .autocapitalization(.none)
                        .keyboardType(.URL)
                        .padding(.horizontal)
                    Button("Sunucuya Bağlan") {
                        var u = draftUrl.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !u.hasPrefix("http://") && !u.hasPrefix("https://") { u = "http://" + u }
                        serverUrl = u
                        showSetup = false
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(red: 0.04, green: 0.06, blue: 0.12))
            } else {
                NOCWebView(urlString: serverUrl)
                    .ignoresSafeArea(edges: .bottom)
                    .overlay(alignment: .topTrailing) {
                        Button("⚙ IP") { draftUrl = serverUrl; showSetup = true }
                            .font(.caption2).padding(6)
                            .background(.ultraThinMaterial).cornerRadius(8).padding(8)
                    }
            }
        }
    }
}
