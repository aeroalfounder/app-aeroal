import Foundation
import Combine

struct AccountUser: Codable, Equatable {
    let email: String
    let displayName: String

    enum CodingKeys: String, CodingKey {
        case email
        case displayName = "display_name"
    }

    var title: String {
        displayName.isEmpty ? email : displayName
    }
}

struct Airport: Decodable, Identifiable, Hashable {
    let code: String
    let city: String
    let name: String

    var id: String { code }

    var displayText: String {
        "\(code) - \(city)"
    }

    var subtitle: String {
        name
    }
}

struct FlightFare: Decodable, Hashable {
    let priceRBX: Int?
    let priceRUB: Int?
    let priceConverted: Int?
    let left: Int?

    enum CodingKeys: String, CodingKey {
        case priceRBX = "price_rbx"
        case priceRUB = "price_rub"
        case priceConverted = "price_converted"
        case left
    }
}

struct FlightFares: Decodable, Hashable {
    let economy: FlightFare?
    let comfort: FlightFare?
    let business: FlightFare?
    let first: FlightFare?
}

struct FlightSearchResult: Decodable, Hashable, Identifiable {
    let origin: String
    let destination: String
    let flightNumber: String
    let departureTime: String
    let arrivalTime: String
    let aircraft: String
    let currency: String
    let fares: FlightFares

    enum CodingKeys: String, CodingKey {
        case origin
        case destination
        case flightNumber = "flight_number"
        case departureTime = "departure_time"
        case arrivalTime = "arrival_time"
        case aircraft
        case currency
        case fares
    }

    var id: String {
        "\(flightNumber)-\(departureTime)"
    }
}

struct Booking: Decodable, Identifiable, Hashable {
    let pnr: String
    let status: String
    let paid: Bool
    let lastName: String
    let passengerName: String
    let origin: String
    let destination: String
    let flightNumber: String
    let aircraft: String
    let cabin: String
    let departureTime: String
    let arrivalTime: String
    let passengers: Int
    let baseRub: Int?
    let extrasRub: Int?
    let totalRub: Int
    let contactEmail: String?
    let contactPhone: String?
    let note: String?
    let dataJSON: String?
    let createdAt: String
    let updatedAt: String

    var id: String { pnr }

    enum CodingKeys: String, CodingKey {
        case pnr
        case status
        case paid
        case lastName = "last_name"
        case passengerName = "passenger_name"
        case origin
        case destination
        case flightNumber = "flight_number"
        case aircraft
        case cabin
        case departureTime = "departure_time"
        case arrivalTime = "arrival_time"
        case passengers
        case baseRub = "base_rub"
        case extrasRub = "extras_rub"
        case totalRub = "total_rub"
        case contactEmail = "contact_email"
        case contactPhone = "contact_phone"
        case note
        case dataJSON = "data_json"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct ManagerDashboard: Decodable {
    let manager: ManagerProfile
    let totals: ManagerTotals
    let recentBookings: [Booking]
    let upcomingFlights: [ManagerFlight]

    enum CodingKeys: String, CodingKey {
        case manager
        case totals
        case recentBookings = "recent_bookings"
        case upcomingFlights = "upcoming_flights"
    }
}

struct ManagerProfile: Decodable {
    let email: String
    let role: String
}

struct ManagerTotals: Decodable {
    let bookings: Int
    let paidBookings: Int
    let unpaidBookings: Int
    let revenueRub: Int

    enum CodingKeys: String, CodingKey {
        case bookings
        case paidBookings = "paid_bookings"
        case unpaidBookings = "unpaid_bookings"
        case revenueRub = "revenue_rub"
    }
}

struct ManagerPayment: Decodable, Identifiable, Hashable {
    let pnr: String
    let paymentID: String
    let paymentStatus: String
    let status: String
    let paid: Bool
    let amountRub: Int
    let currency: String
    let passengerName: String
    let contactEmail: String
    let createdAt: String
    let updatedAt: String

    var id: String { paymentID }

    enum CodingKeys: String, CodingKey {
        case pnr
        case paymentID = "payment_id"
        case paymentStatus = "payment_status"
        case status
        case paid
        case amountRub = "amount_rub"
        case currency
        case passengerName = "passenger_name"
        case contactEmail = "contact_email"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct ManagerFlightFare: Codable, Hashable {
    let priceRub: Int
    let left: Int

    enum CodingKeys: String, CodingKey {
        case priceRub = "price_rub"
        case left
    }
}

struct ManagerFlightFares: Codable, Hashable {
    let economy: ManagerFlightFare
    let comfort: ManagerFlightFare
    let business: ManagerFlightFare
    let first: ManagerFlightFare
}

struct ManagerFlight: Decodable, Identifiable, Hashable {
    let id: String
    let origin: String
    let destination: String
    let flightNumber: String
    let departureTime: String
    let arrivalTime: String
    let aircraft: String
    let active: Bool
    let fares: ManagerFlightFares

