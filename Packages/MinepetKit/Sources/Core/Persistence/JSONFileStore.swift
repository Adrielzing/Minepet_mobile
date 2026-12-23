import Foundation

public actor JSONFileStore<Value: Codable & Sendable> {
    private let fileURL: URL

    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    public func load() throws -> Value? {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return nil
        }
        return try JSONDecoder().decode(Value.self, from: Data(contentsOf: fileURL))
    }

    public func save(_ value: Value) throws {
        try write(value)
    }

    public func update(default defaultValue: Value, _ transform: @Sendable (inout Value) -> Void) throws {
        var value = try load() ?? defaultValue
        transform(&value)
        try write(value)
    }

    private func write(_ value: Value) throws {
        try FileManager.default.createDirectory(
            at: fileURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try JSONEncoder().encode(value).write(to: fileURL, options: .atomic)
    }
}
