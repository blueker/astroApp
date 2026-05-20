import Foundation

// MARK: - Horoscope Model

struct Horoscope: Codable, Identifiable {
    let id: Int
    let signId: Int
    let date: String
    let overall: String
    let love: StarScore
    let career: StarScore
    let wealth: StarScore
    let health: StarScore
    let luckyColor: String
    let luckyNumber: Int
    let description: String
    let advice: String

    enum CodingKeys: String, CodingKey {
        case id
        case signId      = "sign_id"
        case date
        case overall
        case love
        case career
        case wealth
        case health
        case luckyColor  = "lucky_color"
        case luckyNumber = "lucky_number"
        case description
        case advice
    }
}

// MARK: - StarScore

struct StarScore: Codable {
    let score: Int       // 1-5
    let description: String

    var stars: Int { min(max(score, 1), 5) }
}

// MARK: - HoroscopeResponse

struct HoroscopeResponse: Codable {
    let sign: String
    let date: String
    let horoscope: Horoscope
}

// MARK: - Static Fallback

extension Horoscope {
    static func fallback(for signId: Int) -> Horoscope {
        Horoscope(
            id: signId,
            signId: signId,
            date: {
                let formatter = DateFormatter()
                formatter.dateFormat = "yyyy-MM-dd"
                return formatter.string(from: Date())
            }(),
            overall: "今日整体运势良好，保持积极乐观的心态，把握机遇。",
            love: StarScore(score: 4, description: "感情运势上佳，与伴侣关系和谐，单身者有机会遇到心仪对象。"),
            career: StarScore(score: 3, description: "工作运势平稳，专注手头任务，避免冒进。"),
            wealth: StarScore(score: 3, description: "财运一般，适合理性消费，暂缓大额投资。"),
            health: StarScore(score: 4, description: "身体状况良好，注意劳逸结合，保持规律作息。"),
            luckyColor: "蓝色",
            luckyNumber: 7,
            description: "今天星象对你较为有利，整体运势向好。感情方面有新的进展，工作上需要保持耐心。财务方面保守为宜，健康状况令人满意。",
            advice: "保持冷静理性，不要被情绪左右决策。多与亲友交流，分享喜悦。"
        )
    }
}
