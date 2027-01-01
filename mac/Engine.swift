import Foundation
import JavaScriptCore

struct Prediction {
    let label: String
    let scores: [String: Double]
    let accepted: Bool
    let closeCall: Bool
    let clues: [String]

    var needsReview: Bool { closeCall || !accepted }

    func category(strict: Bool) -> String? {
        closeCall || (strict && !accepted) ? nil : label
    }
}

final class Engine {
    private let context = JSContext()
    private var classifier: JSValue?
    private(set) var languages: [String: String] = [:]
    private(set) var locales: [String: [String]] = [:]
    private(set) var uiText: [String: [String: String]] = [:]

    func text(_ key: String, language: String) -> String {
        uiText[language]?[key] ?? uiText["en"]?[key] ?? key
    }

    private(set) var threshold: Double = 0
    private(set) var accuracy: Double = 0
    private(set) var coverage: Double = 0

    private var expandedModel: JSValue?
    var hasExpanded: Bool { expandedModel != nil }
    private(set) var expandedAccuracy: Double = 0
    private(set) var expandedCoverage: Double = 0
    private(set) var expandedThreshold: Double = 0

    init() {
        guard let js = context else { return }
        for name in ["model", "predict", "languages", "locales"] {
            guard let url = Bundle.main.url(forResource: name, withExtension: "js"),
                  let source = try? String(contentsOf: url, encoding: .utf8) else {
                NSLog("Missing or unreadable resource %@.js", name)
                return
            }
            js.evaluateScript(source, withSourceURL: url)
            if let exception = js.exception {
                NSLog("Failed to load %@.js: %@", name, exception.toString() ?? "unknown error")
                return
            }
        }
        languages = js.evaluateScript("GOOGLE_LANGUAGES")?.toDictionary() as? [String: String] ?? [:]
        locales = js.evaluateScript("LOCALES")?.toDictionary() as? [String: [String]] ?? [:]
        uiText = js.evaluateScript("typeof UI_TEXT === 'undefined' ? {} : UI_TEXT")?.toDictionary() as? [String: [String: String]] ?? [:]
        threshold = js.evaluateScript("MODEL.selection.threshold")?.toDouble() ?? 0
        accuracy = js.evaluateScript("MODEL.metrics.accuracy")?.toDouble() ?? 0
        coverage = js.evaluateScript("MODEL.selection.test.coverage")?.toDouble() ?? 0
        classifier = js.evaluateScript("predict")
        loadExpanded(in: js)
    }

    private func loadExpanded(in js: JSContext) {
        guard let url = Bundle.main.url(forResource: "expanded", withExtension: "js"),
              let source = try? String(contentsOf: url, encoding: .utf8) else { return }
        defer { js.exception = nil }
        js.evaluateScript(source, withSourceURL: url)
        guard js.exception == nil,
              let model = js.evaluateScript("EXPANDED"), model.isObject,
              let stats = js.evaluateScript("""
                  [EXPANDED.metrics.accuracy, EXPANDED.selection.test.coverage,
                   EXPANDED.selection.threshold]
                  """)?.toArray() as? [Double],
              stats.count == 3, stats.allSatisfy({ (0...1).contains($0) }),
              js.exception == nil else { return }
        expandedAccuracy = stats[0]
        expandedCoverage = stats[1]
        expandedThreshold = stats[2]
        expandedModel = model
    }

    func predict(_ text: String, expanded: Bool = false) -> Prediction? {
        var arguments: [Any] = [text]
        if expanded {
            guard let model = expandedModel else { return nil }
            arguments.append(model)
        }
        guard let value = classifier?.call(withArguments: arguments),
              !value.isNull, !value.isUndefined,
              let result = value.toDictionary(),
              let label = result["label"] as? String,
              let scores = result["scores"] as? [String: Double],
              let accepted = result["accepted"] as? Bool,
              let closeCall = result["closeCall"] as? Bool,
              let clues = result["clues"] as? [String] else { return nil }
        return Prediction(label: label, scores: scores, accepted: accepted, closeCall: closeCall, clues: clues)
    }
}
