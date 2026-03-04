import Foundation
import SwiftUI
import Combine

// MARK: - News API Service
class NewsAPIService: ObservableObject {
    @Published var news: [News] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let apiKey = "7e2b88962cd6422ca6f5be70dfc58095"
    
    private let baseURL = "https://newsapi.org/v2/everything"
    
    // Поисковые запросы для университетов
    private let searchQueries = [
        "Nazarbayev University Kazakhstan",
        "Harvard University admissions",
        "MIT university news",
        "Oxford University",
        "Cambridge University",
        "Stanford University scholarship",
        "university grants international students",
        "university deadline admissions"
    ]
    
    // MARK: - Fetch News
    func fetchNews() async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        var allNews: [News] = []
        
        // Загружаем новости по каждому запросу
        for query in searchQueries {
            do {
                let fetchedNews = try await fetchNewsForQuery(query)
                allNews.append(contentsOf: fetchedNews)
            } catch {
                print("❌ Error fetching '\(query)': \(error.localizedDescription)")
            }
        }
        
        await MainActor.run {
            // Убираем дубликаты и сортируем
            self.news = Array(Set(allNews))
                .sorted { $0.date > $1.date }
                .prefix(50)
                .map { $0 }
            
            self.isLoading = false
            print("✅ Loaded \(self.news.count) news articles")
        }
    }
    
    // MARK: - Fetch for Single Query
    private func fetchNewsForQuery(_ query: String) async throws -> [News] {
        let urlString = "\(baseURL)?q=\(query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")&apiKey=\(apiKey)&language=en&sortBy=publishedAt&pageSize=5"
        
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(NewsAPIResponse.self, from: data)
        
        return response.articles.compactMap { article -> News? in
            guard !article.title.isEmpty else { return nil }
            
            let category = categorizeNews(article.title + " " + (article.description ?? ""))
            let universityName = extractUniversity(from: article.title + " " + (article.description ?? ""))
            
            return News(
                title: article.title,
                subtitle: article.description ?? "",
                content: article.content ?? article.description ?? "",
                imageURL: article.urlToImage ?? "https://images.unsplash.com/photo-1523050854058-8df90110c9f1?w=800",
                category: category,
                universityName: universityName,
                date: parseDate(article.publishedAt)
            )
        }
    }
    
    // MARK: - Categorize News
    private func categorizeNews(_ text: String) -> News.NewsCategory {
        let lowercased = text.lowercased()
        
        if lowercased.contains("grant") || lowercased.contains("scholarship") || lowercased.contains("funding") {
            return .grants
        } else if lowercased.contains("deadline") || lowercased.contains("due date") {
            return .deadline
        } else {
            return .admissions
        }
    }
    
    // MARK: - Extract University Name
    private func extractUniversity(from text: String) -> String? {
        let universities = [
            "Nazarbayev University",
            "Harvard University", "Harvard",
            "MIT", "Massachusetts Institute of Technology",
            "Oxford University", "Oxford",
            "Cambridge University", "Cambridge",
            "Stanford University", "Stanford",
            "Yale University", "Yale",
            "Princeton University", "Princeton"
        ]
        
        for university in universities {
            if text.contains(university) {
                return university
            }
        }
        
        return nil
    }
    
    // MARK: - Parse Date
    private func parseDate(_ dateString: String) -> Date {
        let formatter = ISO8601DateFormatter()
        return formatter.date(from: dateString) ?? Date()
    }
    
    // MARK: - Auto Refresh
    func startAutoRefresh() {
        Task {
            await fetchNews()
        }
        
        // Обновляем каждые 2 часа (100 запросов/день лимит)
        Timer.scheduledTimer(withTimeInterval: 7200, repeats: true) { [weak self] _ in
            Task {
                await self?.fetchNews()
            }
        }
    }
}

// MARK: - News API Models
struct NewsAPIResponse: Codable {
    let articles: [NewsAPIArticle]
}

struct NewsAPIArticle: Codable {
    let title: String
    let description: String?
    let content: String?
    let urlToImage: String?
    let publishedAt: String
    let url: String
}