    enum CodingKeys: String, CodingKey {
        case id
        case origin
        case destination
        case flightNumber = "flight_number"
        case departureTime = "departure_time"
        case arrivalTime = "arrival_time"
        case aircraft
        case active
        case fares
    }
}

struct PromoCode: Decodable, Identifiable, Hashable {
    let code: String
    let discountType: String
    let discountValue: Double
    let active: Bool
    let startsAt: String?
    let endsAt: String?
    let maxUses: Int
    let usedCount: Int

    var id: String { code }

    enum CodingKeys: String, CodingKey {
        case code
        case discountType = "discount_type"
        case discountValue = "discount_value"
        case active
        case startsAt = "starts_at"
        case endsAt = "ends_at"
        case maxUses = "max_uses"
        case usedCount = "used_count"
    }
}

struct LoyaltySummary: Decodable, Hashable {
    let enabled: Bool
    let loyaltyNumber: String?
    let milesBalance: Int
    let milesLifetime: Int
    let tierName: String

    enum CodingKeys: String, CodingKey {
        case enabled
        case loyaltyNumber = "loyalty_number"
        case milesBalance = "miles_balance"
        case milesLifetime = "miles_lifetime"
        case tierName = "tier_name"
    }
}

struct LoyaltyTransaction: Decodable, Identifiable, Hashable {
    let id: Int
    let bookingPNR: String?
    let transactionKey: String?
    let type: String?
    let miles: Int
    let status: String?
    let description: String?
    let metaJSON: String?
    let createdAt: String?
    let updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case id
        case bookingPNR = "booking_pnr"
        case transactionKey = "transaction_key"
        case type
        case miles
        case status
        case description
        case metaJSON = "meta_json"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct ManagerAccount: Decodable, Identifiable, Hashable {
    let id: Int
    let email: String
    let displayName: String?
    let role: String?
    let loyaltyNumber: String?
    let milesBalance: Int?
    let milesLifetime: Int?
    let tierName: String?
    let createdAt: String?
    let updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case id
        case email
        case displayName = "display_name"
        case role
        case loyaltyNumber = "loyalty_number"
        case milesBalance = "miles_balance"
        case milesLifetime = "miles_lifetime"
        case tierName = "tier_name"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct BookingOffer {
    let flight: FlightSearchResult
    let cabinName: String
    let fare: FlightFare
    let passengers: Int
    let passengerName: String
    let lastName: String
}

enum AeroalAPIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case server(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid API URL."
        case .invalidResponse:
            return "Unexpected server response."
        case .server(let message):
            return message
        }
    }
}

private struct APIStatusResponse: Decodable {
    let ok: Bool
    let error: String?
}

private struct APIErrorResponse: Decodable {
    let ok: Bool?
    let error: String?
    let attemptsLeft: Int?

    enum CodingKeys: String, CodingKey {
        case ok
        case error
        case attemptsLeft = "attempts_left"
    }
}

private struct RequestCodeResponse: Decodable {
    let ok: Bool
    let sentTo: String?
    let debugCode: String?
    let error: String?

    enum CodingKeys: String, CodingKey {
        case ok
        case sentTo = "sent_to"
        case debugCode = "debug_code"
        case error
    }
}

private struct VerifyCodeResponse: Decodable {
    let ok: Bool
    let token: String?
    let user: AccountUser?
    let error: String?
}

private struct MeResponse: Decodable {
    let ok: Bool
    let user: AccountUser?
    let error: String?
}

private struct BookingListResponse: Decodable {
    let ok: Bool
    let rows: [Booking]?
    let error: String?
}

private struct LinkBookingResponse: Decodable {
    let ok: Bool
    let booking: Booking?
    let error: String?
}

private struct CreateBookingResponse: Decodable {
    let ok: Bool
    let pnr: String?
    let error: String?
}

private struct BookingGetResponse: Decodable {
    let ok: Bool
    let booking: Booking?
    let error: String?
}

private struct BookingUpdateResponse: Decodable {
    let ok: Bool
    let updated: Int?
    let error: String?
}

private struct ApplyPromoResponse: Decodable {
    let ok: Bool
    let promo: AppliedPromo?
    let error: String?
}

struct AppliedPromo: Decodable, Hashable {
    let code: String
    let discountType: String
    let discountValue: Double
    let discountRub: Int

