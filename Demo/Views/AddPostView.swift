import SwiftUI

struct AddPostView: View {
    @State private var titleText = ""
    @State private var bodyText = ""
    @State private var errorMessage: String?
    @Environment(\.dismiss) var dismiss
    
    var onSave: (_ title: String, _ body: String) -> Void
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) { // Kartlar arası genel boşluk
                
                if let error = errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.subheadline)
                        .padding(.horizontal)
                        .accessibilityIdentifier("lbl_form_error")
                }
                
                // BAŞLIK ALANI KARTI
                VStack(alignment: .leading, spacing: 8) {
                    Text("Başlık")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                        .textCase(.uppercase)
                    
                    TextField("Post başlığını girin", text: $titleText)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(Color(UIColor.tertiarySystemGroupedBackground))
                        .cornerRadius(10)
                        .accessibilityIdentifier("txt_title")
                }
                .padding(.horizontal)
                
                // İÇERİK ALANI KARTI
                VStack(alignment: .leading, spacing: 8) {
                    Text("İçerik")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                        .textCase(.uppercase)
                    
                    TextField("Post içeriğini girin", text: $bodyText, axis: .vertical)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(Color(UIColor.tertiarySystemGroupedBackground))
                        .cornerRadius(10)
                        .lineLimit(3...6)
                        .accessibilityIdentifier("txt_body")
                }
                .padding(.horizontal)
                
                Spacer()
                
                // KAYDET BUTONU
                Button(action: submitPost) {
                    Text("Kaydet ve Kapat")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .fontWeight(.semibold)
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
                .accessibilityIdentifier("btn_submit")
            }
            .padding(.top, 24)
            .navigationTitle("Yeni Post Ekle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Vazgeç") { dismiss() }
                        .foregroundColor(.secondary)
                }
            }
        }
    }
    
    private func submitPost() {
        errorMessage = nil
        
        if titleText.trimmingCharacters(in: .whitespaces).isEmpty || bodyText.trimmingCharacters(in: .whitespaces).isEmpty {
            errorMessage = "Hata: Başlık ve İçerik alanları boş bırakılamaz!"
        } else {
            onSave(titleText, bodyText)
            dismiss()
        }
    }
}
