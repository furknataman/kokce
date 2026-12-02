import SwiftUI
import MessageUI
import UIKit

/// "Kelime öner" sayfası: bir kelime, isteğe bağlı bir not ve tek büyük
/// düğme. Düğme sistemin e-posta ekranını açar; e-posta hesabı kurulu
/// değilse `mailto:` bağlantısıyla varsayılan e-posta uygulamasına geçer.
/// Uygulama hiçbir şey göndermez ya da saklamaz.
struct SuggestWordSheet: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    @State private var word: String
    @State private var note = ""
    @State private var composing: WordSuggestion?
    @State private var showsNoMailAlert = false
    @FocusState private var wordFocused: Bool

    /// Boş açılınca klavye kelime alanında hazır gelir. Anlık görüntü testi
    /// klavyesiz render etmek için kapatır.
    private let focusesOnAppear: Bool

    init(word: String = "", focusesOnAppear: Bool = true) {
        _word = State(initialValue: word.trimmingCharacters(in: .whitespacesAndNewlines))
        self.focusesOnAppear = focusesOnAppear
    }

    private var suggestion: WordSuggestion? { WordSuggestion(word: word, note: note) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("suggest.word.prompt", text: $word)
                        .font(.kokenWord(.title2))
                        .foregroundStyle(Theme.ink)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.next)
                        .focused($wordFocused)
                } header: {
                    Text("suggest.word")
                } footer: {
                    Text("suggest.intro")
                }
                .listRowBackground(Theme.parchmentDeep)

                Section {
                    TextField("suggest.note.prompt", text: $note, axis: .vertical)
                        .lineLimit(3...6)
                } header: {
                    Text("suggest.note")
                } footer: {
                    Text("suggest.privacy")
                }
                .listRowBackground(Theme.parchmentDeep)
            }
            .scrollContentBackground(.hidden)
            .kokenBackground()
            .safeAreaInset(edge: .bottom) { sendButton }
            .navigationTitle("suggest.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("suggest.cancel") { dismiss() }
                }
            }
            .tint(Theme.accent)
        }
        .onAppear {
            if focusesOnAppear && word.isEmpty { wordFocused = true }
        }
        .sheet(item: $composing) { suggestion in
            MailComposer(suggestion: suggestion) { delivered in
                composing = nil
                if delivered { dismiss() }
            }
            .ignoresSafeArea()
        }
        .alert("suggest.noMail.title", isPresented: $showsNoMailAlert) {
            Button("suggest.noMail.copy") { UIPasteboard.general.string = WordSuggestion.recipient }
            Button("suggest.noMail.ok", role: .cancel) {}
        } message: {
            Text(String(format: String(localized: "suggest.noMail.message"), WordSuggestion.recipient))
        }
    }

    /// Başparmağın ulaştığı yerde, tam genişlikte tek düğme. Kelime boşken
    /// soluk ve basılamaz.
    private var sendButton: some View {
        Button(action: send) {
            Label("suggest.send", systemImage: Symbols.suggestSend)
                .font(.headline)
                .frame(maxWidth: .infinity, minHeight: 32)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        .disabled(suggestion == nil)
        .padding(.horizontal, Theme.screenPadding)
        .padding(.vertical, 12)
        .background(Theme.parchment)
    }

    private func send() {
        guard let suggestion else { return }
        if MFMailComposeViewController.canSendMail() {
            composing = suggestion
        } else if let url = suggestion.mailtoURL {
            openURL(url) { accepted in
                if accepted { dismiss() } else { showsNoMailAlert = true }
            }
        } else {
            showsNoMailAlert = true
        }
    }
}

extension WordSuggestion: Identifiable {
    var id: String { word + "\u{1F}" + note }
}
