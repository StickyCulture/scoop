import SwiftUI

extension Encodable {
    func prettyPrintedJSON() -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(self),
              let output = String(data: data, encoding: .utf8) else {
            return "Error: Unable to encode JSON"
        }
        return output
    }
}

struct JSONView: View {
    let dictionary: Any

    var body: some View {
        ScrollView {
            JSONNodeView(value: dictionary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

private struct JSONNodeView: View {
    let value: Any

    var body: some View {
        switch JSONValue(value) {
            case .object(let pairs):
                if pairs.isEmpty {
                    placeholder("(empty)")
                } else {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(pairs, id: \.key) { pair in
                            VStack(alignment: .leading, spacing: 2) {
                                Text(pair.key)
                                    .font(.system(size: 12))
                                    .foregroundStyle(.secondary)
                                child(pair.value)
                            }
                        }
                    }
                }
            case .array(let items):
                if items.isEmpty {
                    placeholder("(empty)")
                } else {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                            HStack(alignment: .top, spacing: 6) {
                                Text("•")
                                    .foregroundStyle(.secondary)
                                child(item)
                            }
                        }
                    }
                }
            case .scalar(let text):
                Text(text)
                    .font(.system(size: 14, design: .monospaced))
                    .textSelection(.enabled)
        }
    }

    @ViewBuilder
    private func child(_ value: Any) -> some View {
        switch JSONValue(value) {
            case .scalar:
                JSONNodeView(value: value)
            default:
                JSONNodeView(value: value)
                    .padding(.leading, 12)
        }
    }

    private func placeholder(_ text: String) -> some View {
        Text(text)
            .font(.caption)
            .foregroundStyle(.tertiary)
    }
}

private enum JSONValue {
    case object([(key: String, value: Any)])
    case array([Any])
    case scalar(String)

    init(_ value: Any) {
        if let dict = value as? [String: Any] {
            self = .object(dict.keys.sorted().map { (key: $0, value: dict[$0] ?? NSNull()) })
        } else if let array = value as? [Any] {
            self = .array(array)
        } else {
            self = .scalar(JSONValue.scalarString(value))
        }
    }

    private static func scalarString(_ value: Any) -> String {
        if value is NSNull { return "—" }
        if let number = value as? NSNumber {
            if CFGetTypeID(number) == CFBooleanGetTypeID() {
                return number.boolValue ? "true" : "false"
            }
            return number.stringValue
        }
        if let bool = value as? Bool { return bool ? "true" : "false" }
        if let string = value as? String { return string }
        return "\(value)"
    }
}
