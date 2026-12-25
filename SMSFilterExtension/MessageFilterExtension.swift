import Foundation
import IdentityLookup

final class MessageFilterExtension: ILMessageFilterExtension {}

extension MessageFilterExtension: ILMessageFilterQueryHandling {
    func handle(_ queryRequest: ILMessageFilterQueryRequest,
                context: ILMessageFilterExtensionContext,
                completion: @escaping (ILMessageFilterQueryResponse) -> Void) {
        let response = ILMessageFilterQueryResponse()
        let sender = queryRequest.sender ?? ""

        let patterns = SharedStore.shared.loadPatterns()
        let outcome = RangeEngine.evaluateNumber(sender, patterns: patterns)

        switch outcome {
        case .blocked:
            response.action = .junk
        case .allowed, .unmatched:
            response.action = .allow
        }

        completion(response)
    }
}
