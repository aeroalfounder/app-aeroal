import SwiftUI
import UIKit

private enum CabinOption: String, CaseIterable, Identifiable {
    case economy
    case comfort
    case business
    case first

    var id: String { rawValue }

    var title: String {
        switch self {
        case .economy: return "Economy"
        case .comfort: return "Comfort"
        case .business: return "Business"
        case .first: return "First"
        }
    }
}

private struct PresentedBookingFlow: Identifiable {
    let id = UUID()
    let offer: BookingOffer
}

struct HomeView: View {
    @EnvironmentObject private var session: UserSession

    @State private var selectedTab = 0
    @State private var fromQuery = ""
    @State private var toQuery = ""
    @State private var fromSuggestions: [Airport] = []
    @State private var toSuggestions: [Airport] = []
    @State private var selectedFromAirport: Airport?
    @State private var selectedToAirport: Airport?
    @State private var departureDate = Date()
    @State private var passengers = 1
    @State private var passengerFirstName = ""
    @State private var passengerLastName = ""
    @State private var searchResults: [FlightSearchResult] = []
    @State private var isSearching = false
    @State private var searchMessage = ""
    @State private var selectedBooking: Booking?
    @State private var linkPNR = ""
    @State private var linkLastName = ""
    @State private var accountMessage = ""
    @State private var accountError = false
    @State private var isSubmittingLink = false
    @State private var loyaltySummary: LoyaltySummary?
    @State private var loyaltyHistory: [LoyaltyTransaction] = []
    @State private var isLoadingLoyalty = false
    @State private var loyaltyMessage = ""
    @State private var loyaltyError = false
    @State private var presentedBookingFlow: PresentedBookingFlow?
    @State private var managerBookings: [Booking] = []
    @State private var managerDashboard: ManagerDashboard?
    @State private var managerPayments: [ManagerPayment] = []
    @State private var managerFlights: [ManagerFlight] = []
    @State private var managerPromos: [PromoCode] = []
    @State private var isLoadingManagerData = false
    @State private var managerMessage = ""
    @State private var managerError = false
    @State private var selectedManagerBooking: Booking?
    @State private var isMarkingPaidPNR: String?
    @State private var selectedManagerSection = 0
    @State private var managerBookingPNRFilter = ""
    @State private var managerBookingPassengerFilter = ""
    @State private var managerBookingPaidFilter = 0 // 0=All, 1=Paid, 2=Unpaid
    @State private var managerBookingStatusFilter = "All"
    @State private var managerBookingDateFilterEnabled = false
    @State private var managerBookingDateFilter = Date()
    @State private var managerPaymentPNRFilter = ""
    @State private var managerPaymentPaidFilter = 0 // 0=All, 1=Paid, 2=Pending/Unpaid
    @State private var managerPaymentStatusFilter = "All"
    @State private var newFlightOrigin = ""
    @State private var newFlightDestination = ""
    @State private var newFlightNumber = ""
    @State private var newFlightDeparture = ""
    @State private var newFlightArrival = ""
    @State private var newFlightAircraft = ""
    @State private var economyPrice = ""
    @State private var economySeats = ""
    @State private var comfortPrice = ""
    @State private var comfortSeats = ""
    @State private var businessPrice = ""
    @State private var businessSeats = ""
    @State private var firstPrice = ""
    @State private var firstSeats = ""
    @State private var promoCode = ""
    @State private var promoDiscountType = "fixed"
    @State private var promoDiscountValue = ""
    @State private var promoMaxUses = ""
    @State private var promoActive = true
    @State private var managerAccounts: [ManagerAccount] = []
    @State private var managerAccountQuery = ""
    @State private var isLoadingManagerAccounts = false
    @State private var selectedManagerAccount: ManagerAccount?
    @State private var loyaltyTargetEmail = ""
    @State private var loyaltyAwardMiles = ""
    @State private var loyaltyAwardDescription = ""
    @State private var loyaltySelectedTier = "Basic"

