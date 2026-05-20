import Foundation

// MARK: - API Error

enum APIError: LocalizedError {
    case invalidURL
    case networkError(Error)
    case invalidResponse
    case httpError(Int)
    case decodingError(Error)
    case serverError(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:              return "无效的请求地址"
        case .networkError(let e):     return "网络错误：\(e.localizedDescription)"
        case .invalidResponse:         return "服务器响应无效"
        case .httpError(let code):     return "HTTP错误：\(code)"
        case .decodingError(let e):    return "数据解析错误：\(e.localizedDescription)"
        case .serverError(let msg):    return "服务器错误：\(msg)"
        }
    }
}

// MARK: - API Service

@MainActor
final class APIService: ObservableObject {

    // Change this to your backend URL
    static let baseURL: String = "http://localhost:8080/api"

    private let session: URLSession
    private let decoder: JSONDecoder

    // MARK: Init

    init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest  = 30
        config.timeoutIntervalForResource = 60
        self.session = URLSession(configuration: config)

        self.decoder = JSONDecoder()
        self.decoder.keyDecodingStrategy = .useDefaultKeys
    }

    // MARK: - Generic Request

    func request<T: Decodable>(
        path: String,
        method: String = "GET",
        body: Encodable? = nil
    ) async throws -> T {
        guard let url = URL(string: "\(APIService.baseURL)\(path)") else {
            throw APIError.invalidURL
        }

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = method
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Accept")

        if let body = body {
            let encoder = JSONEncoder()
            urlRequest.httpBody = try encoder.encode(body)
        }

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: urlRequest)
        } catch {
            throw APIError.networkError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.httpError(httpResponse.statusCode)
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingError(error)
        }
    }

    // MARK: - Zodiac Endpoints

    /// GET /api/zodiac - Returns all 12 zodiac signs
    func fetchAllSigns() async throws -> [ZodiacSign] {
        struct Response: Decodable { let signs: [ZodiacSign] }
        let response: Response = try await request(path: "/zodiac")
        return response.signs
    }

    /// GET /api/zodiac/:id - Returns a single zodiac sign
    func fetchSign(id: Int) async throws -> ZodiacSign {
        struct Response: Decodable { let sign: ZodiacSign }
        let response: Response = try await request(path: "/zodiac/\(id)")
        return response.sign
    }

    // MARK: - Horoscope Endpoints

    /// GET /api/horoscope/:signId?date=YYYY-MM-DD - Today's horoscope
    func fetchHoroscope(signId: Int, date: String? = nil) async throws -> Horoscope {
        var path = "/horoscope/\(signId)"
        if let date = date { path += "?date=\(date)" }
        struct Response: Decodable { let horoscope: Horoscope }
        let response: Response = try await request(path: path)
        return response.horoscope
    }

    // MARK: - Compatibility Endpoints

    /// GET /api/compatibility?sign1=:id&sign2=:id
    func fetchCompatibility(sign1Id: Int, sign2Id: Int) async throws -> Compatibility {
        let path = "/compatibility?sign1=\(sign1Id)&sign2=\(sign2Id)"
        struct Response: Decodable { let compatibility: Compatibility }
        let response: Response = try await request(path: path)
        return response.compatibility
    }

    // MARK: - Fortune Endpoints

    /// POST /api/fortune - AI-powered fortune reading
    func fetchFortune(signId: Int, aspect: FortuneAspect, question: String) async throws -> Fortune {
        let requestBody = FortuneRequest(
            signId: signId,
            aspect: aspect.rawValue,
            question: question
        )
        struct Response: Decodable { let fortune: Fortune }
        let response: Response = try await request(path: "/fortune", method: "POST", body: requestBody)
        return response.fortune
    }

    // MARK: - Birthday Lookup

    /// GET /api/zodiac/birthday?month=:m&day=:d
    func fetchZodiacForBirthday(month: Int, day: Int) async throws -> ZodiacSign {
        let path = "/zodiac/birthday?month=\(month)&day=\(day)"
        struct Response: Decodable { let sign: ZodiacSign }
        let response: Response = try await request(path: path)
        return response.sign
    }
}

// MARK: - MockAPIService (for SwiftUI Previews)

@MainActor
final class MockAPIService: ObservableObject {
    func fetchAllSigns() async -> [ZodiacSign] { ZodiacSign.all }
    func fetchSign(id: Int) async -> ZodiacSign? { ZodiacSign.all.first { $0.id == id } }
    func fetchHoroscope(signId: Int) async -> Horoscope { .fallback(for: signId) }
    func fetchCompatibility(sign1: ZodiacSign, sign2: ZodiacSign) async -> Compatibility {
        .fallback(sign1: sign1, sign2: sign2)
    }
}
