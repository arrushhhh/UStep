import Foundation
import Combine

final class DataService: ObservableObject {
    
    
    
    static let shared = DataService()

    @Published var currentUser: User?
    @Published var kazakhstanUniversitiesList: [University] = []
    @Published var worldWideUniversitiesList: [University] = []
    @Published var newsList: [News] = []
    @Published var notifications: [AppNotification] = []
    @Published var bookmarkedUniversities: [University] = []

    private init() {
        loadMockData()
        loadKazakhstan()
        loadAsia()
        loadEurope()
        NorthAmerica()
        SouthAmerica()
        Africa()
        Australia()
    }

    // MARK: - Sample Data

    static let kazakhstanRegions = [
        "Astana", "Almaty", "Almaty Region", "Atyrau Region",
        "East Kazakhstan Region", "Zhambyl Region", "Zhetysu Region",
        "Karaganda Region", "Kostanay Region", "Kyzylorda Region",
        "Mangystau Region", "Pavlodar Region", "North Kazakhstan Region",
        "Turkistan Region", "Ulytau Region", "West Kazakhstan Region"
    ]

    static let availableMajors = [
        "IT & Computer Science",
        "Engineering",
        "Business & Management",
        "Economics & Finance",
        "Medicine & Healthcare",
        "Law",
        "Education",
        "Humanities",
        "Social Sciences",
        "Natural Sciences",
        "Architecture & Design",
        "Arts",
        "Agriculture",
        "Tourism & Hospitality"
    ]

    static let worldWideContinents: [Region] = [
        Region(name: "Asia", icon: "🌏"),
        Region(name: "Europe", icon: "🇪🇺"),
        Region(name: "North America", icon: "🌎"),
        Region(name: "South America", icon: "🌎"),
        Region(name: "Africa", icon: "🌍"),
        Region(name: "Australia", icon: "🦘")
    ]

    static let kazakhstanUniversities = [
        University(
            name: "Nazarbayev University",
            location: "Astana",
            region: "Astana",
            imageURL: "https://images.unsplash.com/photo-1562774053-701939374585?w=800&q=80",
            rating: 4.8,
            majors: ["Engineering", "Natural Sciences", "Business & Management"],
            description: "Autonomous research university established in 2010, offering international-standard education in Astana"
        ),
        University(
            name: "SDU University",
            location: "Kaskelen, Almaty Region",
            region: "Almaty Region",
            imageURL: "https://images.unsplash.com/photo-1541339907198-e08756dedf3f?w=800&q=80",
            rating: 4.5,
            majors: ["IT & Computer Science", "Business & Management", "Law"],
            description: "Leading private university in Kazakhstan with strong international partnerships"
        )
    ]

    static let sampleNews = [
        News(
            title: "What Are the 15 Oldest Universities in the World?",
            subtitle: "University of Al Quaraouiyine",
            content: "The oldest university in the world is the University of Al Quaraouiyine, in Fez, Morocco...",
            imageURL: "https://images.unsplash.com/photo-1523050854058-8df90110c9f1?w=800&q=80",
            category: .grants,
            universityName: "University of Al Quaraouiyine",
            date: Date().addingTimeInterval(-3600 * 24 * 2)
        ),
        News(
            title: "5 days left to Oxford university",
            subtitle: "Application deadline approaching",
            content: "Only 5 days remaining for Oxford University international student applications...",
            imageURL: "https://cdn.britannica.com/03/117103-050-F4C2FC83/view-University-of-Oxford-England-Oxfordshire.jpg",
            category: .deadline,
            universityName: "Oxford University",
            date: Date()
        )
    ]

    static let sampleNotifications = [
        AppNotification(
            title: "New scholarship opportunities available",
            message: "Check out the latest scholarship programs for international students",
            date: Date(),
            isRead: false
        ),
        AppNotification(
            title: "Application deadline reminder",
            message: "Oxford University deadline is in 5 days",
            date: Date().addingTimeInterval(-3600),
            isRead: false
        )
    ]

    // ✅ УДАЛЕНО: больше нет дефолтных сертификатов
    static let defaultCertificates: [Certificate] = []

    // MARK: - Load Mock Data
    private func loadMockData() {
        kazakhstanUniversitiesList = []
        worldWideUniversitiesList = []
        newsList = Self.sampleNews
        notifications = Self.sampleNotifications
        updateBookmarkedList()
    }

    // MARK: - Auth
    func signUp(name: String, surname: String, email: String, password: String) -> Bool {
        // ✅ ИСПРАВЛЕНО: создаем пользователя БЕЗ дефолтных сертификатов
        let newUser = User(name: name, surname: surname, email: email, role: .student, certificates: [])
        currentUser = newUser
        return true
    }

    func signIn(email: String, password: String) -> Bool {
        // ✅ ИСПРАВЛЕНО: создаем пользователя БЕЗ дефолтных сертификатов
        let user = User(name: "John", surname: "Doe", email: email, role: .student, certificates: [])
        currentUser = user
        return true
    }

    func logout() { currentUser = nil }