    enum CodingKeys: String, CodingKey {
        case code
        case discountType = "discount_type"
        case discountValue = "discount_value"
        case discountRub = "discount_rub"
    }
}

private struct ConsumePromoResponse: Decodable {
    let ok: Bool
    let consumed: Bool?
    let code: String?
    let error: String?
}

private struct MarkPaidResponse: Decodable {
    let ok: Bool
    let updated: Int?
    let error: String?
}

struct CryptoInvoice: Decodable, Hashable {
    let invoiceID: Int?
    let status: String?
    let hash: String?
    let webAppInvoiceURL: String?
    let miniAppInvoiceURL: String?
    let botInvoiceURL: String?

    enum CodingKeys: String, CodingKey {
        case invoiceID = "invoice_id"
        case status
        case hash
        case webAppInvoiceURL = "web_app_invoice_url"
        case miniAppInvoiceURL = "mini_app_invoice_url"
        case botInvoiceURL = "bot_invoice_url"
    }

    var bestPayURL: String? {
        webAppInvoiceURL ?? miniAppInvoiceURL ?? botInvoiceURL
    }
}

private struct CryptoInvoiceResponse: Decodable {
    let ok: Bool
    let invoice: CryptoInvoice?
    let error: String?
}

private struct CryptoSyncResponse: Decodable {
    let ok: Bool
    let synced: Bool?
    let pnr: String?
    let invoice: CryptoInvoice?
    let error: String?
}

private struct LoyaltySummaryResponse: Decodable {
    let ok: Bool
    let loyalty: LoyaltySummary?
    let error: String?
}

private struct LoyaltyHistoryResponse: Decodable {
    let ok: Bool
    let rows: [LoyaltyTransaction]?
    let loyalty: LoyaltySummary?
    let error: String?
}

private struct ManagerAccountListResponse: Decodable {
    let ok: Bool
    let rows: [ManagerAccount]?
    let error: String?
}

private struct ManagerAccountResponse: Decodable {
    let ok: Bool
    let data: ManagerAccountContainer?
    let error: String?
}

private struct ManagerAccountContainer: Decodable {
    let account: ManagerAccount?
}

private struct ManagerBookingListResponse: Decodable {
    let ok: Bool
    let rows: [Booking]?
    let error: String?
}

private struct ManagerPaymentListResponse: Decodable {
    let ok: Bool
    let rows: [ManagerPayment]?
    let error: String?
}

private struct ManagerFlightListResponse: Decodable {
    let ok: Bool
    let rows: [ManagerFlight]?
    let error: String?
}

private struct ManagerPromoListResponse: Decodable {
    let ok: Bool
    let rows: [PromoCode]?
    let error: String?
}

private struct ManagerDashboardResponse: Decodable {
    let ok: Bool
    let data: ManagerDashboard?
    let error: String?
}

private struct ManagerFlightMutationResponse: Decodable {
    let ok: Bool
    let data: ManagerFlightContainer?
    let error: String?
}

private struct BookingMutationResponse: Decodable {
    let ok: Bool
    let data: BookingContainer?
    let error: String?
}

private struct PromoMutationResponse: Decodable {
    let ok: Bool
    let data: PromoContainer?
    let error: String?
}

private struct BookingContainer: Decodable {
    let booking: Booking?
}

private struct ManagerFlightContainer: Decodable {
    let flight: ManagerFlight?
}

private struct PromoContainer: Decodable {
    let promo: PromoCode?
}

final class AeroalAPIClient {
    static let shared = AeroalAPIClient()

    private let baseURL = URL(string: "https://aeroalaero.com")!
    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        return decoder
    }()

    private init() {}

    private func bodySnippet(from data: Data?, limit: Int = 400) -> String? {
        guard let data, !data.isEmpty else { return nil }
        guard var text = String(data: data, encoding: .utf8) else { return nil }
        text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return nil }
        return String(text.prefix(limit))
    }

    func fetchAirports(query: String) async throws -> [Airport] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 2 else { return [] }

        var components = URLComponents(url: baseURL.appendingPathComponent("airports.php"), resolvingAgainstBaseURL: false)
        components?.queryItems = [URLQueryItem(name: "q", value: trimmed)]
        let requestURL = try url(from: components)

