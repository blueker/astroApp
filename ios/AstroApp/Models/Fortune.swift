import Foundation

// MARK: - FortuneAspect

enum FortuneAspect: String, CaseIterable, Codable {
    case love     = "love"
    case career   = "career"
    case wealth   = "wealth"
    case health   = "health"
    case general  = "general"

    var displayName: String {
        switch self {
        case .love:    return "感情运"
        case .career:  return "事业运"
        case .wealth:  return "财富运"
        case .health:  return "健康运"
        case .general: return "综合运"
        }
    }

    var icon: String {
        switch self {
        case .love:    return "heart.fill"
        case .career:  return "briefcase.fill"
        case .wealth:  return "yensign.circle.fill"
        case .health:  return "cross.circle.fill"
        case .general: return "star.fill"
        }
    }

    var emoji: String {
        switch self {
        case .love:    return "❤️"
        case .career:  return "💼"
        case .wealth:  return "💰"
        case .health:  return "🌿"
        case .general: return "✨"
        }
    }
}

// MARK: - Fortune Model

struct Fortune: Codable, Identifiable {
    let id: String
    let signId: Int
    let signName: String
    let aspect: String
    let question: String
    let reading: String
    let advice: String
    let luckyElement: String
    let auspiciousTime: String
    let timestamp: String

    enum CodingKeys: String, CodingKey {
        case id
        case signId       = "sign_id"
        case signName     = "sign_name"
        case aspect
        case question
        case reading
        case advice
        case luckyElement = "lucky_element"
        case auspiciousTime = "auspicious_time"
        case timestamp
    }

    var aspectEnum: FortuneAspect {
        FortuneAspect(rawValue: aspect) ?? .general
    }
}

// MARK: - FortuneRequest

struct FortuneRequest: Codable {
    let signId: Int
    let aspect: String
    let question: String

    enum CodingKeys: String, CodingKey {
        case signId   = "sign_id"
        case aspect
        case question
    }
}

// MARK: - FortuneResponse

struct FortuneResponse: Codable {
    let fortune: Fortune
}
