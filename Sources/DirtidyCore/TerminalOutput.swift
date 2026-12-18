/// Escapes control characters and backslashes in text supplied by the user or filesystem.
func escapeTerminalText(_ text: String) -> String {
    var output = ""
    for scalar in text.unicodeScalars {
        switch scalar.value {
        case 0x09:
            output += "\\t"
        case 0x0A:
            output += "\\n"
        case 0x0D:
            output += "\\r"
        case 0x5C:
            output += "\\\\"
        case 0x00 ... 0x1F, 0x7F ... 0x9F, 0x2028 ... 0x2029:
            output += "\\u{\(String(scalar.value, radix: 16, uppercase: true))}"
        default:
            output.unicodeScalars.append(scalar)
        }
    }
    return output
}
