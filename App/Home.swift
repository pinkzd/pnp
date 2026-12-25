import SwiftUI
import WidgetKit

@main struct Home: App {
    var body: some Scene { WindowGroup { Setup() } }
}

struct Setup: View {
    @State private var email = ""
    @State private var password = ""
    @State private var connected = Vault.read("session") != nil
    @State private var busy = false
    @State private var message = ""
    var body: some View {
        NavigationStack {
            Form {
                if connected {
                    Section("Conta conectada") {
                        Text("Na Tela de Início, adicione Meu Amor, Ritinha e Recados & Lembretes em Pink & Punk. Use os botões com o iPhone desbloqueado.")
                        Button("Atualizar widgets") { WidgetCenter.shared.reloadAllTimelines() }
                        Button("Desconectar deste iPhone",role:.destructive) {
                            do {
                                try Vault.save("session",nil)
                                connected = false
                                message = ""
                                WidgetCenter.shared.reloadAllTimelines()
                            } catch { message = "Não consegui remover a sessão." }
                        }
                    }
                } else {
                    Section("Acesso aos widgets") {
                        TextField("E-mail",text:$email).keyboardType(.emailAddress).textInputAutocapitalization(.never).autocorrectionDisabled()
                        SecureField("Senha",text:$password).textContentType(.password)
                        Button("Conectar") {
                            busy = true
                            Task {
                                defer { password = ""; busy = false }
                                do {
                                    let s = try await API.login("password",["email":email.trimmingCharacters(in:.whitespacesAndNewlines),"password":password])
                                    guard let token = s["access"] as? String else { throw Issue.login }
                                    _ = try await API.rpc(token,"state")
                                    connected = true
                                    message = ""
                                    WidgetCenter.shared.reloadAllTimelines()
                                } catch {
                                    try? Vault.save("session",nil)
                                    message = "Confira a conta, a conexão e o acesso ao Keychain."
                                }
                            }
                        }.disabled(busy || password.isEmpty || email.isEmpty)
                    }
                }
                if !message.isEmpty { Text(message) }
            }.navigationTitle("Pink & Punk").tint(.pink)
        }
    }
}
