import SwiftUI

struct QAPanelView: View {
    @Binding var isOfflineMode: Bool
    @Binding var isSlowNetwork: Bool // YENİ EKLENDİ
    @Binding var isPresented: Bool
    
    var body: some View {
        VStack(spacing: 20) {
            Text("🛠 QA Toolkit")
                .font(.title.bold())
            
            // 1. OFFLINE SIMÜLASYONU
            Toggle("Simüle Edilmiş Offline Mod", isOn: $isOfflineMode)
                .padding()
                .background(Color.red.opacity(0.1))
                .cornerRadius(8)
                .padding(.horizontal)
            
            Text("Not: Bu toggle açıkken 'Yenile' butonuna basılırsa,\nAPI'ye istek atmadan NetworkError.noConnection hatası fırlatılacak.")
                .font(.footnote)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            // YENİ: 2. YAVAŞ BAĞLANTI SIMÜLASYONU
            Toggle("Yavaş Bağlantı (5 sn Gecikme)", isOn: $isSlowNetwork)
                .padding()
                .background(Color.orange.opacity(0.1))
                .cornerRadius(8)
                .padding(.horizontal)
            
            Text("Not: Bu toggle açıkken API gerçekten çağrılır ama\n5 saniye bilerek geciktirilir. Loading state'ini test etmek için idealdir.")
                .font(.footnote)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Spacer()
            
            Button("Kapat") {
                isPresented = false
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(.top, 40)
    }
}

#Preview {
    QAPanelView(isOfflineMode: .constant(false), isSlowNetwork: .constant(false), isPresented: .constant(false))
}
