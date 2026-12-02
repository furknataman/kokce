import SwiftUI
import MessageUI

/// Sistemin e-posta yazma ekranı. Yalnızca `MFMailComposeViewController.canSendMail()`
/// doğruyken gösterilir; aksi hâlde çağıran `mailto:` bağlantısına düşer.
struct MailComposer: UIViewControllerRepresentable {

    let suggestion: WordSuggestion
    /// Kullanıcı iletiyi gönderdiğinde ya da taslağa kaydettiğinde `true`.
    let onFinish: (_ delivered: Bool) -> Void

    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let controller = MFMailComposeViewController()
        controller.mailComposeDelegate = context.coordinator
        controller.setToRecipients([WordSuggestion.recipient])
        controller.setSubject(suggestion.subject)
        controller.setMessageBody(suggestion.body, isHTML: false)
        return controller
    }

    func updateUIViewController(_ controller: MFMailComposeViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onFinish: onFinish) }

    /// MessageUI temsilciyi ana iş parçacığında çağırır ama protokolü henüz
    /// aktörle işaretlememiş; `@preconcurrency` bunu çalışma anında denetler.
    @MainActor
    final class Coordinator: NSObject, @preconcurrency MFMailComposeViewControllerDelegate {
        let onFinish: (Bool) -> Void

        init(onFinish: @escaping (Bool) -> Void) { self.onFinish = onFinish }

        func mailComposeController(_ controller: MFMailComposeViewController,
                                   didFinishWith result: MFMailComposeResult,
                                   error: Error?) {
            onFinish(result == .sent || result == .saved)
        }
    }
}