        let (data, response) = try await URLSession.shared.data(from: requestURL)
        try ensureHTTP(response, data: data)
        do {
            return try decoder.decode([Airport].self, from: data)
        } catch {
            if let snippet = bodySnippet(from: data) {
                throw AeroalAPIError.server("Server returned data in an unexpected format: \(snippet)")
            }
            throw AeroalAPIError.server("Server returned data in an unexpected format.")
        }
    }

    func searchFlights(from: String, to: String, date: Date) async throws -> [FlightSearchResult] {
        var components = URLComponents(url: baseURL.appendingPathComponent("searchFlights.php"), resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "from", value: from),
            URLQueryItem(name: "to", value: to),
            URLQueryItem(name: "date", value: Self.apiDateFormatter.string(from: date)),
            URLQueryItem(name: "currency", value: "RUB"),
            URLQueryItem(name: "lang", value: "en")
        ]
        let requestURL = try url(from: components)

        let (data, response) = try await URLSession.shared.data(from: requestURL)
        try ensureHTTP(response, data: data)
        do {
            return try decoder.decode([FlightSearchResult].self, from: data)
        } catch {
            if let snippet = bodySnippet(from: data) {
                throw AeroalAPIError.server("Server returned data in an unexpected format: \(snippet)")
            }
            throw AeroalAPIError.server("Server returned data in an unexpected format.")
        }
    }

    func requestLoginCode(email: String) async throws -> String? {
        let response: RequestCodeResponse = try await post(
            path: "account_api.php",
            body: ["action": "request_code", "email": email]
        )
        guard response.ok else {
            throw AeroalAPIError.server(response.error ?? "Failed to request code.")
        }
        return response.debugCode
    }

    func verifyLoginCode(email: String, code: String) async throws -> (token: String, user: AccountUser) {
        let response: VerifyCodeResponse = try await post(
            path: "account_api.php",
            body: ["action": "verify_code", "email": email, "code": code]
        )
        guard response.ok, let token = response.token, let user = response.user else {
            throw AeroalAPIError.server(response.error ?? "Failed to verify code.")
        }
        return (token, user)
    }

    func fetchCurrentUser(token: String) async throws -> AccountUser {
        let response: MeResponse = try await post(
            path: "account_api.php",
            body: ["action": "me", "token": token]
        )
        guard response.ok, let user = response.user else {
            throw AeroalAPIError.server(response.error ?? "Unauthorized.")
        }
        return user
    }

    func fetchBookings(token: String) async throws -> [Booking] {
        let response: BookingListResponse = try await post(
            path: "account_api.php",
            body: ["action": "list_bookings", "token": token]
        )
        guard response.ok else {
            throw AeroalAPIError.server(response.error ?? "Failed to load bookings.")
        }
        return response.rows ?? []
    }

    func fetchLoyaltySummary(token: String) async throws -> LoyaltySummary {
        let response: LoyaltySummaryResponse = try await post(
            path: "account_api.php",
            body: ["action": "loyalty_summary", "token": token]
        )
        guard response.ok, let loyalty = response.loyalty else {
            throw AeroalAPIError.server(response.error ?? "Failed to load loyalty summary.")
        }
        return loyalty
    }

    func fetchLoyaltyHistory(token: String, limit: Int = 100) async throws -> (loyalty: LoyaltySummary, rows: [LoyaltyTransaction]) {
        let response: LoyaltyHistoryResponse = try await post(
            path: "account_api.php",
            body: ["action": "loyalty_history", "token": token, "limit": limit]
        )
        guard response.ok, let loyalty = response.loyalty else {
            throw AeroalAPIError.server(response.error ?? "Failed to load loyalty history.")
        }
        return (loyalty, response.rows ?? [])
    }

    func linkBooking(token: String, pnr: String, lastName: String) async throws -> Booking {
        let response: LinkBookingResponse = try await post(
            path: "account_api.php",
            body: [
                "action": "link_booking",
                "token": token,
                "pnr": pnr,
                "last_name": lastName
            ]
        )
        guard response.ok, let booking = response.booking else {
            throw AeroalAPIError.server(response.error ?? "Failed to link booking.")
        }
        return booking
    }

    func logout(token: String) async {
        _ = try? await post(
            path: "account_api.php",
            body: ["action": "logout", "token": token]
        ) as APIStatusResponse
    }

