import Foundation
import ManderleyDomain
import SwiftUI

enum ErrorText {
    static func message(for reason: EndReason) -> String {
        switch reason {
        case .closedByUser:
            String(localized: "You closed the connection.", bundle: .module)
        case .notEncrypted:
            String(localized: "The Mac did not encrypt the connection, so it was closed.", bundle: .module)
        case .loginRejected:
            String(localized: "The Mac rejected the user name or password.", bundle: .module)
        case .passwordMissing:
            String(localized: "There is no saved password for this Mac. Edit the Mac and enter it again.", bundle: .module)
        case .backgroundTimeout:
            String(localized: "The connection was closed because the app was in the background.", bundle: .module)
        case .failed(let detail):
            String(localized: "The connection failed. Check that Screen Sharing is on and that this app may use the local network. \(detail)", bundle: .module)
        }
    }

    static func message(for error: any Error) -> String {
        switch error {
        case PasswordRepositoryError.devicePasscodeNotSet:
            String(localized: "Set a passcode on this device first, so that the password can be protected.", bundle: .module)
        case PasswordRepositoryError.keychain(let status):
            String(localized: "The keychain returned error \(status).", bundle: .module)
        default:
            error.localizedDescription
        }
    }
}

extension View {
    func errorAlert(_ message: Binding<String?>) -> some View {
        alert(
            Text("Something Went Wrong", bundle: .module),
            isPresented: Binding(
                get: { message.wrappedValue != nil },
                set: { if !$0 { message.wrappedValue = nil } }
            )
        ) {
            Button { } label: { Text("OK", bundle: .module) }
        } message: {
            Text(verbatim: message.wrappedValue ?? "")
        }
    }
}
