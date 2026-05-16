import SwiftUI
import SafariServices

private enum BookingConstants {
    static let bagUnitRub: Int = 4500
    static let mealUnitRub: Int = 1200
    static let rubToUsd: Double = 0.011
    static let rbxPerUsd: Double = 80
    static let robuxPaymentBaseURL = "https://www.roblox.com/games/122473260164056/AEROAL-Payment-Hub"
}

private struct BookingClientData: Codable, Hashable {
    var seats: [String: String]
    var bags: [String: Int]
    var meals: [String: String]
    var promo: BookingPromo?

    static let empty = BookingClientData(seats: [:], bags: [:], meals: [:], promo: nil)
}

private struct BookingPromo: Codable, Hashable {
    var code: String
    var discountRub: Int

    enum CodingKeys: String, CodingKey {
        case code
        case discountRub = "discount_rub"
    }
}

private struct BookingRoute: Identifiable, Hashable {
    let id = UUID()
    let pnr: String
    let lastName: String
}

struct BookingFlowView: View {
    @EnvironmentObject private var session: UserSession
    @Environment(\.dismiss) private var dismiss

    let offer: BookingOffer

    @State private var fullName: String
    @State private var lastName: String
    @State private var contactEmail: String
    @State private var contactPhone: String
    @State private var note: String
    @State private var promoCode: String
    @State private var appliedPromo: AppliedPromo?
    @State private var clientData: BookingClientData
    @State private var message: String = ""
    @State private var isError: Bool = false
    @State private var isSubmitting: Bool = false
    @State private var route: BookingRoute?

    private let api = AeroalAPIClient.shared

