import Foundation
import UserNotifications

enum AvisoDeFim {
    private static let identificador = "velaAcabou"

    static func pedirPermissao() {
        Task {
            _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
        }
    }

    static func agendar(daquiA segundos: TimeInterval) {
        guard segundos >= 1 else { return }
        let conteudo = UNMutableNotificationContent()
        conteudo.title = "A vela acabou"
        conteudo.body = "Sua vela terminou de queimar. Abra o teatro para acender uma nova."
        conteudo.sound = .default
        let gatilho = UNTimeIntervalNotificationTrigger(timeInterval: segundos, repeats: false)
        let pedido = UNNotificationRequest(identifier: identificador, content: conteudo, trigger: gatilho)
        Task {
            try? await UNUserNotificationCenter.current().add(pedido)
        }
    }

    static func cancelar() {
        let central = UNUserNotificationCenter.current()
        central.removePendingNotificationRequests(withIdentifiers: [identificador])
        central.removeDeliveredNotifications(withIdentifiers: [identificador])
    }
}
