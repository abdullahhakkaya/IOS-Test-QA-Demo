import SwiftUI

struct AddPostView: View {
    @State private var titleText = ""
    @State private var bodyText = ""
    @State private var errorMessage: String?
    @Environment(\.dismiss) var dismiss
    
    // YENİ: Dışarıdan gelen bir kapanış fonksiyonu
    var onSave: (_ title: String, _ body: String) -> Void
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                VStack(alignment: .leading) {
                    Text("Başlık").font(.headline)
                    TextField("Post başlığını girin", text: $titleText)
                        .textFieldStyle(.roundedBorder)
                        .accessibilityIdentifier("txt_title")
                }
                .padding(.horizontal)
                
                VStack(alignment: .leading) {
                    Text("İçerik").font(.headline)
                    TextField("Post içeriğini girin", text: $bodyText, axis: .vertical)
                        .lineLimit(3...6)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.gray.opacity(0.5)))
                        .accessibilityIdentifier("txt_body")
                }
                .padding(.horizontal)
                
                if let error = errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.footnote)
                        .accessibilityIdentifier("lbl_form_error")
                }
                
                Spacer()
                
                Button(action: submitPost) {
                    Text("Kaydet ve Kapat")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .accessibilityIdentifier("btn_submit")
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
            .navigationTitle("Yeni Post Ekle")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Vazgeç") { dismiss() }
                }
            }
        }
    }
    
    private func submitPost() {
        errorMessage = nil
        
        if titleText.trimmingCharacters(in: .whitespaces).isEmpty || bodyText.trimmingCharacters(in: .whitespaces).isEmpty {
            errorMessage = "Hata: Başlık ve İçerik alanları boş bırakılamaz!"
        } else {
            // YENİ: Veriyi dışarı aktar ve ekranı kapat
            onSave(titleText, bodyText)
            dismiss()
        }
    }
}
