import Foundation
import SwiftUI

// MARK: - ZodiacSign Model

struct ZodiacSign: Codable, Identifiable, Hashable {
    let id: Int
    let name: String
    let englishName: String
    let symbol: String
    let emoji: String
    let dateRange: String
    let startDate: String
    let endDate: String
    let element: String
    let planet: String
    let traits: [String]
    let strengths: [String]
    let weaknesses: [String]
    let luckyNumbers: [Int]
    let luckyColors: [String]
    let luckyDays: [String]
    let description: String

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case englishName  = "english_name"
        case symbol
        case emoji
        case dateRange    = "date_range"
        case startDate    = "start_date"
        case endDate      = "end_date"
        case element
        case planet
        case traits
        case strengths
        case weaknesses
        case luckyNumbers = "lucky_numbers"
        case luckyColors  = "lucky_colors"
        case luckyDays    = "lucky_days"
        case description
    }
}

// MARK: - Static Fallback Data

extension ZodiacSign {
    static let all: [ZodiacSign] = [
        ZodiacSign(
            id: 1, name: "白羊座", englishName: "Aries",
            symbol: "♈", emoji: "🐏",
            dateRange: "3月21日 - 4月19日",
            startDate: "03-21", endDate: "04-19",
            element: "火", planet: "火星",
            traits: ["勇敢", "活力", "冲动", "热情"],
            strengths: ["勇敢", "果断", "充满热情", "乐观"],
            weaknesses: ["冲动", "不耐烦", "固执", "莽撞"],
            luckyNumbers: [1, 8, 17],
            luckyColors: ["红色", "白色"],
            luckyDays: ["周二", "周六"],
            description: "白羊座是黄道十二宫的第一个星座，象征着新生与活力。白羊座的人天生勇敢，充满热情，敢于开拓创新。"
        ),
        ZodiacSign(
            id: 2, name: "金牛座", englishName: "Taurus",
            symbol: "♉", emoji: "🐂",
            dateRange: "4月20日 - 5月20日",
            startDate: "04-20", endDate: "05-20",
            element: "土", planet: "金星",
            traits: ["稳重", "可靠", "固执", "享乐"],
            strengths: ["可靠", "耐心", "实际", "忠诚"],
            weaknesses: ["固执", "占有欲强", "不善变通", "物质主义"],
            luckyNumbers: [2, 6, 9],
            luckyColors: ["绿色", "粉色"],
            luckyDays: ["周一", "周五"],
            description: "金牛座以稳重、可靠著称，是十二星座中最有耐心的星座之一。他们热爱美好事物，追求生活品质。"
        ),
        ZodiacSign(
            id: 3, name: "双子座", englishName: "Gemini",
            symbol: "♊", emoji: "👯",
            dateRange: "5月21日 - 6月20日",
            startDate: "05-21", endDate: "06-20",
            element: "风", planet: "水星",
            traits: ["聪明", "好奇", "多变", "善变"],
            strengths: ["适应性强", "善于交流", "机智", "博学"],
            weaknesses: ["善变", "优柔寡断", "焦虑", "肤浅"],
            luckyNumbers: [5, 7, 14],
            luckyColors: ["黄色", "淡绿色"],
            luckyDays: ["周三", "周日"],
            description: "双子座聪明机智，思维敏捷，善于交际。他们对世界充满好奇心，喜欢探索和学习新事物。"
        ),
        ZodiacSign(
            id: 4, name: "巨蟹座", englishName: "Cancer",
            symbol: "♋", emoji: "🦀",
            dateRange: "6月21日 - 7月22日",
            startDate: "06-21", endDate: "07-22",
            element: "水", planet: "月亮",
            traits: ["感性", "温柔", "直觉强", "护家"],
            strengths: ["富有同情心", "直觉准确", "忠诚", "有创意"],
            weaknesses: ["情绪化", "悲观", "多疑", "过于敏感"],
            luckyNumbers: [2, 3, 15],
            luckyColors: ["白色", "银色"],
            luckyDays: ["周一", "周四"],
            description: "巨蟹座情感丰富，富有同情心，非常重视家庭和亲情。他们直觉敏锐，善于体察他人情绪。"
        ),
        ZodiacSign(
            id: 5, name: "狮子座", englishName: "Leo",
            symbol: "♌", emoji: "🦁",
            dateRange: "7月23日 - 8月22日",
            startDate: "07-23", endDate: "08-22",
            element: "火", planet: "太阳",
            traits: ["自信", "慷慨", "领导力", "戏剧性"],
            strengths: ["创造力强", "热情", "慷慨", "幽默"],
            weaknesses: ["傲慢", "固执", "懒惰", "过于自我"],
            luckyNumbers: [1, 3, 10],
            luckyColors: ["金色", "橙色"],
            luckyDays: ["周日", "周一"],
            description: "狮子座自信大方，天生具有领导魅力。他们慷慨热情，喜欢成为众人瞩目的焦点。"
        ),
        ZodiacSign(
            id: 6, name: "处女座", englishName: "Virgo",
            symbol: "♍", emoji: "👸",
            dateRange: "8月23日 - 9月22日",
            startDate: "08-23", endDate: "09-22",
            element: "土", planet: "水星",
            traits: ["细心", "分析力强", "完美主义", "实际"],
            strengths: ["勤奋", "分析能力强", "善良", "实际"],
            weaknesses: ["过于批判", "担心过度", "固执", "过于苛刻"],
            luckyNumbers: [5, 14, 23],
            luckyColors: ["灰色", "米色"],
            luckyDays: ["周三", "周六"],
            description: "处女座细致入微，追求完美，分析能力超强。他们勤奋踏实，做事一丝不苟，是十分可靠的伙伴。"
        ),
        ZodiacSign(
            id: 7, name: "天秤座", englishName: "Libra",
            symbol: "♎", emoji: "⚖️",
            dateRange: "9月23日 - 10月22日",
            startDate: "09-23", endDate: "10-22",
            element: "风", planet: "金星",
            traits: ["公平", "外交", "优雅", "社交"],
            strengths: ["合作", "优雅", "公平", "社交能力强"],
            weaknesses: ["优柔寡断", "回避冲突", "自怜", "依赖他人"],
            luckyNumbers: [4, 6, 13],
            luckyColors: ["粉色", "淡蓝色"],
            luckyDays: ["周五", "周二"],
            description: "天秤座追求和谐与平衡，天生具有外交才能。他们优雅迷人，善于社交，热爱美好事物。"
        ),
        ZodiacSign(
            id: 8, name: "天蝎座", englishName: "Scorpio",
            symbol: "♏", emoji: "🦂",
            dateRange: "10月23日 - 11月21日",
            startDate: "10-23", endDate: "11-21",
            element: "水", planet: "冥王星",
            traits: ["神秘", "热情", "决断", "敏锐"],
            strengths: ["坚韧", "勇敢", "有激情", "善于研究"],
            weaknesses: ["嫉妒", "固执", "操控欲强", "多疑"],
            luckyNumbers: [8, 11, 18],
            luckyColors: ["深红", "黑色"],
            luckyDays: ["周二", "周四"],
            description: "天蝎座神秘深邃，意志坚定，洞察力极强。他们感情强烈，忠诚深情，一旦认定目标绝不放弃。"
        ),
        ZodiacSign(
            id: 9, name: "射手座", englishName: "Sagittarius",
            symbol: "♐", emoji: "🏹",
            dateRange: "11月22日 - 12月21日",
            startDate: "11-22", endDate: "12-21",
            element: "火", planet: "木星",
            traits: ["乐观", "自由", "哲学", "冒险"],
            strengths: ["慷慨", "理想化", "幽默", "热情"],
            weaknesses: ["承诺恐惧", "不耐烦", "直言不讳", "鲁莽"],
            luckyNumbers: [3, 7, 9],
            luckyColors: ["蓝色", "紫色"],
            luckyDays: ["周四", "周六"],
            description: "射手座热爱自由，充满冒险精神。他们乐观开朗，对生活充满热情，渴望探索世界的各个角落。"
        ),
        ZodiacSign(
            id: 10, name: "摩羯座", englishName: "Capricorn",
            symbol: "♑", emoji: "🐐",
            dateRange: "12月22日 - 1月19日",
            startDate: "12-22", endDate: "01-19",
            element: "土", planet: "土星",
            traits: ["责任", "纪律", "雄心", "务实"],
            strengths: ["有责任感", "有纪律", "自我控制", "管理能力强"],
            weaknesses: ["悲观", "冷漠", "固执", "吝啬"],
            luckyNumbers: [4, 8, 13],
            luckyColors: ["棕色", "黑色"],
            luckyDays: ["周六", "周二"],
            description: "摩羯座踏实勤奋，意志坚定，有着强烈的责任感和使命感。他们目标明确，善于规划，是天生的管理者。"
        ),
        ZodiacSign(
            id: 11, name: "水瓶座", englishName: "Aquarius",
            symbol: "♒", emoji: "🏺",
            dateRange: "1月20日 - 2月18日",
            startDate: "01-20", endDate: "02-18",
            element: "风", planet: "天王星",
            traits: ["独立", "创新", "人道主义", "叛逆"],
            strengths: ["进步", "原创", "独立", "人道"],
            weaknesses: ["不妥协", "冷漠", "固执", "超然"],
            luckyNumbers: [4, 7, 11],
            luckyColors: ["淡蓝色", "银色"],
            luckyDays: ["周六", "周日"],
            description: "水瓶座思维超前，个性独特，有着强烈的人道主义精神。他们热爱自由，追求创新，常有独特的见解。"
        ),
        ZodiacSign(
            id: 12, name: "双鱼座", englishName: "Pisces",
            symbol: "♓", emoji: "🐟",
            dateRange: "2月19日 - 3月20日",
            startDate: "02-19", endDate: "03-20",
            element: "水", planet: "海王星",
            traits: ["温柔", "艺术", "直觉", "幻想"],
            strengths: ["富有同情心", "艺术天赋", "直觉", "温柔"],
            weaknesses: ["过于信任", "悲伤", "逃避现实", "过于理想化"],
            luckyNumbers: [3, 9, 12],
            luckyColors: ["海绿色", "淡紫色"],
            luckyDays: ["周四", "周一"],
            description: "双鱼座富有艺术气质，感情细腻，直觉敏锐。他们善解人意，富有同情心，想象力丰富。"
        )
    ]