    // MARK: - Universities
    func toggleBookmark(for university: University, category: UniversityCategoryType = .kazakhstan) {
        switch category {
        case .kazakhstan:
            if let idx = kazakhstanUniversitiesList.firstIndex(where: { $0.id == university.id }) {
                kazakhstanUniversitiesList[idx].isBookmarked.toggle()
            }
        case .worldwide:
            if let idx = worldWideUniversitiesList.firstIndex(where: { $0.id == university.id }) {
                worldWideUniversitiesList[idx].isBookmarked.toggle()
            }
        }
        updateBookmarkedList()
    }

    private func updateBookmarkedList() {
        bookmarkedUniversities =
            kazakhstanUniversitiesList.filter { $0.isBookmarked } +
            worldWideUniversitiesList.filter { $0.isBookmarked }
    }

    func searchUniversities(query: String, in list: [University]) -> [University] {
        guard !query.isEmpty else { return list }
        return list.filter {
            $0.name.localizedCaseInsensitiveContains(query) ||
            $0.location.localizedCaseInsensitiveContains(query)
        }
    }

    func filterUniversities(_ list: [University], by options: FilterOptions) -> [University] {
        var filtered = list
        if let region = options.selectedRegion {
            filtered = filtered.filter { $0.region == region }
        }
        if let major = options.selectedMajor {
            filtered = filtered.filter { $0.majors.contains(major) }
        }
        return filtered
    }

    // MARK: - News
    func toggleNewsBookmark(for news: News) {
        if let idx = newsList.firstIndex(where: { $0.id == news.id }) {
            newsList[idx].isBookmarked.toggle()
        }
    }

    func filterNews(by category: News.NewsCategory?) -> [News] {
        guard let category else { return newsList }
        return newsList.filter { $0.category == category }
    }

    // MARK: - Notifications
    func markNotificationAsRead(_ notification: AppNotification) {
        if let idx = notifications.firstIndex(where: { $0.id == notification.id }) {
            notifications[idx].isRead = true
        }
    }

    func markAllNotificationsAsRead() {
        for idx in notifications.indices { notifications[idx].isRead = true }
    }

    func unreadNotificationsCount() -> Int {
        notifications.filter { !$0.isRead }.count
    }

    // MARK: - Certificates
    func addCertificate(_ certificate: Certificate) {
        // ✅ если вдруг nil — создаём пользователя БЕЗ дефолтных сертификатов
        if currentUser == nil {
            currentUser = User(name: "Name", surname: "Surname", email: "demo@ustep.kz", role: .student, certificates: [])
        }
        guard var user = currentUser else { return }
        user.certificates.append(certificate)
        currentUser = user
    }

    func removeCertificate(_ certificate: Certificate) {
        guard var user = currentUser else { return }
        user.certificates.removeAll { $0.id == certificate.id }
        currentUser = user
    }

    /// ✅ Гарантирует что user НЕ nil (БЕЗ дефолтных сертификатов)
    func ensureUserAndCertificates() {
        if currentUser == nil {
            currentUser = User(name: "Name", surname: "Surname", email: "demo@ustep.kz", role: .student, certificates: [])
        }
    }

    /// ✅ УДАЛЕНО: больше не добавляем дефолтные сертификаты
    func addDefaultCertificatesIfNeeded() {
        // Больше ничего не делаем
    }
    
    // MARK: - JSON Loader (Universal)
    private func loadUniversities(from file: String) -> [University] {
        guard let url = Bundle.main.url(forResource: file, withExtension: "json") else {
            print("❌ JSON not found:", file)
            return []
        }

        do {
            let data = try Data(contentsOf: url)
            let decoded = try JSONDecoder().decode([UniversityJSON].self, from: data)

            return decoded.map { item in
                University(
                    name: item.name,
                    location: item.city,
                    region: item.city, // можно потом заменить на country/region
                    imageURL: "https://images.unsplash.com/photo-1523050854058-8df90110c9f1?w=800&q=80",
                    rating: nil,
                    majors: [],
                    tuitionFee: nil,
                    description: "",
                    isBookmarked: false
                )
            }
        } catch {
            print("❌ Decode error \(file):", error)
            return []
        }
    }

    func loadKazakhstan() {
        kazakhstanUniversitiesList = loadUniversities(from: "universities")
        updateBookmarkedList()
    }

    func loadAsia() {
        worldWideUniversitiesList = loadUniversities(from: "universities_asia")
        updateBookmarkedList()
    }

    func loadEurope() {
        worldWideUniversitiesList = loadUniversities(from: "universities_europe")
        updateBookmarkedList()
    }

    func NorthAmerica() {
        worldWideUniversitiesList = loadUniversities(from: "universities_north_america")
        updateBookmarkedList()
    }
    
    func SouthAmerica() {
        worldWideUniversitiesList = loadUniversities(from: "universities_south_america")
        updateBookmarkedList()
    }
    
    func Australia() {
        worldWideUniversitiesList = loadUniversities(from: "universities_australia")
        updateBookmarkedList()
    }
    
    func Africa() {
        worldWideUniversitiesList = loadUniversities(from: "universities_africa")
        updateBookmarkedList()
    }
}
