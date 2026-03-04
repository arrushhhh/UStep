import Foundation

// MARK: - User
struct User: Identifiable, Codable {
    let id: UUID
    var name: String
    var surname: String
    var email: String
    var role: UserRole
    var profileImageURL: String?
    var certificates: [Certificate]

    enum UserRole: String, Codable {
        case student = "Student"
        case admin = "Admin"
    }

    init(
        id: UUID = UUID(),
        name: String,
        surname: String,
        email: String,
        role: UserRole = .student,
        profileImageURL: String? = nil,
        certificates: [Certificate] = []
    ) {
        self.id = id
        self.name = name
        self.surname = surname
        self.email = email
        self.role = role
        self.profileImageURL = profileImageURL
        self.certificates = certificates
    }

    var fullName: String { "\(name) \(surname)" }
}

// MARK: - Certificate
struct Certificate: Identifiable, Codable {
    let id: UUID
    var name: String
    let type: CertificateType
    var imageURL: String?
    var scores: [String: String]?
    let uploadDate: Date

    enum CertificateType: String, CaseIterable, Codable {
        case unt = "UNT"
        case sat = "SAT"
        case ielts = "IELTS"
        case toefl = "TOEFL"
    }

    init(
        id: UUID = UUID(),
        name: String,
        type: CertificateType,
        imageURL: String? = nil,
        scores: [String: String]? = nil,
        uploadDate: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.type = type
        self.imageURL = imageURL
        self.scores = scores
        self.uploadDate = uploadDate
    }
}

// MARK: - University
struct University: Identifiable {
    let id: UUID
    var name: String
    var location: String
    var region: String
    var imageURL: String
    var rating: Double?
    var majors: [String]
    var tuitionFee: String?
    var description: String
    var isBookmarked: Bool

    init(
        id: UUID = UUID(),
        name: String,
        location: String,
        region: String = "",
        imageURL: String,
        rating: Double? = nil,
        majors: [String] = [],
        tuitionFee: String? = nil,
        description: String = "",
        isBookmarked: Bool = false
    ) {
        self.id = id
        self.name = name
        self.location = location
        self.region = region
        self.imageURL = imageURL
        self.rating = rating
        self.majors = majors
        self.tuitionFee = tuitionFee
        self.description = description
        self.isBookmarked = isBookmarked
    }
}

struct UniversityJSON: Decodable {
    let name: String
    let city: String
}

// MARK: - News
// MARK: - News
struct News: Identifiable, Hashable {
    let id: UUID
    var title: String
    var subtitle: String
    var content: String
    var imageURL: String
    var category: NewsCategory
    var universityName: String?
    var date: Date
    var isBookmarked: Bool

    enum NewsCategory: String, CaseIterable {
        case grants = "Grants"
        case admissions = "Admissions"
        case deadline = "Deadline"
    }

    init(
        id: UUID = UUID(),
        title: String,
        subtitle: String,
        content: String,
        imageURL: String,
        category: NewsCategory,
        universityName: String? = nil,
        date: Date = Date(),
        isBookmarked: Bool = false
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.content = content
        self.imageURL = imageURL
        self.category = category
        self.universityName = universityName
        self.date = date
        self.isBookmarked = isBookmarked
    }

    // ✅ ВАЖНО: сравнение и hash НЕ по UUID, а по “смыслу” новости
    static func == (lhs: News, rhs: News) -> Bool {
        lhs.title == rhs.title &&
        lhs.subtitle == rhs.subtitle &&
        lhs.imageURL == rhs.imageURL
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(title)
        hasher.combine(subtitle)
        hasher.combine(imageURL)
    }
    
    var formattedDate: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter.localizedString(for: date, relativeTo: Date())
    }

}

// MARK: - AppNotification
struct AppNotification: Identifiable {
    let id: UUID
    var title: String
    var message: String
    var date: Date
    var isRead: Bool

    init(id: UUID = UUID(), title: String, message: String, date: Date = Date(), isRead: Bool = false) {
        self.id = id
        self.title = title
        self.message = message
        self.date = date
        self.isRead = isRead
    }
    
    var timeAgo: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter.localizedString(for: date, relativeTo: Date())
    }

}

// MARK: - Region (ТОЛЬКО ТУТ Identifiable, БЕЗ extension)
struct Region: Identifiable {
    let name: String
    let icon: String
    var id: String { name }
}

// MARK: - Misc
enum UniversityCategoryType: String, CaseIterable {
    case kazakhstan = "Kazakhstan"
    case worldwide = "World Wide"
}

struct FilterOptions {
    var selectedRegion: String?
    var selectedMajor: String?
    var minRating: Double?
    var maxTuition: Double?
}
