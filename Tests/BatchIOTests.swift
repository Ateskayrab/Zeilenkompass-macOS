import Foundation

@main
struct BatchIOTests {
    static func reject(_ action: () throws -> [String]) {
        do { _ = try action(); fatalError("Invalid input accepted") }
        catch { precondition(!error.localizedDescription.isEmpty) }
    }

    static func main() throws {
        func check(_ input: String, csv: Bool = true, _ expected: [String]) throws {
            let actual = try BatchIO.parse(input, csv: csv)
            precondition(actual == expected, "Unexpected titles: \(actual)")
        }
        try check("\u{feff} Grüß Gott \r\n\n   \r Fußball, Berlin\n", csv: false, ["Grüß Gott", "Fußball, Berlin"])
        try check("\u{feff}id,\"Title\",n\r\n1,\"München, \"\"Sieg\"\"\",\r\n2,\"Zwei\nZeilen\",3\n3,,4", ["München, \"Sieg\"", "Zwei\nZeilen"])
        try check("\ntitle\rA\r\n\nB", ["A", "B"])
        for bad in ["", "  ", "title\n", "a,b\na,b", "title,TITLE\na,b", "title\n\"a", "title\nx\"",
                    "title\n\"a\"x", "title,a\nx", "title\nx,y", "title\n\0", "title\n\"\"",
                    String(repeating: ",", count: 1024) + "title"] {
            reject { try BatchIO.parse(bad, csv: true) }
        }
        for bad in [" \r\n ", String(repeating: "a\n", count: 10001), String(repeating: "a", count: 8388609)] {
            reject { try BatchIO.parse(bad, csv: false) }
        }
        let unsafe = ["=x", "  +1", "-2", "@a", "\ttext", "\rtest", "\ntext", "＝1", "\u{feff}=x"]
        let safe = ["München, \"Sieg\"", "Zwei\r\nZeilen"]
        let data = BatchIO.encode([["title"]] + (unsafe + safe).map { [$0] })
        let csv = String(decoding: data, as: UTF8.self)
        precondition(csv.hasPrefix("\"title\"\r\n\"'=x\"\r\n"))
        try check(csv, unsafe.map { "'" + $0 } + safe)
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: folder) }
        for (name, value) in [("test.CSV","title\nWien"), ("test.txt","Wien")] {
            let file = folder.appendingPathComponent(name)
            try Data(value.utf8).write(to: file)
            let titles = try BatchIO.read(file)
            precondition(titles == ["Wien"])
            try Data([0xFF]).write(to: file)
            reject { try BatchIO.read(file) }
        }
        reject { try BatchIO.read(folder.appendingPathComponent("bad.pdf")) }
        print("BatchIO CSV, TXT, export and rejection tests passed")
    }
}
