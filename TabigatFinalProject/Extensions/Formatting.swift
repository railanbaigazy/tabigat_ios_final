import Foundation

extension Int {
    var groupedText: String {
        NumberFormatter.localizedString(
            from: NSNumber(value: self),
            number: .decimal
        )
    }

    var observationsText: String {
        self == 1 ? "1 observation" : "\(groupedText) observations"
    }
}

extension String {
    var strippingHTML: String {
        let withoutTags = replacingOccurrences(
            of: "<[^>]+>",
            with: "",
            options: .regularExpression
        )
        let entities = [
            "&amp;": "&", "&quot;": "\"", "&#39;": "'", "&nbsp;": " ",
            "&lt;": "<", "&gt;": ">",
        ]
        return
            entities
            .reduce(withoutTags) { text, entity in
                text.replacingOccurrences(of: entity.key, with: entity.value)
            }
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
