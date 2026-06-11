import Foundation

/// Task priority, stored as a `String` raw value (per the entity spec) but modeled
/// as an enum for type-safety in the UI (badge color + segmented picker).
nonisolated enum TaskPriority: String, CaseIterable, Identifiable, Codable, Sendable {
    case low
    case medium
    case high

    var id: String { rawValue }

    /// Human-readable label used in the UI.
    var title: String {
        switch self {
        case .low: return "Low"
        case .medium: return "Medium"
        case .high: return "High"
        }
    }

    /// Lower rank sorts first (high priority on top).
    var sortRank: Int {
        switch self {
        case .high: return 0
        case .medium: return 1
        case .low: return 2
        }
    }

    /// Case-insensitive decoding so the layer accepts API payloads that use
    /// capitalized values (e.g. "High"/"Medium"/"Low"), matching a real backend.
    /// Encoding keeps the lowercase raw value.
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let raw = try container.decode(String.self)
        guard let value = TaskPriority(rawValue: raw.lowercased()) else {
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Unknown priority value: \(raw)"
            )
        }
        self = value
    }
}
