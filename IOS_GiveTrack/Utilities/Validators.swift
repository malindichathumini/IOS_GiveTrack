import Foundation

struct Validators {

    static func isValidEmail(_ email: String) -> Bool {
        let regex = #"^[A-Z0-9a-z._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$"#
        return email.range(of: regex, options: .regularExpression) != nil
    }

    static func isValidPhone(_ phone: String) -> Bool {
        let digits = phone.filter { $0.isNumber }
        return digits.count >= 7 && digits.count <= 15
    }

    static func passwordStrength(_ password: String) -> PasswordStrength {
        var score = 0
        if password.count >= 8 { score += 1 }
        if password.count >= 12 { score += 1 }
        if password.range(of: "[A-Z]", options: .regularExpression) != nil { score += 1 }
        if password.range(of: "[0-9]", options: .regularExpression) != nil { score += 1 }
        if password.range(of: "[^A-Za-z0-9]", options: .regularExpression) != nil { score += 1 }

        switch score {
        case 0...1: return .weak
        case 2...3: return .fair
        case 4:     return .good
        default:    return .strong
        }
    }
}

enum PasswordStrength {
    case weak, fair, good, strong

    var label: String {
        switch self {
        case .weak:   return "WEAK — Use at least 8 characters"
        case .fair:   return "FAIR — Add uppercase letters"
        case .good:   return "GOOD — ADD SPECIAL CHARACTERS"
        case .strong: return "STRONG — Great password!"
        }
    }

    var filledBars: Int {
        switch self {
        case .weak:   return 1
        case .fair:   return 2
        case .good:   return 3
        case .strong: return 4
        }
    }
}
