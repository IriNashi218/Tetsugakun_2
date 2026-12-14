//
//  LogicLadderModel.swift
//  Tetsugaku
//

import Foundation

struct LogicLadder: Identifiable, Codable, Equatable {
    let id: UUID
    var theme: String
    var reasons: [String]
    var conclusion: String
    var isHarvested: Bool
    
    init(
        id: UUID = UUID(),
        theme: String = "",
        reasons: [String] = ["", ""],
        conclusion: String = "",
        isHarvested: Bool = false
    ) {
        self.id = id
        self.theme = theme
        self.reasons = reasons
        self.conclusion = conclusion
        self.isHarvested = isHarvested
    }
    
    var validReasonCount: Int {
        reasons.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.count
    }
    
    var isReadyToClimb: Bool {
        validReasonCount >= 2 && !conclusion.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    func toJSONString() -> String {
        guard let data = try? JSONEncoder().encode(self),
              let str = String(data: data, encoding: .utf8) else { return "" }
        return str
    }
    
    static func fromJSONString(_ str: String) -> LogicLadder {
        guard let data = str.data(using: .utf8),
              let decoded = try? JSONDecoder().decode(LogicLadder.self, from: data) else {
            return LogicLadder()
        }
        return decoded
    }
}