    func createBooking(offer: BookingOffer) async throws -> String {
        let farePrice = offer.fare.priceRUB ?? offer.fare.priceConverted ?? 0
        let body: [String: Any] = [
            "action": "create_from_offer",
            "offer": [
                "last_name": offer.lastName,
                "passenger_name": offer.passengerName,
                "from": offer.flight.origin,
                "to": offer.flight.destination,
                "flight_number": offer.flight.flightNumber,
                "aircraft": offer.flight.aircraft,
                "cabin": offer.cabinName,
                "departure_time": offer.flight.departureTime,
                "arrival_time": offer.flight.arrivalTime,
                "passengers": offer.passengers,
                "currency": "RUB",
                "price_rub": farePrice
            ]
        ]
        let response: CreateBookingResponse = try await post(path: "booking_api.php", body: body)
        guard response.ok, let pnr = response.pnr else {
            throw AeroalAPIError.server(response.error ?? "Failed to create booking.")
        }
        return pnr
    }

    func fetchBooking(pnr: String, lastName: String? = nil) async throws -> Booking {
        var body: [String: Any] = ["action": "get", "pnr": pnr]
        if let lastName, !lastName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            body["last_name"] = lastName.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        }
        let response: BookingGetResponse = try await post(path: "booking_api.php", body: body)
        guard response.ok, let booking = response.booking else {
            throw AeroalAPIError.server(response.error ?? "Booking not found.")
        }
        return booking
    }

    func updateBooking(
        pnr: String,
        contactEmail: String,
        contactPhone: String,
        note: String,
        extrasRub: Int,
        discountRub: Int,
        data: [String: Any]
    ) async throws {
        let body: [String: Any] = [
            "action": "update",
            "pnr": pnr,
            "contact_email": contactEmail,
            "contact_phone": contactPhone,
            "note": note,
            "extras_rub": extrasRub,
            "discount_rub": max(0, discountRub),
            "data": data
        ]
        let response: BookingUpdateResponse = try await post(path: "booking_api.php", body: body)
        guard response.ok else {
            throw AeroalAPIError.server(response.error ?? "Failed to update booking.")
        }
    }

    func applyPromo(code: String, baseRub: Int) async throws -> AppliedPromo {
        let response: ApplyPromoResponse = try await post(
            path: "booking_api.php",
            body: ["action": "apply_promo", "code": code, "base_rub": baseRub]
        )
        guard response.ok, let promo = response.promo else {
            throw AeroalAPIError.server(response.error ?? "Promo invalid.")
        }
        return promo
    }

    func consumePromo(code: String) async throws {
        let response: ConsumePromoResponse = try await post(
            path: "booking_api.php",
            body: ["action": "consume_promo", "code": code]
        )
        guard response.ok else {
            throw AeroalAPIError.server(response.error ?? "Promo cannot be consumed.")
        }
    }

    func markBookingPaid(pnr: String) async throws {
        let response: MarkPaidResponse = try await post(
            path: "booking_api.php",
            body: ["action": "mark_paid", "pnr": pnr]
        )
        guard response.ok else {
            throw AeroalAPIError.server(response.error ?? "Failed to update payment status.")
        }
    }

    func createCryptoInvoice(
        pnr: String,
        amountUSD: Double,
        returnURL: String,
        swapTo: String = "USDT"
    ) async throws -> CryptoInvoice {
        let response: CryptoInvoiceResponse = try await post(
            path: "crypto_pay.php",
            body: [
                "action": "create_invoice",
                "pnr": pnr,
                "amount_usd": amountUSD,
                "swap_to": swapTo,
                "return_url": returnURL
            ]
        )
        guard response.ok, let invoice = response.invoice else {
            throw AeroalAPIError.server(response.error ?? "Failed to create crypto invoice.")
        }
        return invoice
    }

    func syncCryptoPaid(invoiceID: Int, pnr: String) async throws -> (synced: Bool, invoice: CryptoInvoice?) {
        let response: CryptoSyncResponse = try await post(
            path: "crypto_pay.php",
            body: ["action": "sync_paid", "invoice_id": invoiceID, "pnr": pnr]
        )
        guard response.ok else {
            throw AeroalAPIError.server(response.error ?? "Failed to sync crypto payment.")
        }
        return (response.synced ?? false, response.invoice)
    }

    func fetchManagerBookings(
        pnr: String? = nil,
        status: String? = nil,
        paid: Bool? = nil,
        passengerName: String? = nil,
        date: String? = nil
    ) async throws -> [Booking] {
        var extra: [String: Any] = [:]
        if let pnr, !pnr.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            extra["pnr"] = pnr.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        if let status, !status.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            extra["status"] = status.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        if let paid {
            extra["paid"] = paid
        }
        if let passengerName, !passengerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            extra["passenger_name"] = passengerName.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        if let date, !date.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            extra["date"] = date.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        let response: ManagerBookingListResponse = try await post(
            path: "manager_api.php",
            body: managerBody(action: "list_bookings", extra: extra)
        )
        guard response.ok else {
            throw AeroalAPIError.server(response.error ?? "Failed to load manager bookings.")
        }
        return response.rows ?? []
    }

    func markManagerBookingPaid(pnr: String) async throws {
        let response: APIStatusResponse = try await post(
            path: "manager_api.php",
            body: managerBody(action: "mark_paid", extra: ["pnr": pnr])
        )
        guard response.ok else {
            throw AeroalAPIError.server(response.error ?? "Failed to update payment status.")
        }
    }

    func updateBooking(
        pnr: String,
        status: String,
        paid: Bool,
        passengerName: String,
        lastName: String,
        contactEmail: String,
        contactPhone: String,
        note: String,
        baseRub: Int,
        extrasRub: Int,
        totalRub: Int
    ) async throws -> Booking {
        let response: BookingMutationResponse = try await post(
            path: "manager_api.php",
            body: managerBody(action: "update_booking", extra: [
                "pnr": pnr,
                "status": status,
                "paid": paid,
                "passenger_name": passengerName,
                "last_name": lastName,
                "contact_email": contactEmail,
                "contact_phone": contactPhone,
                "note": note,
                "base_rub": baseRub,
                "extras_rub": extrasRub,
                "total_rub": totalRub
            ])
        )
        guard response.ok, let booking = response.data?.booking else {
            throw AeroalAPIError.server(response.error ?? "Failed to update booking.")
        }
        return booking
    }

    func fetchManagerDashboard() async throws -> ManagerDashboard {
        let response: ManagerDashboardResponse = try await post(
            path: "manager_api.php",
            body: managerBody(action: "dashboard")
        )
        guard response.ok, let data = response.data else {
            throw AeroalAPIError.server(response.error ?? "Failed to load dashboard.")
        }
        return data
    }

    func fetchManagerPayments(
        paid: Bool? = nil,
        pnr: String? = nil,
        status: String? = nil
    ) async throws -> [ManagerPayment] {
        var extra: [String: Any] = [:]
        if let paid {
            extra["paid"] = paid
        }
        if let pnr, !pnr.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            extra["pnr"] = pnr.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        if let status, !status.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            extra["status"] = status.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        let response: ManagerPaymentListResponse = try await post(
            path: "manager_api.php",
            body: managerBody(action: "list_payments", extra: extra)
        )
        guard response.ok else {
            throw AeroalAPIError.server(response.error ?? "Failed to load payments.")
        }
        return response.rows ?? []
    }

    func updatePaymentStatus(pnr: String, status: String) async throws {
        let response: APIStatusResponse = try await post(
            path: "manager_api.php",
            body: managerBody(action: "update_payment_status", extra: ["pnr": pnr, "payment_status": status])
        )
        guard response.ok else {
            throw AeroalAPIError.server(response.error ?? "Failed to update payment.")
        }
    }

    func fetchManagerFlights() async throws -> [ManagerFlight] {
        let response: ManagerFlightListResponse = try await post(
            path: "manager_api.php",
            body: managerBody(action: "list_flights")
        )
        guard response.ok else {
            throw AeroalAPIError.server(response.error ?? "Failed to load flights.")
        }
        return response.rows ?? []
    }

    func fetchManagerAccounts(query: String? = nil) async throws -> [ManagerAccount] {
        var extra: [String: Any] = [:]
        if let query, !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            extra["q"] = query.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        let response: ManagerAccountListResponse = try await post(
            path: "manager_api.php",
            body: managerBody(action: "list_accounts", extra: extra)
        )
        guard response.ok else {
            throw AeroalAPIError.server(response.error ?? "Failed to load accounts.")
        }
        return response.rows ?? []
    }

    func fetchManagerAccount(email: String) async throws -> ManagerAccount {
        let response: ManagerAccountResponse = try await post(
            path: "manager_api.php",
            body: managerBody(action: "get_account", extra: ["email": email])
        )
        guard response.ok, let account = response.data?.account else {
            throw AeroalAPIError.server(response.error ?? "Failed to load account.")
        }
        return account
    }

    func awardMiles(email: String, miles: Int, description: String) async throws {
        let response: APIStatusResponse = try await post(
            path: "manager_api.php",
            body: managerBody(action: "loyalty_award_miles", extra: [
                "email": email,
                "miles": miles,
                "description": description
            ])
        )
        guard response.ok else {
            throw AeroalAPIError.server(response.error ?? "Failed to award miles.")
        }
    }

    func setTier(email: String, tierName: String) async throws {
        let response: APIStatusResponse = try await post(
            path: "manager_api.php",
            body: managerBody(action: "loyalty_set_tier", extra: [
                "email": email,
                "tier_name": tierName
            ])
        )
        guard response.ok else {
            throw AeroalAPIError.server(response.error ?? "Failed to update tier.")
        }
    }

    func createFlight(
        origin: String,
        destination: String,
        flightNumber: String,
        departureTime: String,
        arrivalTime: String,
        aircraft: String,
        fares: [String: [String: Int]]
    ) async throws -> ManagerFlight {
        let response: ManagerFlightMutationResponse = try await post(
            path: "manager_api.php",
            body: managerBody(action: "create_flight", extra: [
                "origin": origin,
                "destination": destination,
                "flight_number": flightNumber,
                "departure_time": departureTime,
                "arrival_time": arrivalTime,
                "aircraft": aircraft,
                "fares": fares
            ])
        )
        guard response.ok, let flight = response.data?.flight else {
            throw AeroalAPIError.server(response.error ?? "Failed to create flight.")
        }
        return flight
    }

    func deleteFlight(id: String) async throws {
        let response: APIStatusResponse = try await post(
            path: "manager_api.php",
            body: managerBody(action: "delete_flight", extra: ["id": id])
        )
        guard response.ok else {
            throw AeroalAPIError.server(response.error ?? "Failed to delete flight.")
        }
    }

    func updateFlight(
        id: String,
        origin: String,
        destination: String,
        flightNumber: String,
        departureTime: String,
        arrivalTime: String,
        aircraft: String,
        active: Bool,
        fares: [String: [String: Int]]
    ) async throws -> ManagerFlight {
        let response: ManagerFlightMutationResponse = try await post(
            path: "manager_api.php",
            body: managerBody(action: "update_flight", extra: [
                "id": id,
                "origin": origin,
                "destination": destination,
                "flight_number": flightNumber,
                "departure_time": departureTime,
                "arrival_time": arrivalTime,
                "aircraft": aircraft,
                "active": active,
                "fares": fares
            ])
        )
        guard response.ok, let flight = response.data?.flight else {
            throw AeroalAPIError.server(response.error ?? "Failed to update flight.")
        }
        return flight
    }

    func fetchPromos() async throws -> [PromoCode] {
        let response: ManagerPromoListResponse = try await post(
            path: "manager_api.php",
            body: managerBody(action: "list_promos")
        )
        guard response.ok else {
            throw AeroalAPIError.server(response.error ?? "Failed to load promo codes.")
        }
        return response.rows ?? []
    }

    func createPromo(
        code: String,
        discountType: String,
        discountValue: Double,
        active: Bool,
        maxUses: Int
    ) async throws -> PromoCode {
        let response: PromoMutationResponse = try await post(
            path: "manager_api.php",
            body: managerBody(action: "create_promo", extra: [
                "code": code,
                "discount_type": discountType,
                "discount_value": discountValue,
                "active": active,
                "max_uses": maxUses
            ])
        )
        guard response.ok, let promo = response.data?.promo else {
            throw AeroalAPIError.server(response.error ?? "Failed to create promo.")
        }
        return promo
    }

    func deletePromo(code: String) async throws {
        let response: APIStatusResponse = try await post(
            path: "manager_api.php",
            body: managerBody(action: "delete_promo", extra: ["code": code])
        )
        guard response.ok else {
            throw AeroalAPIError.server(response.error ?? "Failed to delete promo.")
        }
    }

    func updatePromo(
        code: String,
        discountType: String,
        discountValue: Double,
        active: Bool,
        maxUses: Int
    ) async throws -> PromoCode {
        let response: PromoMutationResponse = try await post(
            path: "manager_api.php",
            body: managerBody(action: "update_promo", extra: [
                "code": code,
                "discount_type": discountType,
                "discount_value": discountValue,
                "active": active,
                "max_uses": maxUses
            ])
        )
        guard response.ok, let promo = response.data?.promo else {
            throw AeroalAPIError.server(response.error ?? "Failed to update promo.")
        }
        return promo
    }

    private func post<Response: Decodable>(path: String, body: [String: Any]) async throws -> Response {
        let requestURL = baseURL.appendingPathComponent(path)
        var request = URLRequest(url: requestURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: body, options: [])

        let (data, response) = try await URLSession.shared.data(for: request)
        try ensureHTTP(response, data: data)
        do {
            return try decoder.decode(Response.self, from: data)
        } catch {
            if let snippet = bodySnippet(from: data) {
                throw AeroalAPIError.server("Server returned data in an unexpected format: \(snippet)")
            }
            throw AeroalAPIError.server("Server returned data in an unexpected format.")
        }
    }

    private func ensureHTTP(_ response: URLResponse, data: Data? = nil) throws {
        guard let http = response as? HTTPURLResponse else {
            throw AeroalAPIError.invalidResponse
        }
        guard 200 ..< 300 ~= http.statusCode else {
            if let data,
               let apiError = try? decoder.decode(APIErrorResponse.self, from: data),
               let message = apiError.error,
               !message.isEmpty {
                if let attemptsLeft = apiError.attemptsLeft {
                    throw AeroalAPIError.server("\(message). Attempts left: \(attemptsLeft).")
                }
                throw AeroalAPIError.server(message)
            }
            if let snippet = bodySnippet(from: data) {
                throw AeroalAPIError.server("Request failed with status \(http.statusCode). Response: \(snippet)")
            }
            throw AeroalAPIError.server("Request failed with status \(http.statusCode).")
        }
    }

    private func url(from components: URLComponents?) throws -> URL {
        guard let url = components?.url else {
            throw AeroalAPIError.invalidURL
        }
        return url
    }

    private func managerBody(action: String, extra: [String: Any] = [:]) -> [String: Any] {
        var payload = extra
        payload["action"] = action
        payload["token"] = UserDefaults.standard.string(forKey: "aeroal_account_token") ?? ""
        return payload
    }

    static let apiDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}

