//
//  OCRParser.swift
//  Whisp
//
//  Created by Rashid Iqbal on 7/15/25.
//
import Foundation
import Vision
import UIKit

struct OCRParser {
    // Main entry: returns [itemName] and detected store name
    static func parseReceiptImages(_ images: [UIImage], completion: @escaping ([String], String?) -> Void) {
        var allLines: [String] = []
        let dispatchGroup = DispatchGroup()
        for image in images {
            dispatchGroup.enter()
            recognizeText(image: image) { recognizedLines in
                allLines.append(contentsOf: recognizedLines)
                dispatchGroup.leave()
            }
        }
        dispatchGroup.notify(queue: .main) {
            let detectedStore = detectStoreName(from: allLines) ?? ""
            var items: [String]
            if detectedStore.localizedCaseInsensitiveContains("trader joe") {
                items = parseTraderJoesItems(allLines)
            } else {
                items = fallbackParseItems(allLines)
            }
            print("DEBUG: Parsed items: \(items)")
            print("DEBUG: Detected store name: \(detectedStore)")
            completion(items, detectedStore)
        }
    }

    // OCR for a single image → lines of text
    private static func recognizeText(image: UIImage, completion: @escaping ([String]) -> Void) {
        guard let cgImage = image.cgImage else {
            completion([])
            return
        }
        let requestHandler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        let request = VNRecognizeTextRequest { (request, error) in
            let texts = request.results as? [VNRecognizedTextObservation] ?? []
            let lines = texts.compactMap { $0.topCandidates(1).first?.string }
            completion(lines)
        }
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true

        DispatchQueue.global(qos: .userInitiated).async {
            try? requestHandler.perform([request])
        }
    }

    // 1. Strict Trader Joe's parser: only items between SALE TRANSACTION and Items in Transaction/Items:
    static func parseTraderJoesItems(_ lines: [String]) -> [String] {
        let startKeywords = ["sale transaction"]
        let endKeywords = ["items in transaction", "items:"]

        var capture = false
        var items: [String] = []

        for line in lines {
            let lower = line.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
            if startKeywords.contains(where: { lower.contains($0) }) {
                capture = true
                continue
            }
            if capture && endKeywords.contains(where: { lower.contains($0) }) {
                break
            }
            if capture {
                // skip lines that look like prices or junk
                if lower.range(of: #"^\$?\d+\.\d{2}$"#, options: .regularExpression) != nil { continue }
                if lower.isEmpty { continue }
                if lower.contains("visa") { continue }
                if lower.count < 3 { continue }
                items.append(line.trimmingCharacters(in: .whitespaces))
            }
        }
        print("DEBUG: Parsed TJ items: \(items)")
        return items
    }

    // 2. Basic fallback for other stores (just demo)
    static func fallbackParseItems(_ lines: [String]) -> [String] {
        return lines.filter {
            let line = $0.trimmingCharacters(in: .whitespaces)
            return line.rangeOfCharacter(from: .letters) != nil
                && line.count > 3
                && !line.lowercased().contains("subtotal")
                && !line.lowercased().contains("total")
                && !line.lowercased().contains("tax")
                && !line.lowercased().contains("visa")
                && !line.lowercased().contains("change")
                && !line.lowercased().contains("balance")
                && !line.lowercased().contains("thank")
                && !line.lowercased().contains("approved")
                && !line.lowercased().contains("lane")
                && !line.lowercased().contains("please")
                && !line.lowercased().contains("chip read")
                && !line.lowercased().contains("store")
                && !line.lowercased().contains("cashier")
                && !line.lowercased().contains("member")
                && !line.lowercased().contains("aid:")
                && !line.lowercased().contains("app#")
                && !line.lowercased().contains("seq#")
        }
    }

    // 3. Store name detector (first 6 lines, fallback to known keywords)
    static func detectStoreName(from lines: [String]) -> String? {
        for line in lines.prefix(6) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed == trimmed.uppercased(),
               trimmed.count > 5,
               trimmed.rangeOfCharacter(from: .letters) != nil {
                return trimmed
            }
        }
        let knownStores = ["trader joe", "safeway", "costco", "whole foods", "aldi", "walmart", "target"]
        for line in lines.prefix(10) {
            let lower = line.lowercased()
            for store in knownStores {
                if lower.contains(store) {
                    return line.trimmingCharacters(in: .whitespaces)
                }
            }
        }
        return nil
    }
}
