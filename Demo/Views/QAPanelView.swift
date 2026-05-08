import SwiftUI

struct QAPanelView: View {
    @Binding var isOfflineMode: Bool
    @Binding var isSlowNetwork: Bool
    @Binding var isPresented: Bool
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    
                    // 1. OFFLINE KARTI
                    VStack(alignment: .leading, spacing: 12) {
                        Toggle("Simüle Edilmiş Offline Mod", isOn: $isOfflineMode)
                            .tint(.red)
                        
                        Text("Not: Bu toggle açıkken 'Yenile' butonuna basılırsa,\nAPI'ye istek atmadan NetworkError.noConnection hatası fırlatılacak.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(16)
                    .background(Color.red.opacity(0.05))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.red.opacity(0.2), lineWidth: 1)
                    )
                    
                    // 2. YAVAŞ AĞ KARTI
                    VStack(alignment: .leading, spacing: 12) {
                        Toggle("Yavaş Bağlantı (5 sn Gecikme)", isOn: $isSlowNetwork)
                            .tint(.orange)
                        
                        Text("Not: Bu toggle açıkken API gerçekten çağrılır ama\n5 saniye bilerek geciktirilir. Loading state'ini test etmek için idealdir.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(16)
                    .background(Color.orange.opacity(0.05))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.orange.opacity(0.2), lineWidth: 1)
                    )
                    .padding(.bottom, 20)
                }
                .padding(.horizontal)
                .padding(.top, 8)
            }
            .navigationTitle("QA Toolkit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 8) {
                        Image(systemName: "wrench.and.screwdriver.fill")
                            .foregroundColor(.secondary)
                        Text("QA Toolkit")
                            .fontWeight(.semibold)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        isPresented = false
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .symbolRenderingMode(.hierarchical)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
    }
}

#Preview {
    QAPanelView(isOfflineMode: .constant(false), isSlowNetwork: .constant(false), isPresented: .constant(false))
}
