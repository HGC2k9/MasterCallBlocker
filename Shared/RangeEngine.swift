import Foundation

struct PhoneRange: Equatable, Comparable {
    var lower: Int64
    var upper: Int64

    var count: Int64 {
        upper - lower + 1
    }

    static func < (lhs: PhoneRange, rhs: PhoneRange) -> Bool {
        if lhs.lower != rhs.lower { return lhs.lower < rhs.lower }
        return lhs.upper < rhs.upper
    }
}

enum RangeEngine {
    static func expandToRanges(e164Pattern: String, maxRangesPerPattern: Int = 10_000) -> [PhoneRange] {
        guard !e164Pattern.isEmpty else { return [] }
        let chars = Array(e164Pattern)

        var trailingX = 0
        for ch in chars.reversed() {
            if ch == "X" { trailingX += 1 } else { break }
        }

        let prefixChars = Array(chars.dropLast(trailingX))
        let internalXIndices = prefixChars.enumerated().compactMap { $0.element == "X" ? $0.offset : nil }

        var tailSpan: Int64 = 1
        for _ in 0..<min(trailingX, 9) {
            tailSpan *= 10
        }

        if internalXIndices.isEmpty {
            let prefixStr = String(prefixChars)
            let base: Int64
            if prefixStr.isEmpty {
                base = 0
            } else if let parsed = Int64(prefixStr) {
                base = parsed
            } else {
                return []
            }
            let lower = base * tailSpan
            let upper = lower + tailSpan - 1
            return [PhoneRange(lower: lower, upper: upper)]
        }

        var combos = 1
        for _ in 0..<min(internalXIndices.count, 5) {
            combos *= 10
        }
        let limit = min(combos, maxRangesPerPattern)
        var ranges: [PhoneRange] = []
        ranges.reserveCapacity(limit)

        for i in 0..<limit {
            var temp = prefixChars
            var num = i
            for idx in internalXIndices.reversed() {
                temp[idx] = Character(String(num % 10))
                num /= 10
            }
            if let base = Int64(String(temp)) {
                let lower = base * tailSpan
                let upper = lower + tailSpan - 1
                ranges.append(PhoneRange(lower: lower, upper: upper))
            }
        }
        return ranges
    }

    static func merge(_ rawRanges: [PhoneRange]) -> [PhoneRange] {
        guard !rawRanges.isEmpty else { return [] }
        let sorted = rawRanges.sorted()
        var merged: [PhoneRange] = [sorted[0]]
        for r in sorted.dropFirst() {
            var last = merged[merged.count - 1]
            if r.lower <= last.upper + 1 {
                if r.upper > last.upper {
                    last.upper = r.upper
                    merged[merged.count - 1] = last
                }
            } else {
                merged.append(r)
            }
        }
        return merged
    }

    static func subtract(block: [PhoneRange], allow: [PhoneRange]) -> [PhoneRange] {
        guard !block.isEmpty else { return [] }
        guard !allow.isEmpty else { return block }

        var result: [PhoneRange] = []
        var aIdx = 0

        for b in block {
            var curLower = b.lower
            let bUpper = b.upper

            while aIdx < allow.count && allow[aIdx].upper < curLower {
                aIdx += 1
            }

            var j = aIdx
            while j < allow.count && allow[j].lower <= bUpper {
                let a = allow[j]
                if a.lower > curLower {
                    result.append(PhoneRange(lower: curLower, upper: a.lower - 1))
                }
                if a.upper >= bUpper {
                    curLower = bUpper + 1
                    break
                } else {
                    curLower = a.upper + 1
                }
                j += 1
            }

            if curLower <= bUpper {
                result.append(PhoneRange(lower: curLower, upper: bUpper))
            }
        }
        return result
    }

    static func buildFinalBlockRanges(patterns: [BlockPattern], maxTotalNumbers: Int64) -> [PhoneRange] {
        let enabled = patterns.filter { $0.isEnabled }
        var rawBlocks: [PhoneRange] = []
        var rawAllows: [PhoneRange] = []

        for p in enabled {
            let expanded = expandToRanges(e164Pattern: p.e164Pattern)
            if p.action == .block {
                rawBlocks.append(contentsOf: expanded)
            } else {
                rawAllows.append(contentsOf: expanded)
            }
        }

        let mergedBlocks = merge(rawBlocks)
        let mergedAllows = merge(rawAllows)
        let finalRanges = subtract(block: mergedBlocks, allow: mergedAllows)

        var capped: [PhoneRange] = []
        var remaining = maxTotalNumbers
        for r in finalRanges {
            guard remaining > 0 else { break }
            if r.count <= remaining {
                capped.append(r)
                remaining -= r.count
            } else {
                capped.append(PhoneRange(lower: r.lower, upper: r.lower + remaining - 1))
                remaining = 0
            }
        }
        return capped
    }

    static func shardRanges(_ ranges: [PhoneRange], shardIndex: Int, totalShards: Int = 2) -> [PhoneRange] {
        let total = ranges.reduce(Int64(0)) { $0 + $1.count }
        guard total > 0 else { return [] }

        let perShard = (total + Int64(totalShards) - 1) / Int64(totalShards)
        let targetStart = Int64(shardIndex) * perShard
        let targetEnd = min(total, targetStart + perShard)
        guard targetStart < targetEnd else { return [] }

        var output: [PhoneRange] = []
        var cursor: Int64 = 0

        for r in ranges {
            let rStart = cursor
            let rEnd = cursor + r.count
            cursor = rEnd

            if rEnd <= targetStart { continue }
            if rStart >= targetEnd { break }

            let sliceOffsetStart = max(0, targetStart - rStart)
            let sliceOffsetEnd = min(r.count, targetEnd - rStart)
            let newLower = r.lower + sliceOffsetStart
            let newUpper = r.lower + sliceOffsetEnd - 1
            if newLower <= newUpper {
                output.append(PhoneRange(lower: newLower, upper: newUpper))
            }
        }
        return output
    }

    static func normalizeIncomingNumber(_ input: String, defaultCountry: CountryInfo = CountryCatalog.vietnam) -> String {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        let hasPlus = trimmed.hasPrefix("+")
        let digits = String(trimmed.filter { $0 >= "0" && $0 <= "9" })
        guard !digits.isEmpty else { return "" }

        if hasPlus {
            return digits
        }
        if digits.hasPrefix("00") && digits.count > 4 {
            return String(digits.dropFirst(2))
        }
        if !defaultCountry.trunkPrefix.isEmpty && digits.hasPrefix(defaultCountry.trunkPrefix) {
            return defaultCountry.dialDigits + String(digits.dropFirst(defaultCountry.trunkPrefix.count))
        }
        return digits
    }

    enum MatchOutcome {
        case allowed(BlockPattern)
        case blocked(BlockPattern)
        case unmatched
    }

    static func evaluateNumber(_ input: String, patterns: [BlockPattern], defaultCountry: CountryInfo = CountryCatalog.vietnam) -> MatchOutcome {
        let normalized = normalizeIncomingNumber(input, defaultCountry: defaultCountry)
        guard !normalized.isEmpty else { return .unmatched }

        let enabled = patterns.filter { $0.isEnabled }
        for p in enabled where p.action == .allow {
            if p.matchesE164(normalized) {
                return .allowed(p)
            }
        }
        for p in enabled where p.action == .block {
            if p.matchesE164(normalized) {
                return .blocked(p)
            }
        }
        return .unmatched
    }
}
