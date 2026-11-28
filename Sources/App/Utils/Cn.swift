import Foundation

/// Joins optional CSS class strings while collapsing redundant whitespace and omitting empty entries.
public func cn(_ classes: String?...) -> String {
    cn(classes)
}

/// Joins an array of optional CSS class strings into a normalized class attribute string.
public func cn(_ classes: [String?]) -> String {
    classes
        .compactMap { $0 }
        .flatMap { $0.split(whereSeparator: \.isWhitespace).map(String.init) }
        .filter { !$0.isEmpty }
        .joined(separator: " ")
}
