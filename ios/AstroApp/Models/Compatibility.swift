import Foundation

// MARK: - Compatibility Model

struct Compatibility: Codable {
    let sign1Id: Int
    let sign2Id: Int
    let sign1Name: String
    let sign2Name: String
    let overallScore: Int      // 0-100
    let loveScore: Int         // 0-100
    let friendshipScore: Int   // 0-100
    let workScore: Int         // 0-100
    let summary: String
    let strengths: [String]
    let challenges: [String]
    let advice: String

    enum CodingKeys: String, CodingKey {
        case sign1Id        = "sign1_id"
        case sign2Id        = "sign2_id"
        case sign1Name      = "sign1_name"
        case sign2Name      = "sign2_name"
        case overallScore   = "overall_score"
        case loveScore      = "love_score"
        case friendshipScore = "friendship_score"
        case workScore      = "work_score"
        case summary
        case strengths
        case challenges
        case advice
    }
}

// MARK: - CompatibilityResponse

struct CompatibilityResponse: Codable {
    let compatibility: Compatibility
}

// MARK: - Static Fallback

extension Compatibility {
    static func fallback(sign1: ZodiacSign, sign2: ZodiacSign) -> Compatibility {
        let baseScore = compatibilityScore(sign1: sign1, sign2: sign2)
        return Compatibility(
            sign1Id: sign1.id,
            sign2Id: sign2.id,
            sign1Name: sign1.name,
            sign2Name: sign2.name,
            overallScore: baseScore,
            loveScore: min(baseScore + 5, 100),
            friendshipScore: min(baseScore + 10, 100),
            workScore: max(baseScore - 5, 0),
            summary: "\(sign1.name)与\(sign2.name)的相性指数为\(baseScore)分。两个星座在很多方面都能产生共鸣，能够相互理解与支持。",
            strengths: ["相互理解", "感情稳定", "共同目标"],
            challenges: ["需要更多沟通", "偶有意见分歧"],
            advice: "多理解对方的立场，保持开放的心态，共同成长。"
        )
    }

    private static func compatibilityScore(sign1: ZodiacSign, sign2: ZodiacSign) -> Int {
        // Element-based compatibility
        let elementPairs: [String: [String: Int]] = [
            "火": ["火": 80, "风": 90, "土": 60, "水": 50],
            "土": ["土": 85, "水": 88, "火": 60, "风": 65],
            "风": ["风": 78, "火": 90, "水": 70, "土": 65],
            "水": ["水": 82, "土": 88, "风": 70, "火": 50]
        ]
        let score = elementPairs[sign1.element]?[sign2.element] ?? 70
        // Add some variation based on IDs
        let variation = (sign1.id + sign2.id) % 15 - 7
        return min(max(score + variation, 30), 99)
    }
}
