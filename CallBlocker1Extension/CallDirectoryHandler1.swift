import Foundation
import CallKit

class CallDirectoryHandler1: CXCallDirectoryProvider {
    override func beginRequest(with context: CXCallDirectoryExtensionContext) {
        context.delegate = self

        if context.isIncremental {
            context.removeAllBlockingEntries()
            context.removeAllIdentificationEntries()
        }

        let store = SharedStore.shared
        let patterns = store.loadPatterns()
        let maxTotal = store.effectiveMaxNumbers
        let allRanges = RangeEngine.buildFinalBlockRanges(patterns: patterns, maxTotalNumbers: maxTotal)
        let myRanges = RangeEngine.shardRanges(allRanges, shardIndex: 0, totalShards: 2)

        for range in myRanges {
            var current = range.lower
            while current <= range.upper {
                context.addBlockingEntry(withNextSequentialPhoneNumber: current)
                current += 1
            }
        }

        context.completeRequest()
    }
}

extension CallDirectoryHandler1: CXCallDirectoryExtensionContextDelegate {
    func requestFailed(for extensionContext: CXCallDirectoryExtensionContext, withError error: Error) {
        NSLog("MasterCallBlocker 1 failed: %@", error.localizedDescription)
    }
}
