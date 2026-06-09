import Foundation

enum JSONExporter {
    static func export(snapshot: LocationSnapshot, testScenario: String?) throws -> String {
        var meta = ExportMeta.current
        meta = ExportMeta(
            appVersion: meta.appVersion,
            iosVersion: meta.iosVersion,
            deviceModel: meta.deviceModel,
            updateChannel: snapshot.updateChannel,
            testScenario: testScenario
        )
        let envelope = ExportEnvelope(meta: meta, location: snapshot)
        return try encode(envelope)
    }

    static func exportHistory(_ snapshots: [LocationSnapshot], testScenario: String?) throws -> String {
        var meta = ExportMeta.current
        meta = ExportMeta(
            appVersion: meta.appVersion,
            iosVersion: meta.iosVersion,
            deviceModel: meta.deviceModel,
            updateChannel: "batch",
            testScenario: testScenario
        )
        let envelope = HistoryExportEnvelope(meta: meta, locations: snapshots)
        return try encode(envelope)
    }

    private static func encode<T: Encodable>(_ value: T) throws -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(value)
        guard let string = String(data: data, encoding: .utf8) else {
            throw ExportError.encodingFailed
        }
        return string
    }
}

enum ExportError: LocalizedError {
    case encodingFailed

    var errorDescription: String? {
        switch self {
        case .encodingFailed: return "JSON 编码失败"
        }
    }
}
