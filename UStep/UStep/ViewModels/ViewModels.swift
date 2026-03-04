import Foundation
import Combine

// MARK: - Authentication ViewModel
class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var name = ""
    @Published var surname = ""
    @Published var email = ""
    @Published var password = ""
    @Published var errorMessage = ""
    
    private let dataService = DataService.shared
    
    func signUp() {
        guard !name.isEmpty, !surname.isEmpty, !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please fill all fields"
            return
        }
        
        let success = dataService.signUp(name: name, surname: surname, email: email, password: password)
        if success {
            isAuthenticated = true
            errorMessage = ""
        } else {
            errorMessage = "Sign up failed"
        }
    }
    
    func signIn() {
        let success = dataService.signIn(email: email, password: password)
        if success {
            isAuthenticated = true
            errorMessage = ""
        } else {
            errorMessage = "Invalid credentials"
        }
    }
    
    func logout() {
        dataService.logout()
        isAuthenticated = false
        clearFields()
    }
    
    private func clearFields() {
        name = ""
        surname = ""
        email = ""
        password = ""
        errorMessage = ""
    }
}

// MARK: - University ViewModel
class UniversityViewModel: ObservableObject {
    @Published var searchText = ""
    @Published var filterOptions = FilterOptions()
    @Published var selectedCategory: UniversityCategoryType = .kazakhstan
    @Published var showFilterSheet = false
    
    private let dataService = DataService.shared
    
    var kazakhstanUniversities: [University] {
        var universities = dataService.kazakhstanUniversitiesList
        
        // Apply search
        if !searchText.isEmpty {
            universities = dataService.searchUniversities(query: searchText, in: universities)
        }
        
        // Apply filters
        universities = dataService.filterUniversities(universities, by: filterOptions)
        
        return universities
    }
    
    var worldWideUniversities: [University] {
        var universities = dataService.worldWideUniversitiesList
        
        if !searchText.isEmpty {
            universities = dataService.searchUniversities(query: searchText, in: universities)
        }
        
        universities = dataService.filterUniversities(universities, by: filterOptions)
        
        return universities
    }
    
    var availableRegions: [String] {
        selectedCategory == .kazakhstan ? DataService.kazakhstanRegions : DataService.worldWideContinents.map { $0.name }
    }
    
    func toggleBookmark(for university: University) {
        dataService.toggleBookmark(for: university)
    }
    
    func clearFilters() {
        filterOptions = FilterOptions()
    }
}

// MARK: - News ViewModel (ОБНОВЛЕНО С NEWS API!)
class NewsViewModel: ObservableObject {
    @Published var searchText = ""
    @Published var selectedCategory: News.NewsCategory? = .grants
    
    // ✅ ДОБАВЛЕНО: News API Service для реальных новостей
    @Published var newsAPIService = NewsAPIService()
    
    private let dataService = DataService.shared
    
    // ✅ ОБНОВЛЕНО: Используем реальные новости из API + локальные
    var filteredNews: [News] {
        // Комбинируем новости из API и локальные
        let allNews = newsAPIService.news + dataService.filterNews(by: nil)
        
        // Убираем дубликаты по ID
        var uniqueNews: [News] = []
        var seenIds = Set<UUID>()
        
        for news in allNews {
            if !seenIds.contains(news.id) {
                uniqueNews.append(news)
                seenIds.insert(news.id)
            }
        }
        
        // Фильтр по категории
        if let category = selectedCategory {
            uniqueNews = uniqueNews.filter { $0.category == category }
        }
        
        // Поиск
        if !searchText.isEmpty {
            uniqueNews = uniqueNews.filter { newsItem in
                newsItem.title.localizedCaseInsensitiveContains(searchText) ||
                newsItem.subtitle.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Сортируем по дате (новые сверху)
        return uniqueNews.sorted { $0.date > $1.date }
    }
    
    // ✅ ДОБАВЛЕНО: Инициализация с автообновлением
    init() {
        // Запускаем автоматическое обновление новостей
        newsAPIService.startAutoRefresh()
    }
    
    // ✅ ДОБАВЛЕНО: Ручное обновление (для Pull-to-Refresh)
    func refreshNews() async {
        await newsAPIService.fetchNews()
    }
    
    func toggleBookmark(for news: News) {
        dataService.toggleNewsBookmark(for: news)
    }
}

// MARK: - Notification ViewModel
class NotificationViewModel: ObservableObject {
    private let dataService = DataService.shared
    
    var notifications: [AppNotification] {
        dataService.notifications
    }
    
    var unreadCount: Int {
        dataService.unreadNotificationsCount()
    }
    
    func markAsRead(_ notification: AppNotification) {
        dataService.markNotificationAsRead(notification)
        objectWillChange.send()
    }
    
    func markAllAsRead() {
        dataService.markAllNotificationsAsRead()
        objectWillChange.send()
    }
}

// MARK: - Profile ViewModel
class ProfileViewModel: ObservableObject {
    private let dataService = DataService.shared
    
    var user: User? {
        dataService.currentUser
    }
    
    var certificates: [Certificate] {
        dataService.currentUser?.certificates ?? []
    }
    
    func addCertificate(name: String, type: Certificate.CertificateType, imageURL: String?) {
        let certificate = Certificate(name: name, type: type, imageURL: imageURL)
        dataService.addCertificate(certificate)
        objectWillChange.send()
    }
    
    func removeCertificate(_ certificate: Certificate) {
        dataService.removeCertificate(certificate)
        objectWillChange.send()
    }
}
