import SwiftUI
import SafariServices

struct DecisionsWebView: View {
    let url: String
    var onBack: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            IrishNavBar(title: "Visa Decisions", onBack: onBack)
            if let u = URL(string: url) {
                SafariEmbedView(url: u)
            } else {
                Spacer()
                Text("Invalid URL").foregroundColor(.statusRed)
                Spacer()
            }
        }
    }
}

struct SafariEmbedView: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> SFSafariViewController { SFSafariViewController(url: url) }
    func updateUIViewController(_ vc: SFSafariViewController, context: Context) {}
}