    // MARK: - Computed Visual Properties

    var elementColor: Color {
        switch element {
        case "火": return Color(hex: "#FF6B4A")
        case "土": return Color(hex: "#C8A96A")
        case "风": return Color(hex: "#7EC8E3")
        case "水": return Color(hex: "#5B8DD9")
        default:   return Color(hex: "#7B2D8B")
        }
    }

    var elementEmoji: String {
        switch element {
        case "火": return "🔥"
        case "土": return "🌍"
        case "风": return "💨"
        case "水": return "💧"
        default:   return "✨"
        }
    }

    // MARK: - From Date

    static func fromDate(_ date: Date) -> ZodiacSign? {
        let calendar = Calendar.current
        let month = calendar.component(.month, from: date)
        let day   = calendar.component(.day,   from: date)

        switch (month, day) {
        case (3, 21...31), (4, 1...19):  return all[0]   // Aries
        case (4, 20...30), (5, 1...20):  return all[1]   // Taurus
        case (5, 21...31), (6, 1...20):  return all[2]   // Gemini
        case (6, 21...30), (7, 1...22):  return all[3]   // Cancer
        case (7, 23...31), (8, 1...22):  return all[4]   // Leo
        case (8, 23...31), (9, 1...22):  return all[5]   // Virgo
        case (9, 23...30), (10, 1...22): return all[6]   // Libra
        case (10, 23...31),(11, 1...21): return all[7]   // Scorpio
        case (11, 22...30),(12, 1...21): return all[8]   // Sagittarius
        case (12, 22...31),(1, 1...19):  return all[9]   // Capricorn
        case (1, 20...31), (2, 1...18):  return all[10]  // Aquarius
        case (2, 19...29), (3, 1...20):  return all[11]  // Pisces
        default:                          return nil
        }
    }
}