    private let api = AeroalAPIClient.shared

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        heroSection
                        searchSection
                        resultsSection
                    }
                    .padding()
                }
                .navigationTitle("AEROAL")
            }
            .tabItem {
                Label("Flights", systemImage: "airplane.departure")
            }
            .tag(0)

            NavigationStack {
                Group {
                    if session.bookings.isEmpty {
                        ContentUnavailableView(
                            "No bookings yet",
                            systemImage: "ticket",
                            description: Text("Link an existing booking or create one from search results.")
                        )
                    } else {
                        List(session.bookings) { booking in
                            BookingRow(booking: booking)
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                                .onTapGesture {
                                    selectedBooking = booking
                                }
                        }
                        .listStyle(.plain)
                        .refreshable {
                            await session.refreshBookings()
                        }
                    }
                }
                .navigationTitle("My Bookings")
            }
            .tabItem {
                Label("Bookings", systemImage: "ticket.fill")
            }
            .tag(1)

            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        accountHeader
                        loyaltySection
                        linkBookingSection
                        supportSection
                    }
                    .padding()
                }
                .refreshable {
                    await session.refreshBookings()
                    await loadLoyalty()
                }
                .navigationTitle("Account")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Log Out") {
                            Task {
                                await session.logout()
                            }
                        }
                    }
                }
            }
            .tabItem {
                Label("Account", systemImage: "person.crop.circle")
            }
            .tag(2)

            if session.isManager {
                NavigationStack {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            managerHeader
                            managerStats
                            managerSectionTabs

                            if selectedManagerSection == 0 {
                                managerBookingsSection
                            } else if selectedManagerSection == 1 {
                                managerPaymentsSection
                            } else if selectedManagerSection == 2 {
                                managerFlightsSection
                            } else if selectedManagerSection == 3 {
                                managerPromosSection
                            } else if selectedManagerSection == 4 {
                                managerAccountsSection
                            } else {
                                managerLoyaltySection
                            }
                        }
                        .padding()
                    }
                    .navigationTitle("Manager")
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button {
                                Task {
                                    await loadManagerBookings()
                                }
                            } label: {
                                if isLoadingManagerData {
                                    ProgressView()
                                } else {
                                    Text("Refresh")
                                }
                            }
                        }
                    }
                }
                .tabItem {
                    Label("Manager", systemImage: "checkmark.shield")
                }
                .tag(3)
            }
        }
        .task {
            if session.bookings.isEmpty {
                await session.refreshBookings()
            }
            if session.isAuthenticated, loyaltySummary == nil {
                await loadLoyalty()
            }
            if session.isManager, managerBookings.isEmpty {
                await loadManagerBookings()
            }
        }
        .task(id: fromQuery) {
            fromSuggestions = await airportSuggestions(for: fromQuery, excluding: selectedFromAirport)
        }
        .task(id: toQuery) {
            toSuggestions = await airportSuggestions(for: toQuery, excluding: selectedToAirport)
        }
        .onChange(of: fromQuery) { _, newValue in
            if selectedFromAirport?.code != normalizedRouteCode(from: newValue) {
                selectedFromAirport = nil
            }
        }
        .onChange(of: toQuery) { _, newValue in
            if selectedToAirport?.code != normalizedRouteCode(from: newValue) {
                selectedToAirport = nil
            }
        }
        .sheet(item: $selectedBooking) { booking in
            BookingDetailsView(booking: booking)
        }
        .sheet(item: $selectedManagerBooking) { booking in
            BookingDetailsView(booking: booking)
        }
        .sheet(item: $presentedBookingFlow, onDismiss: {
            presentedBookingFlow = nil
        }) { item in
            BookingFlowView(offer: item.offer)
                .environmentObject(session)
        }
    }

    private var heroSection: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(
                colors: [Color.accentColor.opacity(0.95), Color.black.opacity(0.85)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(alignment: .leading, spacing: 8) {
                Text("Travel made simple")
                    .font(.headline)
                    .foregroundStyle(.white.opacity(0.85))
                Text("Search flights, manage bookings, and stay connected with AEROAL in one place.")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
                Text("Designed for a smooth and premium travel experience.")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.78))
            }
            .padding(20)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 220)
        .clipShape(RoundedRectangle(cornerRadius: 28))
    }

    private var searchSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Flight Search")
                .font(.title3.bold())

            airportField(
                title: "From",
                text: $fromQuery,
                suggestions: fromSuggestions,
                selected: selectedFromAirport
            ) { airport in
                selectedFromAirport = airport
                fromQuery = airport.code
                fromSuggestions = []
            }

            airportField(
                title: "To",
                text: $toQuery,
                suggestions: toSuggestions,
                selected: selectedToAirport
            ) { airport in
                selectedToAirport = airport
                toQuery = airport.code
                toSuggestions = []
            }

            DatePicker("Departure date", selection: $departureDate, displayedComponents: .date)

            Stepper("Passengers: \(passengers)", value: $passengers, in: 1 ... 6)

            TextField("Passenger first name", text: $passengerFirstName)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)

            TextField("Passenger last name", text: $passengerLastName)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)

            Button {
                Task {
                    await searchFlights()
                }
            } label: {
                HStack {
                    if isSearching {
                        ProgressView()
                            .tint(.white)
                    }
                    Text(isSearching ? "Searching..." : "Search Flights")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .disabled(isSearching)

            if !searchMessage.isEmpty {
                Text(searchMessage)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(18)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }

    private var resultsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Available Flights")
                .font(.title3.bold())

            if searchResults.isEmpty {
                ContentUnavailableView(
                    "Ready when you are",
                    systemImage: "airplane.departure",
                    description: Text("Choose your route and date to view available flights.")
                )
            } else {
                ForEach(searchResults) { flight in
                    FlightCard(
                        flight: flight,
                        passengers: passengers,
                        isDisabled: presentedBookingFlow != nil
                    ) { cabin, fare in
                        let first = passengerFirstName.trimmingCharacters(in: .whitespacesAndNewlines)
                        let last = passengerLastName.trimmingCharacters(in: .whitespacesAndNewlines)
                        let fullName = [first, last].filter { !$0.isEmpty }.joined(separator: " ").uppercased()
                        let lastName = last.uppercased()

                        presentedBookingFlow = PresentedBookingFlow(
                            offer: BookingOffer(
                                flight: flight,
                                cabinName: cabin.title,
                                fare: fare,
                                passengers: passengers,
                                passengerName: fullName,
                                lastName: lastName
                            )
                        )
                    }
                }
            }
        }
    }

    private var accountHeader: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(session.currentUser?.title ?? "Unknown account")
                .font(.title3.bold())
            Text(session.currentUser?.email ?? "")
                .foregroundStyle(.secondary)
            Text("Your personal space for bookings, travel details, and support.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }

    private var loyaltySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text("Loyalty")
                    .font(.title3.bold())
                Spacer()
                Button("Refresh") {
                    Task { await loadLoyalty() }
                }
                .buttonStyle(.bordered)
                .disabled(isLoadingLoyalty || !session.isAuthenticated)
            }

            if isLoadingLoyalty {
                ProgressView()
            }

            if !loyaltyMessage.isEmpty {
                Text(loyaltyMessage)
                    .font(.footnote)
                    .foregroundStyle(loyaltyError ? .red : .secondary)
            }

            if let loyaltySummary, loyaltySummary.enabled {
                loyaltyCard(summary: loyaltySummary)

                if loyaltyHistory.isEmpty {
                    ContentUnavailableView(
                        "No activity yet",
                        systemImage: "clock",
                        description: Text("Miles activity will appear here as you fly with AEROAL.")
                    )
                } else {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Recent activity")
                            .font(.headline)
                        ForEach(loyaltyHistory.prefix(10)) { item in
                            loyaltyRow(item)
                            if item.id != loyaltyHistory.prefix(10).last?.id {
                                Divider()
                            }
                        }
                    }
                    .padding(16)
                    .background(Color(.tertiarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                }
            } else {
                ContentUnavailableView(
                    "Loyalty is not enabled",
                    systemImage: "star",
                    description: Text("This section becomes available when loyalty is enabled for your account.")
                )
            }
        }
        .padding(18)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }

    private func loyaltyCard(summary: LoyaltySummary) -> some View {
        let (start, end) = tierGradient(for: summary.tierName)
        let progress = tierProgress(for: summary.milesLifetime)

        return VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("AEROAL Loyalty")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.85))
                    Text(summary.tierName)
                        .font(.headline)
                        .foregroundStyle(.white)
                    if let number = summary.loyaltyNumber, !number.isEmpty {
                        HStack(spacing: 10) {
                            Text("Member \(number)")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.85))
                            Button("Copy") {
                                UIPasteboard.general.string = number
                                loyaltyError = false
                                loyaltyMessage = "Member number copied."
                            }
                            .buttonStyle(.bordered)
                            .tint(.white.opacity(0.95))
                        }
                    }
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(summary.milesBalance)")
                        .font(.title.bold())
                        .foregroundStyle(.white)
                    Text("Miles")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                if let next = progress.nextTierName {
                    Text("\(progress.milesToNext) miles to \(next)")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                } else {
                    Text("Top tier reached")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                }

                ProgressView(value: progress.progress)
                    .tint(.white)
                    .background(.white.opacity(0.25))
                    .clipShape(Capsule())
            }

            HStack {
                Text("Lifetime \(summary.milesLifetime)")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.85))
                Spacer()
            }
        }
        .padding(16)
        .background(
            LinearGradient(colors: [start, end], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private func loyaltyRow(_ item: LoyaltyTransaction) -> some View {
        let miles = item.miles
        let isEarn = (item.type ?? "").lowercased() == "earn" || miles >= 0
        let sign = isEarn ? "+" : ""
        let title = (item.description?.isEmpty == false) ? (item.description ?? "") : (item.transactionKey ?? "Loyalty transaction")
        let subtitle = (item.bookingPNR?.isEmpty == false) ? "PNR \(item.bookingPNR ?? "")" : (item.createdAt ?? "")

        return HStack(alignment: .top, spacing: 12) {
            Image(systemName: isEarn ? "star.circle.fill" : "minus.circle.fill")
                .foregroundStyle(isEarn ? .green : .orange)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                if !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            Text("\(sign)\(miles)")
                .font(.headline.monospaced())
                .foregroundStyle(isEarn ? .green : .orange)
        }
    }

    private func tierGradient(for tier: String) -> (Color, Color) {
        switch tier.lowercased() {
        case "silver":
            return (Color(red: 0.45, green: 0.48, blue: 0.55), Color(red: 0.78, green: 0.81, blue: 0.86))
        case "gold":
            return (Color(red: 0.78, green: 0.56, blue: 0.10), Color(red: 0.98, green: 0.86, blue: 0.45))
        case "platinum":
            return (Color(red: 0.15, green: 0.18, blue: 0.24), Color(red: 0.45, green: 0.50, blue: 0.62))
        default:
            return (Color(red: 0.10, green: 0.35, blue: 0.20), Color(red: 0.15, green: 0.65, blue: 0.35))
        }
    }

    private struct TierProgress {
        let progress: Double
        let milesToNext: Int
        let nextTierName: String?
    }

    private func tierProgress(for lifetimeMiles: Int) -> TierProgress {
        let miles = max(0, lifetimeMiles)
        if miles < 10_000 {
            return TierProgress(progress: Double(miles) / 10_000.0, milesToNext: 10_000 - miles, nextTierName: "Silver")
        }
        if miles < 25_000 {
            return TierProgress(progress: Double(miles - 10_000) / 15_000.0, milesToNext: 25_000 - miles, nextTierName: "Gold")
        }
        if miles < 50_000 {
            return TierProgress(progress: Double(miles - 25_000) / 25_000.0, milesToNext: 50_000 - miles, nextTierName: "Platinum")
        }
        return TierProgress(progress: 1.0, milesToNext: 0, nextTierName: nil)
    }

    private var linkBookingSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Link Existing Booking")
                .font(.title3.bold())

            TextField("PNR", text: $linkPNR)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)

            TextField("Last Name", text: $linkLastName)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)

            Button {
                Task {
                    await linkBooking()
                }
            } label: {
                HStack {
                    if isSubmittingLink {
                        ProgressView()
                    }
                    Text(isSubmittingLink ? "Linking..." : "Link Booking")
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(isSubmittingLink)

            if !accountMessage.isEmpty {
                Text(accountMessage)
                    .font(.footnote)
                    .foregroundStyle(accountError ? .red : .secondary)
            }
        }
        .padding(18)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }

    private var supportSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Support")
                .font(.title3.bold())
            Label("info@aeroalaero.com", systemImage: "envelope")
            Label("support@aeroalaero.com", systemImage: "questionmark.circle")
            Label("@aeroalaero on Telegram", systemImage: "paperplane")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }

    private var managerHeader: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Verified AEROAL Manager Certificate")
                .font(.headline)
                .foregroundStyle(.green)
            Text("Manager")
                .font(.largeTitle.bold())
            Text("Access to booking oversight, payment controls, and operations tools.")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color.green.opacity(0.35), lineWidth: 1)
        )
    }

    private var managerStats: some View {
        let total = managerDashboard?.totals.bookings ?? managerBookings.count
        let paid = managerDashboard?.totals.paidBookings ?? managerBookings.filter(\.paid).count
        let pending = managerDashboard?.totals.unpaidBookings ?? max(0, total - paid)
        let revenue = managerDashboard?.totals.revenueRub ?? 0

        return HStack(spacing: 12) {
            managerStatCard(title: "All Bookings", value: "\(total)")
            managerStatCard(title: "Paid", value: "\(paid)")
            managerStatCard(title: "Pending", value: "\(pending)")
            managerStatCard(title: "Revenue", value: "\(revenue)")
        }
    }

    private var managerSectionTabs: some View {
        let items: [(Int, String, String)] = [
            (0, "Bookings", "ticket.fill"),
            (1, "Payments", "creditcard.fill"),
            (2, "Flights", "airplane"),
            (3, "Promos", "ticket"),
            (4, "Accounts", "person.2.fill"),
            (5, "Loyalty", "star.fill")
        ]

        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(items, id: \.0) { tag, title, icon in
                    Button {
                        selectedManagerSection = tag
                    } label: {
                        Label(title, systemImage: icon)
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(selectedManagerSection == tag ? Color.accentColor.opacity(0.18) : Color(.secondarySystemBackground))
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 2)
        }
    }

    private func managerStatCard(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title.bold())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var managerBookingsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("All Bookings & Payments")
                    .font(.title3.bold())
                Spacer()
            }

            managerBookingFilters

            if !managerMessage.isEmpty {
                Text(managerMessage)
                    .font(.footnote)
                    .foregroundStyle(managerError ? .red : .secondary)
            }

            if managerBookings.isEmpty {
                ContentUnavailableView(
                    "No bookings available",
                    systemImage: "tray",
                    description: Text("Manager data will appear here after refresh.")
                )
            } else {
                ForEach(managerBookings) { booking in
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(booking.pnr)
                                    .font(.headline.monospaced())
                                Text("\(booking.origin) -> \(booking.destination)")
                                    .font(.subheadline)
                                Text("\(booking.passengerName) • \(booking.totalRub) RUB")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(booking.paid ? "Paid" : "Pending")
                                .font(.caption.bold())
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(booking.paid ? Color.green.opacity(0.15) : Color.orange.opacity(0.15))
                                .clipShape(Capsule())
                        }

                        HStack {
                            Button("Details") {
                                selectedManagerBooking = booking
                            }
                            .buttonStyle(.bordered)

                            Spacer()

                            if booking.paid {
                                Label("Payment Confirmed", systemImage: "checkmark.circle.fill")
                                    .font(.footnote)
                                    .foregroundStyle(.green)
                            } else {
                                Button {
                                    Task {
                                        await markBookingPaid(booking)
                                    }
                                } label: {
                                    if isMarkingPaidPNR == booking.pnr {
                                        ProgressView()
                                    } else {
                                        Text("Mark Paid")
                                    }
                                }
                                .buttonStyle(.borderedProminent)
                                .disabled(isMarkingPaidPNR != nil)
                            }
                        }
                    }
                    .padding(16)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                }
            }
        }
    }

    private var managerFlightsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Flight Operations")
                .font(.title3.bold())
            flightForm

            if managerFlights.isEmpty {
                ContentUnavailableView(
                    "No flights yet",
                    systemImage: "airplane.circle",
                    description: Text("Create a new flight or refresh the manager data.")
                )
            } else {
                ForEach(managerFlights) { flight in
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(flight.flightNumber)
                                    .font(.headline.monospaced())
                                Text("\(flight.origin) -> \(flight.destination)")
                                Text("\(flight.departureTime) • \(flight.aircraft)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(flight.active ? "Active" : "Inactive")
                                .font(.caption.bold())
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(flight.active ? Color.green.opacity(0.15) : Color.gray.opacity(0.15))
                                .clipShape(Capsule())
                        }

                        Text("Economy \(flight.fares.economy.priceRub) / \(flight.fares.economy.left) seats • Business \(flight.fares.business.priceRub) / \(flight.fares.business.left) seats")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        HStack {
                            Spacer()
                            Button(role: .destructive) {
                                Task {
                                    await deleteFlight(flight)
                                }
                            } label: {
                                Text("Delete Flight")
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                    .padding(16)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }

    private var managerPaymentsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Payments")
                .font(.title3.bold())

            managerPaymentFilters

            if managerPayments.isEmpty {
                ContentUnavailableView(
                    "No payments available",
                    systemImage: "creditcard",
                    description: Text("Payment records will appear here.")
                )
            } else {
                ForEach(managerPayments) { payment in
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(payment.paymentID)
                                    .font(.headline.monospaced())
                                Text(payment.passengerName)
                                Text("\(payment.amountRub) \(payment.currency)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(payment.paymentStatus.capitalized)
                                .font(.caption.bold())
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(payment.paid ? Color.green.opacity(0.15) : Color.orange.opacity(0.15))
                                .clipShape(Capsule())
                        }

                        HStack {
                            Button("Mark Paid") {
                                Task {
                                    await updatePaymentStatus(payment.pnr, status: "paid")
                                }
                            }
                            .buttonStyle(.borderedProminent)

                            Button("Set Pending") {
                                Task {
                                    await updatePaymentStatus(payment.pnr, status: "pending")
                                }
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                    .padding(16)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                }
            }
        }
    }

    private var managerBookingFilters: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Filters")
                .font(.headline)

            TextField("PNR contains...", text: $managerBookingPNRFilter)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)

            TextField("Passenger contains...", text: $managerBookingPassengerFilter)
                .textFieldStyle(.roundedBorder)

            HStack {
                Text("Paid")
                    .frame(width: 70, alignment: .leading)
                Picker("Paid", selection: $managerBookingPaidFilter) {
                    Text("All").tag(0)
                    Text("Paid").tag(1)
                    Text("Unpaid").tag(2)
                }
                .pickerStyle(.segmented)
            }

            HStack {
                Text("Status")
                    .frame(width: 70, alignment: .leading)
                Picker("Status", selection: $managerBookingStatusFilter) {
                    Text("All").tag("All")
                    Text("confirmed").tag("confirmed")
                    Text("paid").tag("paid")
                    Text("cancelled").tag("cancelled")
                    Text("refunded").tag("refunded")
                }
                .pickerStyle(.menu)
            }

            Toggle("Filter by date", isOn: $managerBookingDateFilterEnabled)
            if managerBookingDateFilterEnabled {
                DatePicker("Departure date", selection: $managerBookingDateFilter, displayedComponents: .date)
                    .datePickerStyle(.compact)
            }

            HStack {
                Button("Apply") {
                    Task { await applyManagerBookingFilters() }
                }
                .buttonStyle(.borderedProminent)

                Button("Clear") {
                    clearManagerBookingFilters()
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(16)
        .background(Color(.tertiarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var managerPaymentFilters: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Filters")
                .font(.headline)

            TextField("PNR contains...", text: $managerPaymentPNRFilter)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)

            HStack {
                Text("Paid")
                    .frame(width: 70, alignment: .leading)
                Picker("Paid", selection: $managerPaymentPaidFilter) {
                    Text("All").tag(0)
                    Text("Paid").tag(1)
                    Text("Pending").tag(2)
                }
                .pickerStyle(.segmented)
            }

            HStack {
                Text("Status")
                    .frame(width: 70, alignment: .leading)
                Picker("Status", selection: $managerPaymentStatusFilter) {
                    Text("All").tag("All")
                    Text("confirmed").tag("confirmed")
                    Text("paid").tag("paid")
                    Text("cancelled").tag("cancelled")
                    Text("refunded").tag("refunded")
                }
                .pickerStyle(.menu)
            }

            HStack {
                Button("Apply") {
                    Task { await applyManagerPaymentFilters() }
                }
                .buttonStyle(.borderedProminent)

                Button("Clear") {
                    clearManagerPaymentFilters()
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(16)
        .background(Color(.tertiarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var managerPromosSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Promo Codes")
                .font(.title3.bold())

            promoForm

            if managerPromos.isEmpty {
                ContentUnavailableView(
                    "No promo codes",
                    systemImage: "ticket",
                    description: Text("Create a promo code to get started.")
                )
            } else {
                ForEach(managerPromos) { promo in
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(promo.code)
                                    .font(.headline.monospaced())
                                Text("\(promo.discountType.capitalized) • \(promo.discountValue, specifier: "%.2f")")
                                Text(promo.maxUses == 0 ? "Used \(promo.usedCount) / Unlimited" : "Used \(promo.usedCount) / \(promo.maxUses)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(promo.active ? "Active" : "Inactive")
                                .font(.caption.bold())
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(promo.active ? Color.green.opacity(0.15) : Color.gray.opacity(0.15))
                                .clipShape(Capsule())
                        }

                        HStack {
                            Spacer()
                            Button(role: .destructive) {
                                Task {
                                    await deletePromo(promo.code)
                                }
                            } label: {
                                Text("Deactivate")
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                    .padding(16)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                }
            }
        }
    }

    private var managerAccountsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Accounts")
                .font(.title3.bold())

            if !managerMessage.isEmpty {
                Text(managerMessage)
                    .font(.footnote)
                    .foregroundStyle(managerError ? .red : .secondary)
            }

            TextField("Search by email (optional)", text: $managerAccountQuery)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)

            HStack {
                Button {
                    Task { await loadManagerAccounts(query: managerAccountQuery) }
                } label: {
                    if isLoadingManagerAccounts {
                        ProgressView()
                    } else {
                        Text("Search")
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(isLoadingManagerAccounts)

                Button("Load All") {
                    Task { await loadManagerAccounts(query: nil) }
                }
                .buttonStyle(.bordered)
                .disabled(isLoadingManagerAccounts)
            }

            if managerAccounts.isEmpty {
                ContentUnavailableView(
                    "No accounts loaded",
                    systemImage: "person.2",
                    description: Text("Search by email or load all accounts from the server.")
                )
            } else {
                ForEach(managerAccounts) { account in
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(account.email)
                                    .font(.headline)
                                if let name = account.displayName, !name.isEmpty {
                                    Text(name)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            Text(account.tierName ?? "Basic")
                                .font(.caption.bold())
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Color(.tertiarySystemBackground))
                                .clipShape(Capsule())
                        }

                        HStack {
                            Text("Miles: \(account.milesBalance ?? 0)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Button("Details") {
                                selectedManagerAccount = account
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                    .padding(16)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                }
            }
        }
        .sheet(item: $selectedManagerAccount) { account in
            managerAccountDetailsSheet(account)
        }
    }

    private func managerAccountDetailsSheet(_ account: ManagerAccount) -> some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(account.email)
                        .font(.title3.bold())
                    if let name = account.displayName, !name.isEmpty {
                        Text(name)
                            .foregroundStyle(.secondary)
                    }
                    Divider()
                    Text("Tier: \(account.tierName ?? "Basic")")
                    Text("Miles balance: \(account.milesBalance ?? 0)")
                    Text("Miles lifetime: \(account.milesLifetime ?? 0)")
                    if let number = account.loyaltyNumber, !number.isEmpty {
                        Text("Loyalty number: \(number)")
                    }
                    if let role = account.role, !role.isEmpty {
                        Text("Role: \(role)")
                    }

                    Button("Prepare Loyalty Update") {
                        loyaltyTargetEmail = account.email
                        loyaltySelectedTier = account.tierName ?? "Basic"
                        selectedManagerSection = 5
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
            }
            .navigationTitle("Account")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        selectedManagerAccount = nil
                    }
                }
            }
        }
    }

    private var managerLoyaltySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Loyalty")
                .font(.title3.bold())
            Text("Use this panel to award miles and manage tiers. If the server does not support these actions yet, it will return an error.")
                .font(.footnote)
                .foregroundStyle(.secondary)

            if !managerMessage.isEmpty {
                Text(managerMessage)
                    .font(.footnote)
                    .foregroundStyle(managerError ? .red : .secondary)
            }

            TextField("Account email", text: $loyaltyTargetEmail)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)

            VStack(alignment: .leading, spacing: 10) {
                Text("Award miles")
                    .font(.headline)
                TextField("Miles (e.g. 500)", text: $loyaltyAwardMiles)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)
                TextField("Description (optional)", text: $loyaltyAwardDescription)
                    .textFieldStyle(.roundedBorder)
                Button("Award Miles") {
                    Task { await awardMiles() }
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(16)
            .background(Color(.tertiarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 20))

            VStack(alignment: .leading, spacing: 10) {
                Text("Tier and card")
                    .font(.headline)
                Picker("Tier", selection: $loyaltySelectedTier) {
                    Text("Basic").tag("Basic")
                    Text("Silver").tag("Silver")
                    Text("Gold").tag("Gold")
                    Text("Platinum").tag("Platinum")
                }
                .pickerStyle(.segmented)

                Button("Set Tier") {
                    Task { await setTier() }
                }
                .buttonStyle(.bordered)
            }
            .padding(16)
            .background(Color(.tertiarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 20))
        }
    }

    private var flightForm: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Create Flight")
                .font(.headline)
            TextField("Origin", text: $newFlightOrigin).textFieldStyle(.roundedBorder)
            TextField("Destination", text: $newFlightDestination).textFieldStyle(.roundedBorder)
            TextField("Flight Number", text: $newFlightNumber).textFieldStyle(.roundedBorder)
            TextField("Departure Time (YYYY-MM-DD HH:MM:SS)", text: $newFlightDeparture).textFieldStyle(.roundedBorder)
            TextField("Arrival Time (YYYY-MM-DD HH:MM:SS)", text: $newFlightArrival).textFieldStyle(.roundedBorder)
            TextField("Aircraft", text: $newFlightAircraft).textFieldStyle(.roundedBorder)
            fareInputs
            Button("Create Flight") {
                Task {
                    await createFlight()
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(16)
        .background(Color(.tertiarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var fareInputs: some View {
        VStack(spacing: 8) {
            fareRow(title: "Economy", price: $economyPrice, seats: $economySeats)
            fareRow(title: "Comfort", price: $comfortPrice, seats: $comfortSeats)
            fareRow(title: "Business", price: $businessPrice, seats: $businessSeats)
            fareRow(title: "First", price: $firstPrice, seats: $firstSeats)
        }
    }

    private func fareRow(title: String, price: Binding<String>, seats: Binding<String>) -> some View {
        HStack {
            Text(title)
                .frame(width: 80, alignment: .leading)
            TextField("Price", text: price)
                .keyboardType(.numberPad)
                .textFieldStyle(.roundedBorder)
            TextField("Seats", text: seats)
                .keyboardType(.numberPad)
                .textFieldStyle(.roundedBorder)
        }
    }

    private var promoForm: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Create Promo")
                .font(.headline)
            TextField("Code", text: $promoCode)
                .textInputAutocapitalization(.characters)
                .textFieldStyle(.roundedBorder)
            Picker("Discount Type", selection: $promoDiscountType) {
                Text("Fixed").tag("fixed")
                Text("Percent").tag("percent")
            }
            .pickerStyle(.segmented)
            TextField("Discount Value", text: $promoDiscountValue)
                .keyboardType(.decimalPad)
                .textFieldStyle(.roundedBorder)
            TextField("Max Uses (0 = unlimited)", text: $promoMaxUses)
                .keyboardType(.numberPad)
                .textFieldStyle(.roundedBorder)
            Toggle("Active", isOn: $promoActive)
            Button("Create Promo") {
                Task {
                    await createPromo()
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(16)
        .background(Color(.tertiarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private func airportField(
        title: String,
        text: Binding<String>,
        suggestions: [Airport],
        selected: Airport?,
        onSelect: @escaping (Airport) -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField(title, text: text)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)

            if let selected {
                Text("\(selected.code) - \(selected.city), \(selected.name)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if !suggestions.isEmpty {
                VStack(spacing: 0) {
                    ForEach(suggestions) { airport in
                        Button {
                            onSelect(airport)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(airport.displayText)
                                    .foregroundStyle(.primary)
                                Text(airport.subtitle)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 10)
                        }
                        if airport.id != suggestions.last?.id {
                            Divider()
                        }
                    }
                }
                .padding(.horizontal, 12)
                .background(Color(.tertiarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        }
    }

    private func airportSuggestions(for query: String, excluding selected: Airport?) async -> [Airport] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 2 else { return [] }
        if trimmed.uppercased() == selected?.code {
            return []
        }
        return (try? await api.fetchAirports(query: trimmed)) ?? []
    }

    private func searchFlights() async {
        let fromCode = selectedFromAirport?.code ?? normalizedRouteCode(from: fromQuery)
        let toCode = selectedToAirport?.code ?? normalizedRouteCode(from: toQuery)

        guard fromCode.count == 3, toCode.count == 3 else {
            searchMessage = "Please choose valid airports to continue."
            return
        }

        isSearching = true
        defer { isSearching = false }

        do {
            searchResults = try await api.searchFlights(from: fromCode, to: toCode, date: departureDate)
            searchMessage = searchResults.isEmpty ? "No flights are available for this date." : "\(searchResults.count) flight(s) found."
        } catch {
            searchResults = []
            searchMessage = error.localizedDescription
        }
    }

    private func linkBooking() async {
        accountMessage = ""
        accountError = false
        isSubmittingLink = true
        defer { isSubmittingLink = false }

        do {
            try await session.linkBooking(
                pnr: linkPNR.trimmingCharacters(in: .whitespacesAndNewlines).uppercased(),
                lastName: linkLastName.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
            )
            accountMessage = "Your booking has been added to your account."
            linkPNR = ""
            linkLastName = ""
        } catch {
            accountError = true
            accountMessage = error.localizedDescription
        }
    }

    private func loadLoyalty() async {
        guard let token = session.authToken else {
            loyaltySummary = nil
            loyaltyHistory = []
            loyaltyMessage = ""
            loyaltyError = false
            return
        }

        isLoadingLoyalty = true
        loyaltyMessage = ""
        loyaltyError = false
        defer { isLoadingLoyalty = false }

        do {
            let result = try await api.fetchLoyaltyHistory(token: token, limit: 100)
            loyaltySummary = result.loyalty
            loyaltyHistory = result.rows
        } catch {
            loyaltyError = true
            loyaltyMessage = error.localizedDescription
        }
    }

    private func loadManagerBookings() async {
        guard session.isManager else { return }
        isLoadingManagerData = true
        managerError = false
        defer { isLoadingManagerData = false }

        do {
            async let dashboard = api.fetchManagerDashboard()
            async let bookings = api.fetchManagerBookings()
            async let payments = api.fetchManagerPayments()
            async let flights = api.fetchManagerFlights()
            async let promos = api.fetchPromos()

            managerDashboard = try await dashboard
            managerBookings = try await bookings
            managerPayments = try await payments
            managerFlights = try await flights
            managerPromos = try await promos
            managerMessage = "\(managerBookings.count) booking(s) loaded."
        } catch {
            managerError = true
            managerMessage = error.localizedDescription
        }
    }

    private func clearManagerBookingFilters() {
        managerBookingPNRFilter = ""
        managerBookingPassengerFilter = ""
        managerBookingPaidFilter = 0
        managerBookingStatusFilter = "All"
        managerBookingDateFilterEnabled = false
        managerBookingDateFilter = Date()
    }

    private func applyManagerBookingFilters() async {
        guard session.isManager else { return }
        isLoadingManagerData = true
        managerError = false
        defer { isLoadingManagerData = false }

        let paid: Bool? = {
            switch managerBookingPaidFilter {
            case 1: return true
            case 2: return false
            default: return nil
            }
        }()

        let status = (managerBookingStatusFilter == "All") ? nil : managerBookingStatusFilter
        let date = managerBookingDateFilterEnabled ? AeroalAPIClient.apiDateFormatter.string(from: managerBookingDateFilter) : nil

        do {
            managerBookings = try await api.fetchManagerBookings(
                pnr: managerBookingPNRFilter,
                status: status,
                paid: paid,
                passengerName: managerBookingPassengerFilter,
                date: date
            )
            managerMessage = "\(managerBookings.count) booking(s) matched."
        } catch {
            managerError = true
            managerMessage = error.localizedDescription
        }
    }

    private func clearManagerPaymentFilters() {
        managerPaymentPNRFilter = ""
        managerPaymentPaidFilter = 0
        managerPaymentStatusFilter = "All"
    }

    private func applyManagerPaymentFilters() async {
        guard session.isManager else { return }
        isLoadingManagerData = true
        managerError = false
        defer { isLoadingManagerData = false }

        let paid: Bool? = {
            switch managerPaymentPaidFilter {
            case 1: return true
            case 2: return false
            default: return nil
            }
        }()

        let status = (managerPaymentStatusFilter == "All") ? nil : managerPaymentStatusFilter

        do {
            managerPayments = try await api.fetchManagerPayments(
                paid: paid,
                pnr: managerPaymentPNRFilter,
                status: status
            )
            managerMessage = "\(managerPayments.count) payment(s) matched."
        } catch {
            managerError = true
            managerMessage = error.localizedDescription
        }
    }

    private func loadManagerAccounts(query: String?) async {
        guard session.isManager else { return }
        isLoadingManagerAccounts = true
        managerError = false
        defer { isLoadingManagerAccounts = false }

        do {
            managerAccounts = try await api.fetchManagerAccounts(query: query)
            managerMessage = "\(managerAccounts.count) account(s) loaded."
        } catch {
            managerError = true
            managerMessage = error.localizedDescription
        }
    }

    private func awardMiles() async {
        guard session.isManager else { return }
        let email = loyaltyTargetEmail.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !email.isEmpty else {
            managerError = true
            managerMessage = "Enter an account email."
            return
        }
        let miles = Int(loyaltyAwardMiles.trimmingCharacters(in: .whitespacesAndNewlines)) ?? 0
        guard miles != 0 else {
            managerError = true
            managerMessage = "Miles must be a non-zero number."
            return
        }
        let desc = loyaltyAwardDescription.trimmingCharacters(in: .whitespacesAndNewlines)

        do {
            try await api.awardMiles(email: email, miles: miles, description: desc)
            managerError = false
            managerMessage = "Miles awarded to \(email)."
            loyaltyAwardMiles = ""
            loyaltyAwardDescription = ""
            await loadManagerAccounts(query: managerAccountQuery)
        } catch {
            managerError = true
            managerMessage = error.localizedDescription
        }
    }

    private func setTier() async {
        guard session.isManager else { return }
        let email = loyaltyTargetEmail.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !email.isEmpty else {
            managerError = true
            managerMessage = "Enter an account email."
            return
        }
        do {
            try await api.setTier(email: email, tierName: loyaltySelectedTier)
            managerError = false
            managerMessage = "Tier updated for \(email)."
            await loadManagerAccounts(query: managerAccountQuery)
        } catch {
            managerError = true
            managerMessage = error.localizedDescription
        }
    }

    private func markBookingPaid(_ booking: Booking) async {
        managerError = false
        isMarkingPaidPNR = booking.pnr
        defer { isMarkingPaidPNR = nil }

        do {
            try await api.markManagerBookingPaid(pnr: booking.pnr)
            managerMessage = "Payment confirmed for \(booking.pnr)."
            await loadManagerBookings()
            await session.refreshBookings()
        } catch {
            managerError = true
            managerMessage = error.localizedDescription
        }
    }

    private func updatePaymentStatus(_ pnr: String, status: String) async {
        do {
            try await api.updatePaymentStatus(pnr: pnr, status: status)
            managerMessage = "Payment updated for \(pnr)."
            await loadManagerBookings()
        } catch {
            managerError = true
            managerMessage = error.localizedDescription
        }
    }

    private func createFlight() async {
        do {
            _ = try await api.createFlight(
                origin: newFlightOrigin.uppercased(),
                destination: newFlightDestination.uppercased(),
                flightNumber: newFlightNumber,
                departureTime: newFlightDeparture,
                arrivalTime: newFlightArrival,
                aircraft: newFlightAircraft,
                fares: flightFarePayload()
            )
            managerMessage = "Flight created successfully."
            clearFlightForm()
            await loadManagerBookings()
        } catch {
            managerError = true
            managerMessage = error.localizedDescription
        }
    }

    private func deleteFlight(_ flight: ManagerFlight) async {
        do {
            try await api.deleteFlight(id: flight.id)
            managerMessage = "Flight removed."
            await loadManagerBookings()
        } catch {
            managerError = true
            managerMessage = error.localizedDescription
        }
    }

    private func createPromo() async {
        do {
            _ = try await api.createPromo(
                code: promoCode.uppercased(),
                discountType: promoDiscountType,
                discountValue: Double(promoDiscountValue) ?? 0,
                active: promoActive,
                maxUses: Int(promoMaxUses) ?? 0
            )
            managerMessage = "Promo created successfully."
            clearPromoForm()
            await loadManagerBookings()
        } catch {
            managerError = true
            managerMessage = error.localizedDescription
        }
    }

    private func deletePromo(_ code: String) async {
        do {
            try await api.deletePromo(code: code)
            managerMessage = "Promo deactivated."
            await loadManagerBookings()
        } catch {
            managerError = true
            managerMessage = error.localizedDescription
        }
    }

    private func flightFarePayload() -> [String: [String: Int]] {
        [
            "economy": ["price_rub": Int(economyPrice) ?? 0, "left": Int(economySeats) ?? 0],
            "comfort": ["price_rub": Int(comfortPrice) ?? 0, "left": Int(comfortSeats) ?? 0],
            "business": ["price_rub": Int(businessPrice) ?? 0, "left": Int(businessSeats) ?? 0],
            "first": ["price_rub": Int(firstPrice) ?? 0, "left": Int(firstSeats) ?? 0]
        ]
    }

    private func clearFlightForm() {
        newFlightOrigin = ""
        newFlightDestination = ""
        newFlightNumber = ""
        newFlightDeparture = ""
        newFlightArrival = ""
        newFlightAircraft = ""
        economyPrice = ""
        economySeats = ""
        comfortPrice = ""
        comfortSeats = ""
        businessPrice = ""
        businessSeats = ""
        firstPrice = ""
        firstSeats = ""
    }

    private func clearPromoForm() {
        promoCode = ""
        promoDiscountType = "fixed"
        promoDiscountValue = ""
        promoMaxUses = ""
        promoActive = true
    }

    private func normalizedRouteCode(from value: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard !trimmed.isEmpty else { return "" }

        let tokens = trimmed
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }

        if let exactCode = tokens.first(where: { $0.count == 3 }) {
            return exactCode
        }

        if trimmed.count == 3, trimmed.range(of: "^[A-Z0-9]{3}$", options: .regularExpression) != nil {
            return trimmed
        }

        return ""
    }
}

private struct FlightCard: View {
    let flight: FlightSearchResult
    let passengers: Int
    let isDisabled: Bool
    let onSelectFare: (CabinOption, FlightFare) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(flight.origin) -> \(flight.destination)")
                        .font(.headline)
                    Text("\(timeText(flight.departureTime)) - \(timeText(flight.arrivalTime))")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 8) {
                    Text(flight.flightNumber)
                        .font(.headline.monospaced())
                    Button("Book") {
                        if let selection = defaultSelection() {
                            onSelectFare(selection.cabin, selection.fare)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                    .disabled(isDisabled || defaultSelection() == nil)
                }
            }

            Text("\(flight.aircraft) • \(durationText(from: flight.departureTime, to: flight.arrivalTime))")
                .font(.footnote)
                .foregroundStyle(.secondary)

            VStack(spacing: 10) {
                fareButton(for: .economy, fare: flight.fares.economy)
                fareButton(for: .comfort, fare: flight.fares.comfort)
                fareButton(for: .business, fare: flight.fares.business)
                fareButton(for: .first, fare: flight.fares.first)
            }
        }
        .padding(18)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }

    @ViewBuilder
    private func fareButton(for cabin: CabinOption, fare: FlightFare?) -> some View {
        if let fare {
            Button {
                onSelectFare(cabin, fare)
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(cabin.title)
                            .font(.subheadline.weight(.semibold))
                        Text("\(priceText(fare)) • left \(fare.left ?? 0) • \(passengers) pax")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("Book")
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.accentColor.opacity(0.18))
                        .clipShape(Capsule())
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(Color.accentColor.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .buttonStyle(.plain)
            .disabled(isDisabled)
        }
    }

    private func priceText(_ fare: FlightFare) -> String {
        let value = fare.priceRUB ?? fare.priceConverted ?? fare.priceRBX ?? 0
        return "\(value) RUB"
    }

    private func defaultSelection() -> (cabin: CabinOption, fare: FlightFare)? {
        if let fare = flight.fares.economy { return (.economy, fare) }
        if let fare = flight.fares.comfort { return (.comfort, fare) }
        if let fare = flight.fares.business { return (.business, fare) }
        if let fare = flight.fares.first { return (.first, fare) }
        return nil
    }

    private func timeText(_ raw: String) -> String {
        guard let date = isoDate(raw) else { return raw }
        return date.formatted(date: .omitted, time: .shortened)
    }

    private func durationText(from departure: String, to arrival: String) -> String {
        guard
            let departureDate = isoDate(departure),
            let arrivalDate = isoDate(arrival)
        else {
            return "Direct"
        }
        let totalMinutes = Int(arrivalDate.timeIntervalSince(departureDate) / 60)
        let hours = max(0, totalMinutes / 60)
        let minutes = max(0, totalMinutes % 60)
        return "\(hours)h \(minutes)m"
    }

    private func isoDate(_ value: String) -> Date? {
        ISO8601DateFormatter.api.date(from: value) ?? ISO8601DateFormatter.fallback.date(from: value)
    }
}

private struct BookingRow: View {
    let booking: Booking

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(booking.pnr)
                    .font(.headline.monospaced())
                Spacer()
                Text(booking.status.capitalized)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(booking.paid ? Color.green.opacity(0.18) : Color.orange.opacity(0.18))
                    .clipShape(Capsule())
            }

            Text("\(booking.origin) -> \(booking.destination)")
                .font(.title3.bold())
            Text("\(booking.flightNumber) • \(booking.cabin) • \(booking.passengers) pax")
                .foregroundStyle(.secondary)
            Text("\(formattedDate(booking.departureTime)) • \(booking.totalRub) RUB")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private func formattedDate(_ raw: String) -> String {
        guard let date = ISO8601DateFormatter.api.date(from: raw) ?? ISO8601DateFormatter.fallback.date(from: raw) else {
            return raw
        }
        return date.formatted(date: .abbreviated, time: .shortened)
    }
}

private struct BookingDetailsView: View {
    let booking: Booking
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                detailRow("PNR", booking.pnr)
                detailRow("Passenger", booking.passengerName)
                detailRow("Route", "\(booking.origin) -> \(booking.destination)")
                detailRow("Flight", booking.flightNumber)
                detailRow("Aircraft", booking.aircraft)
                detailRow("Cabin", booking.cabin)
                detailRow("Status", booking.status)
                detailRow("Departure", booking.departureTime)
                detailRow("Arrival", booking.arrivalTime)
                detailRow("Total", "\(booking.totalRub) RUB")

                Section {
                    NavigationLink("Manage & Pay") {
                        BookingManageView(pnr: booking.pnr, lastName: booking.lastName)
                    }
                }
            }
            .navigationTitle("Booking Details")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func detailRow(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value.isEmpty ? "-" : value)
        }
        .padding(.vertical, 4)
    }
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