    init(offer: BookingOffer) {
        self.offer = offer
        _fullName = State(initialValue: offer.passengerName)
        _lastName = State(initialValue: offer.lastName)
        _contactEmail = State(initialValue: "")
        _contactPhone = State(initialValue: "")
        _note = State(initialValue: "")
        _promoCode = State(initialValue: "")

        var seats: [String: String] = [:]
        var bags: [String: Int] = [:]
        var meals: [String: String] = [:]
        for i in 1 ... max(1, offer.passengers) {
            let id = "P\(i)"
            seats[id] = ""
            bags[id] = 0
            meals[id] = "Standard"
        }
        _clientData = State(initialValue: BookingClientData(seats: seats, bags: bags, meals: meals, promo: nil))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    flightSummary
                    passengerSection
                    contactsSection
                    extrasSection
                    promoSection
                    priceSection
                    actionSection
                    if !message.isEmpty {
                        Text(message)
                            .font(.footnote)
                            .foregroundStyle(isError ? .red : .secondary)
                    }
                }
                .padding()
            }
            .navigationTitle("Book")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") { dismiss() }
                }
            }
            .navigationDestination(item: $route) { route in
                BookingManageView(pnr: route.pnr, lastName: route.lastName)
            }
            .onAppear {
                if contactEmail.isEmpty {
                    contactEmail = session.currentUser?.email ?? ""
                }
            }
        }
    }

    private var flightSummary: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(offer.flight.origin) -> \(offer.flight.destination)")
                        .font(.title3.bold())
                    Text("\(offer.flight.flightNumber) • \(offer.cabinName)")
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text("\(baseRub) RUB")
                    .font(.headline.monospaced())
            }
            Text("\(timeText(offer.flight.departureTime)) - \(timeText(offer.flight.arrivalTime)) • \(offer.flight.aircraft)")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Text("\(offer.passengers) passenger(s)")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var passengerSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Passenger")
                .font(.headline)
            TextField("Full name", text: $fullName)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)
            TextField("Last name", text: $lastName)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)
            Text("Last name is used to access the booking later, just like on the website.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var contactsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Contacts")
                .font(.headline)
            TextField("Email (optional)", text: $contactEmail)
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)
            TextField("Phone (optional)", text: $contactPhone)
                .keyboardType(.phonePad)
                .textFieldStyle(.roundedBorder)
            TextField("Note (optional)", text: $note, axis: .vertical)
                .lineLimit(3, reservesSpace: true)
                .textFieldStyle(.roundedBorder)
        }
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var extrasSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Add-ons")
                .font(.headline)

            ForEach(passengerIDs, id: \.self) { pid in
                VStack(alignment: .leading, spacing: 10) {
                    Text("Passenger \(pid.dropFirst())")
                        .font(.subheadline.weight(.semibold))

                    Stepper("Bags: \(clientData.bags[pid] ?? 0)", value: bindingBag(pid), in: 0 ... 3)

                    Picker("Meal", selection: bindingMeal(pid)) {
                        Text("Standard").tag("Standard")
                        Text("Vegetarian").tag("Vegetarian")
                        Text("Vegan").tag("Vegan")
                        Text("Kids").tag("Kids")
                        Text("Kosher").tag("Kosher")
                    }
                    .pickerStyle(.menu)

                    TextField("Seat (optional)", text: bindingSeat(pid))
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .textFieldStyle(.roundedBorder)
                }
                .padding(14)
                .background(Color(.tertiarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }

            Text("Bags: \(BookingConstants.bagUnitRub) RUB each. Meals: \(BookingConstants.mealUnitRub) RUB each (non-standard).")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var promoSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Promo code")
                .font(.headline)

            HStack {
                TextField("Code", text: $promoCode)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .textFieldStyle(.roundedBorder)

                Button("Apply") {
                    Task { await applyPromo() }
                }
                .buttonStyle(.bordered)
                .disabled(isSubmitting)
            }

            if let appliedPromo {
                Text("Applied \(appliedPromo.code) (−\(appliedPromo.discountRub) RUB)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var priceSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Price")
                .font(.headline)
            priceRow("Base", baseRub)
            priceRow("Extras", extrasRub)
            priceRow("Discount", -discountRub)
            Divider()
            priceRow("Total", totalRub, bold: true)
        }
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private func priceRow(_ title: String, _ value: Int, bold: Bool = false) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text("\(value) RUB")
                .font(bold ? .headline.monospaced() : .subheadline.monospaced())
        }
    }

    private var actionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                Task { await bookNow() }
            } label: {
                HStack {
                    if isSubmitting {
                        ProgressView()
                            .tint(.white)
                    }
                    Text(isSubmitting ? "Booking..." : "Book now")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .disabled(isSubmitting)

            if !session.isAuthenticated {
                Text("Tip: Sign in to link the booking to your account automatically.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var passengerIDs: [String] {
        (1 ... max(1, offer.passengers)).map { "P\($0)" }
    }

    private var baseRub: Int {
        offer.fare.priceRUB ?? offer.fare.priceConverted ?? 0
    }

    private var extrasRub: Int {
        let bagCount = clientData.bags.values.reduce(0, +)
        let mealCount = clientData.meals.values.filter { $0 != "Standard" && !$0.isEmpty }.count
        return (bagCount * BookingConstants.bagUnitRub) + (mealCount * BookingConstants.mealUnitRub)
    }

    private var discountRub: Int {
        appliedPromo?.discountRub ?? 0
    }

    private var totalRub: Int {
        max(0, baseRub + extrasRub - discountRub)
    }

    private func bindingBag(_ pid: String) -> Binding<Int> {
        Binding(
            get: { clientData.bags[pid] ?? 0 },
            set: { clientData.bags[pid] = $0 }
        )
    }

    private func bindingMeal(_ pid: String) -> Binding<String> {
        Binding(
            get: { clientData.meals[pid] ?? "Standard" },
            set: { clientData.meals[pid] = $0 }
        )
    }

    private func bindingSeat(_ pid: String) -> Binding<String> {
        Binding(
            get: { clientData.seats[pid] ?? "" },
            set: { clientData.seats[pid] = $0 }
        )
    }

    private func applyPromo() async {
        let code = promoCode.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard !code.isEmpty else {
            isError = true
            message = "Enter a promo code."
            return
        }

        isSubmitting = true
        defer { isSubmitting = false }
        do {
            appliedPromo = try await api.applyPromo(code: code, baseRub: baseRub)
            isError = false
            message = "Promo applied."
        } catch {
            appliedPromo = nil
            isError = true
            message = error.localizedDescription
        }
    }

    private func bookNow() async {
        let trimmedFullName = fullName.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        let trimmedLastName = lastName.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()

        guard !trimmedFullName.isEmpty, !trimmedLastName.isEmpty else {
            isError = true
            message = "Enter passenger full name and last name."
            return
        }

        isSubmitting = true
        defer { isSubmitting = false }
        isError = false
        message = ""

        let normalizedOffer = BookingOffer(
            flight: offer.flight,
            cabinName: offer.cabinName,
            fare: offer.fare,
            passengers: offer.passengers,
            passengerName: trimmedFullName,
            lastName: trimmedLastName
        )

        do {
            let pnr = try await api.createBooking(offer: normalizedOffer)
            if let appliedPromo, !appliedPromo.code.isEmpty {
                try? await api.consumePromo(code: appliedPromo.code)
            }

            let data: [String: Any] = [
                "seats": clientData.seats,
                "bags": clientData.bags,
                "meals": clientData.meals,
                "promo": ["code": appliedPromo?.code ?? "", "discount_rub": discountRub]
            ]
            try await api.updateBooking(
                pnr: pnr,
                contactEmail: contactEmail.trimmingCharacters(in: .whitespacesAndNewlines),
                contactPhone: contactPhone.trimmingCharacters(in: .whitespacesAndNewlines),
                note: note.trimmingCharacters(in: .whitespacesAndNewlines),
                extrasRub: extrasRub,
                discountRub: discountRub,
                data: data
            )

            if session.isAuthenticated {
                try? await session.linkBooking(pnr: pnr, lastName: trimmedLastName)
            }

            isError = false
            message = "Booking created. Reference: \(pnr)."
            route = BookingRoute(pnr: pnr, lastName: trimmedLastName)
        } catch {
            isError = true
            message = error.localizedDescription
        }
    }

    private func timeText(_ raw: String) -> String {
        guard let date = ISO8601DateFormatter.api.date(from: raw) ?? ISO8601DateFormatter.fallback.date(from: raw) else {
            return raw
        }
        return date.formatted(date: .abbreviated, time: .shortened)
    }
}

struct BookingManageView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var session: UserSession

    let pnr: String
    let lastName: String

    @State private var booking: Booking?
    @State private var contactEmail: String = ""
    @State private var contactPhone: String = ""
    @State private var note: String = ""
    @State private var promoCode: String = ""
    @State private var appliedPromo: AppliedPromo?
    @State private var clientData: BookingClientData = .empty
    @State private var message: String = ""
    @State private var isError: Bool = false
    @State private var isLoading: Bool = false
    @State private var isSaving: Bool = false
    @State private var isPaySheetPresented: Bool = false

    private let api = AeroalAPIClient.shared

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                contacts
                extras
                promo
                price

                HStack {
                    Button("Save changes") {
                        Task { await saveChanges() }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(isSaving || booking == nil)

                    Button("Pay") {
                        isPaySheetPresented = true
                    }
                    .buttonStyle(.bordered)
                    .disabled(booking == nil)
                }

                if !message.isEmpty {
                    Text(message)
                        .font(.footnote)
                        .foregroundStyle(isError ? .red : .secondary)
                }
            }
            .padding()
        }
        .navigationTitle("Booking")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Refresh") { Task { await load() } }
                    .disabled(isLoading)
            }
        }
        .task {
            await load()
        }
        .sheet(isPresented: $isPaySheetPresented) {
            if let booking {
                PaymentView(pnr: booking.pnr, lastName: booking.lastName, totalRub: booking.totalRub, isPaid: booking.paid) {
                    Task { await load() }
                    Task { await session.refreshBookings() }
                }
            }
        }
    }

    private var passengerIDs: [String] {
        let count = max(1, booking?.passengers ?? 1)
        return (1 ... count).map { "P\($0)" }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(booking?.pnr ?? pnr)
                    .font(.title2.bold().monospaced())
                Spacer()
                Text((booking?.paid ?? false) ? "Paid" : "Pending")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background((booking?.paid ?? false) ? Color.green.opacity(0.15) : Color.orange.opacity(0.15))
                    .clipShape(Capsule())
            }
            if let booking {
                Text("\(booking.origin) -> \(booking.destination)")
                    .font(.headline)
                Text("\(booking.flightNumber) • \(booking.cabin) • \(booking.passengers) pax")
                    .foregroundStyle(.secondary)
                Text("\(timeText(booking.departureTime))")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var contacts: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Contacts")
                .font(.headline)
            TextField("Email (optional)", text: $contactEmail)
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)
            TextField("Phone (optional)", text: $contactPhone)
                .keyboardType(.phonePad)
                .textFieldStyle(.roundedBorder)
            TextField("Note (optional)", text: $note, axis: .vertical)
                .lineLimit(3, reservesSpace: true)
                .textFieldStyle(.roundedBorder)
        }
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var extras: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Add-ons")
                .font(.headline)

            ForEach(passengerIDs, id: \.self) { pid in
                VStack(alignment: .leading, spacing: 10) {
                    Text("Passenger \(pid.dropFirst())")
                        .font(.subheadline.weight(.semibold))
                    Stepper("Bags: \(clientData.bags[pid] ?? 0)", value: bindingBag(pid), in: 0 ... 3)
                    Picker("Meal", selection: bindingMeal(pid)) {
                        Text("Standard").tag("Standard")
                        Text("Vegetarian").tag("Vegetarian")
                        Text("Vegan").tag("Vegan")
                        Text("Kids").tag("Kids")
                        Text("Kosher").tag("Kosher")
                    }
                    .pickerStyle(.menu)
                    TextField("Seat (optional)", text: bindingSeat(pid))
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .textFieldStyle(.roundedBorder)
                }
                .padding(14)
                .background(Color(.tertiarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        }
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var promo: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Promo code")
                .font(.headline)

            HStack {
                TextField("Code", text: $promoCode)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .textFieldStyle(.roundedBorder)

                Button("Apply") {
                    Task { await applyPromo() }
                }
                .buttonStyle(.bordered)
                .disabled(isSaving || booking == nil)
            }

            if let appliedPromo {
                Text("Applied \(appliedPromo.code) (−\(appliedPromo.discountRub) RUB)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var price: some View {
        let base = booking?.baseRub ?? 0
        let discount = appliedPromo?.discountRub ?? (clientData.promo?.discountRub ?? 0)
        let bagCount = clientData.bags.values.reduce(0, +)
        let mealCount = clientData.meals.values.filter { $0 != "Standard" && !$0.isEmpty }.count
        let extras = (bagCount * BookingConstants.bagUnitRub) + (mealCount * BookingConstants.mealUnitRub)
        let total = max(0, base + extras - discount)

        return VStack(alignment: .leading, spacing: 10) {
            Text("Price")
                .font(.headline)
            priceRow("Base", base)
            priceRow("Extras", extras)
            priceRow("Discount", -discount)
            Divider()
            priceRow("Total", total, bold: true)
        }
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private func priceRow(_ title: String, _ value: Int, bold: Bool = false) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text("\(value) RUB")
                .font(bold ? .headline.monospaced() : .subheadline.monospaced())
        }
    }

    private func bindingBag(_ pid: String) -> Binding<Int> {
        Binding(
            get: { clientData.bags[pid] ?? 0 },
            set: { clientData.bags[pid] = $0 }
        )
    }

    private func bindingMeal(_ pid: String) -> Binding<String> {
        Binding(
            get: { clientData.meals[pid] ?? "Standard" },
            set: { clientData.meals[pid] = $0 }
        )
    }

    private func bindingSeat(_ pid: String) -> Binding<String> {
        Binding(
            get: { clientData.seats[pid] ?? "" },
            set: { clientData.seats[pid] = $0 }
        )
    }

    private func load() async {
        isLoading = true
        defer { isLoading = false }
        isError = false
        message = ""

        do {
            let b = try await api.fetchBooking(pnr: pnr, lastName: lastName.isEmpty ? nil : lastName)
            booking = b
            contactEmail = b.contactEmail ?? ""
            contactPhone = b.contactPhone ?? ""
            note = b.note ?? ""
            let parsed = parseClientData(from: b.dataJSON)
            clientData = ensurePassengerKeys(parsed, count: b.passengers)
            if let promo = clientData.promo, !promo.code.isEmpty {
                promoCode = promo.code
                appliedPromo = AppliedPromo(code: promo.code, discountType: "fixed", discountValue: Double(promo.discountRub), discountRub: promo.discountRub)
            }
        } catch {
            isError = true
            message = error.localizedDescription
        }
    }

    private func applyPromo() async {
        guard let booking else { return }
        let code = promoCode.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard !code.isEmpty else {
            isError = true
            message = "Enter a promo code."
            return
        }

        isSaving = true
        defer { isSaving = false }
        do {
            appliedPromo = try await api.applyPromo(code: code, baseRub: booking.baseRub ?? 0)
            isError = false
            message = "Promo applied."
        } catch {
            appliedPromo = nil
            isError = true
            message = error.localizedDescription
        }
    }

    private func saveChanges() async {
        guard let booking else { return }
        isSaving = true
        defer { isSaving = false }
        isError = false
        message = ""

        let bagCount = clientData.bags.values.reduce(0, +)
        let mealCount = clientData.meals.values.filter { $0 != "Standard" && !$0.isEmpty }.count
        let extrasRub = (bagCount * BookingConstants.bagUnitRub) + (mealCount * BookingConstants.mealUnitRub)
        let discountRub = appliedPromo?.discountRub ?? (clientData.promo?.discountRub ?? 0)
        let promoPayload: [String: Any] = ["code": appliedPromo?.code ?? (clientData.promo?.code ?? ""), "discount_rub": discountRub]

        let data: [String: Any] = [
            "seats": clientData.seats,
            "bags": clientData.bags,
            "meals": clientData.meals,
            "promo": promoPayload
        ]

        do {
            try await api.updateBooking(
                pnr: booking.pnr,
                contactEmail: contactEmail.trimmingCharacters(in: .whitespacesAndNewlines),
                contactPhone: contactPhone.trimmingCharacters(in: .whitespacesAndNewlines),
                note: note.trimmingCharacters(in: .whitespacesAndNewlines),
                extrasRub: extrasRub,
                discountRub: discountRub,
                data: data
            )

            // If the server applies totals, reload to get updated price and paid status.
            await load()

            if appliedPromo != nil {
                clientData.promo = BookingPromo(code: appliedPromo?.code ?? "", discountRub: discountRub)
            }

            isError = false
            message = "Saved."
        } catch {
            isError = true
            message = error.localizedDescription
        }
    }

    private func parseClientData(from raw: String?) -> BookingClientData {
        guard let raw, let data = raw.data(using: .utf8) else { return .empty }
        if let decoded = try? JSONDecoder().decode(BookingClientData.self, from: data) {
            return decoded
        }
        guard
            let obj = try? JSONSerialization.jsonObject(with: data),
            let dict = obj as? [String: Any]
        else { return .empty }

        var result = BookingClientData.empty
        if let seats = dict["seats"] as? [String: String] {
            result.seats = seats
        }
        if let bags = dict["bags"] as? [String: Int] {
            result.bags = bags
        } else if let bagsAny = dict["bags"] as? [String: Any] {
            var out: [String: Int] = [:]
            for (k, v) in bagsAny {
                out[k] = Int("\(v)") ?? 0
            }
            result.bags = out
        }
        if let meals = dict["meals"] as? [String: String] {
            result.meals = meals
        }
        if let promo = dict["promo"] as? [String: Any] {
            let code = (promo["code"] as? String) ?? ""
            let discountRub = Int("\(promo["discount_rub"] ?? 0)") ?? 0
            if !code.isEmpty || discountRub != 0 {
                result.promo = BookingPromo(code: code, discountRub: discountRub)
            }
        }
        return result
    }

    private func ensurePassengerKeys(_ data: BookingClientData, count: Int) -> BookingClientData {
        var d = data
        for i in 1 ... max(1, count) {
            let pid = "P\(i)"
            if d.seats[pid] == nil { d.seats[pid] = "" }
            if d.bags[pid] == nil { d.bags[pid] = 0 }
            if d.meals[pid] == nil { d.meals[pid] = "Standard" }
        }
        return d
    }

    private func timeText(_ raw: String) -> String {
        guard let date = ISO8601DateFormatter.api.date(from: raw) ?? ISO8601DateFormatter.fallback.date(from: raw) else {
            return raw
        }
        return date.formatted(date: .abbreviated, time: .shortened)
    }
}

private struct PaymentView: View {
    let pnr: String
    let lastName: String
    let totalRub: Int
    let isPaid: Bool
    let onChanged: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var isPresentingSafari: Bool = false
    @State private var safariURL: URL?
    @State private var message: String = ""
    @State private var isError: Bool = false
    @State private var isWorking: Bool = false
    @State private var cryptoInvoiceID: Int?

    private let api = AeroalAPIClient.shared

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Payment")
                            .font(.title3.bold())
                        Text("Booking \(pnr)")
                            .foregroundStyle(.secondary)
                        Text(isPaid ? "Status: Paid" : "Status: External payment pending")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(isPaid ? .green : .secondary)
                        Text("Total: \(totalRub) RUB")
                            .font(.headline.monospaced())
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 20))

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Crypto (Crypto Bot)")
                            .font(.headline)
                        Button(isWorking ? "Working..." : "Create crypto invoice") {
                            Task { await startCrypto() }
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(isWorking)

                        if let cryptoInvoiceID {
                            Text("Invoice #\(cryptoInvoiceID). We will auto-check payment status.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(16)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 20))

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Robux")
                            .font(.headline)
                        Button("Open Robux payment") {
                            openRobux()
                        }
                        .buttonStyle(.bordered)
                        .disabled(isWorking)
                        Text("This opens an external payment page. After you pay, come back and refresh the booking status.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(16)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 20))

                    if !message.isEmpty {
                        Text(message)
                            .font(.footnote)
                            .foregroundStyle(isError ? .red : .secondary)
                    }
                }
                .padding()
            }
            .navigationTitle("Payment")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(isPresented: $isPresentingSafari) {
                if let safariURL {
                    SafariView(url: safariURL)
                }
            }
        }
    }

    private func startCrypto() async {
        isWorking = true
        defer { isWorking = false }
        isError = false
        message = ""

        let usdAmount = max(0.01, Double(totalRub) * BookingConstants.rubToUsd)
        let returnURL = "https://aeroalaero.com/payment.html?pnr=\(pnr)"
        do {
            let invoice = try await api.createCryptoInvoice(pnr: pnr, amountUSD: Double((usdAmount * 100).rounded() / 100), returnURL: returnURL)
            guard let urlString = invoice.bestPayURL, let url = URL(string: urlString) else {
                throw AeroalAPIError.server("No payment URL returned.")
            }
            cryptoInvoiceID = invoice.invoiceID
            safariURL = url
            isPresentingSafari = true
            message = "Crypto invoice created. Complete payment, then return to the app. Status will sync automatically."
            onChanged()
            if let id = invoice.invoiceID, id > 0 {
                await pollCrypto(invoiceID: id)
            }
        } catch {
            isError = true
            message = error.localizedDescription
        }
    }

    private func pollCrypto(invoiceID: Int) async {
        for _ in 0 ..< 45 {
            try? await Task.sleep(nanoseconds: 8_000_000_000)
            do {
                let result = try await api.syncCryptoPaid(invoiceID: invoiceID, pnr: pnr)
                if result.synced {
                    isError = false
                    message = "Crypto payment confirmed."
                    onChanged()
                    return
                }
            } catch {
                // Keep polling; show errors only if the user retries.
            }
        }
        isError = false
        message = "Invoice is still pending. You can continue later."
    }

    private func openRobux() {
        let usd = max(0.01, Double(totalRub) * BookingConstants.rubToUsd)
        let rbx = Int((usd * BookingConstants.rbxPerUsd).rounded())
        var components = URLComponents(string: BookingConstants.robuxPaymentBaseURL)
        components?.queryItems = [
            URLQueryItem(name: "pnr", value: pnr),
            URLQueryItem(name: "amount_rbx", value: String(rbx)),
            URLQueryItem(name: "amount_usd", value: String(format: "%.2f", usd)),
            URLQueryItem(name: "currency", value: "RBX")
        ]
        guard let url = components?.url else { return }
        safariURL = url
        isPresentingSafari = true
        _Concurrency.Task {
            try? await api.markBookingPaid(pnr: pnr)
            onChanged()
        }
    }
}

private struct SafariView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        SFSafariViewController(url: url)
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}

private extension ISO8601DateFormatter {
    static let api: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()

    static let fallback: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()
}
