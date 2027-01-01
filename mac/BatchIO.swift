import Foundation

enum BatchIO {
    private static let maxBytes = 8 * 1024 * 1024
    enum Problem: LocalizedError {
        case format, size, encoding, header, malformed(Int), empty, count, columns
        var errorDescription: String? { message { $0 } }

        func message(_ translate: (String) -> String) -> String {
            switch self {
            case .format: return translate("Choose a local CSV or TXT file.")
            case .size: return translate("The file exceeds 8 MiB. Split it into smaller files.")
            case .encoding: return translate("Save the file as UTF-8 text without null characters.")
            case .header: return translate("Use a comma-separated CSV with exactly one title column.")
            case .malformed(let row):
                return translate("Check the quotes and column count in CSV record %d.").replacingOccurrences(of: "%d", with: String(row))
            case .empty: return translate("The file contains no nonempty headlines.")
            case .count: return translate("Import up to 10,000 headlines at a time.")
            case .columns: return translate("The CSV exceeds 1,024 columns.")
            }
        }
    }

    static func read(_ url: URL) throws -> [String] {
        let ext = url.pathExtension.lowercased()
        guard url.isFileURL, ["csv", "txt"].contains(ext) else { throw Problem.format }
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        guard try url.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true else {
            throw Problem.format
        }
        let file = try FileHandle(forReadingFrom: url)
        defer { try? file.close() }
        var data = Data()
        while let chunk = try file.read(upToCount: 65536), !chunk.isEmpty {
            guard data.count + chunk.count <= maxBytes else { throw Problem.size }
            data.append(chunk)
        }
        guard let text = String(data: data, encoding: .utf8) else { throw Problem.encoding }
        return try parse(text, csv: ext == "csv")
    }

    static func parse(_ text: String, csv: Bool) throws -> [String] {
        guard text.utf8.count <= maxBytes else { throw Problem.size }
        guard !text.utf8.contains(0) else { throw Problem.encoding }
        let input = text.utf8.starts(with: [239, 187, 191]) ? String(text.dropFirst()) : text
        var titles = [String]()
        func append(_ field: String) throws {
            let title = field.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !title.isEmpty else { return }
            guard titles.count < 10_000 else { throw Problem.count }
            titles.append(title)
        }

        if csv {
            try parseCSV(input, consume: append)
        } else {
            var start = input.startIndex
            for index in input.indices where input[index].isNewline {
                if start != index { try append(String(input[start..<index])) }
                start = input.index(after: index)
            }
            if start != input.endIndex { try append(String(input[start...])) }
        }
        guard !titles.isEmpty else { throw Problem.empty }
        return titles
    }

    // CSV separators are ASCII. Reading bytes avoids splitting graphemes at quoted newlines.
    private static func parseCSV(_ text: String, consume: (String) throws -> Void) throws {
        let bytes = Array(text.utf8)
        var index = 0, record = 0, width = 0, column = 0
        while index < bytes.count {
            record += 1
            var fields = [String]()
            let start = index
            while true {
                guard fields.count < 1024 else { throw Problem.columns }
                var field = [UInt8]()
                if index < bytes.count, bytes[index] == 34 {
                    index += 1
                    while true {
                        guard index < bytes.count else { throw Problem.malformed(record) }
                        let byte = bytes[index]
                        index += 1
                        if byte == 34 {
                            guard index < bytes.count, bytes[index] == 34 else { break }
                            index += 1
                        }
                        field.append(byte)
                    }
                } else {
                    while index < bytes.count, ![44, 13, 10].contains(bytes[index]) {
                        guard bytes[index] != 34 else { throw Problem.malformed(record) }
                        field.append(bytes[index])
                        index += 1
                    }
                }
                fields.append(String(decoding: field, as: UTF8.self))
                guard index < bytes.count, bytes[index] == 44 else { break }
                index += 1
            }
            let blank = start == index
            if index < bytes.count {
                guard bytes[index] == 13 || bytes[index] == 10 else { throw Problem.malformed(record) }
                index += 1
                if bytes[index - 1] == 13, index < bytes.count, bytes[index] == 10 { index += 1 }
            }
            if blank { continue }
            if width == 0 {
                let matches = fields.indices.filter {
                    fields[$0].trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == "title"
                }
                guard matches.count == 1 else { throw Problem.header }
                width = fields.count
                column = matches[0]
            } else {
                guard fields.count == width else { throw Problem.malformed(record) }
                try consume(fields[column])
            }
        }
    }

    static func encode(_ rows: [[String]]) -> Data {
        func quote(_ field: String) -> String {
            let normalized = field.precomposedStringWithCompatibilityMapping
            let first = normalized.unicodeScalars.first {
                !$0.properties.isWhitespace && !CharacterSet.controlCharacters.contains($0)
            }
            let dangerous = first.map { "=+-@".unicodeScalars.contains($0) } ?? false
            let prefix = dangerous || [9, 10, 13].contains(field.utf8.first ?? 0) ? "'" : ""
            return "\"" + prefix + field.replacingOccurrences(of: "\"", with: "\"\"") + "\""
        }
        var data = Data()
        for row in rows {
            data.append(contentsOf: (row.map(quote).joined(separator: ",") + "\r\n").utf8)
        }
        return data
    }
}