@MainActor
final class UserSession: ObservableObject {
    static let shared = UserSession()
    static let managerEmail = "aeroalofficial@gmail.com"

    @Published var currentUser: AccountUser?
    @Published var bookings: [Booking] = []
    @Published var isRestoringSession = false

    private let tokenKey = "aeroal_account_token"
    private let api = AeroalAPIClient.shared

    private(set) var authToken: String? {
        didSet {
            if let authToken {
                UserDefaults.standard.set(authToken, forKey: tokenKey)
            } else {
                UserDefaults.standard.removeObject(forKey: tokenKey)
            }
        }
    }

    private init() {
        authToken = UserDefaults.standard.string(forKey: tokenKey)
        if authToken != nil {
            Task {
                await restoreSession()
            }
        }
    }

    var isAuthenticated: Bool {
        currentUser != nil && authToken != nil
    }

    var isManager: Bool {
        currentUser?.email.lowercased() == Self.managerEmail
    }

    func restoreSession() async {
        guard let token = authToken else { return }
        isRestoringSession = true
        defer { isRestoringSession = false }

        do {
            currentUser = try await api.fetchCurrentUser(token: token)
            bookings = try await api.fetchBookings(token: token)
        } catch {
            clearLocalSession()
        }
    }

    func requestCode(email: String) async throws -> String? {
        try await api.requestLoginCode(email: email)
    }

    func verifyCode(email: String, code: String) async throws {
        let result = try await api.verifyLoginCode(email: email, code: code)
        authToken = result.token
        currentUser = result.user
        bookings = try await api.fetchBookings(token: result.token)
    }

    func refreshBookings() async {
        guard let token = authToken else { return }
        do {
            bookings = try await api.fetchBookings(token: token)
        } catch {
            // Keep the last successful state if refresh fails.
        }
    }

    func linkBooking(pnr: String, lastName: String) async throws {
        guard let token = authToken else {
            throw AeroalAPIError.server("You need to sign in first.")
        }
        _ = try await api.linkBooking(token: token, pnr: pnr, lastName: lastName)
        bookings = try await api.fetchBookings(token: token)
    }

    func logout() async {
        let token = authToken
        clearLocalSession()
        if let token {
            await api.logout(token: token)
        }
    }

    private func clearLocalSession() {
        authToken = nil
        currentUser = nil
        bookings = []
    }
}
