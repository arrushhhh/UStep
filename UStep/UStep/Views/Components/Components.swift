import SwiftUI

// MARK: - Custom Colors
extension Color {
    static let appPurple = Color(red: 99/255, green: 91/255, blue: 191/255)
    static let appPurpleLight = Color(red: 120/255, green: 110/255, blue: 210/255)
    static let appPurpleDark = Color(red: 80/255, green: 70/255, blue: 170/255)
    static let appOrange = Color(red: 255/255, green: 159/255, blue: 64/255)
    static let appBackground = Color(UIColor.systemGroupedBackground)
    static let appCardBackground = Color(UIColor.secondarySystemGroupedBackground)
}

// MARK: - Search Bar Component
struct SearchBar: View {
    @Binding var text: String
    var placeholder: String
    @FocusState private var isFocused: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(isFocused ? .appPurple : .gray)
                .font(.system(size: 20, weight: .medium))
                .animation(.easeInOut(duration: 0.2), value: isFocused)
            
            TextField(placeholder, text: $text)
                .font(.system(size: 16))
                .focused($isFocused)
            
            if !text.isEmpty {
                Button(action: {
                    text = ""
                    isFocused = false
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray.opacity(0.6))
                        .font(.system(size: 18))
                }
                .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(color: isFocused ? Color.appPurple.opacity(0.2) : Color.black.opacity(0.05),
                       radius: isFocused ? 8 : 4, x: 0, y: 2)
        )
        .animation(.easeInOut(duration: 0.2), value: isFocused)
    }
}

// MARK: - University Card Component
struct UniversityCard: View {
    let university: University
    let onBookmarkTap: () -> Void
    @State private var isPressed = false
    
    var body: some View {
        HStack(spacing: 16) {
            // University Image
            ZStack {
                AsyncImage(url: URL(string: university.imageURL)) { phase in
                    switch phase {
                    case .empty:
                        ShimmerView()
                            .frame(width: 80, height: 80)
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 80, height: 80)
                    case .failure:
                        RoundedRectangle(cornerRadius: 16)
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.appPurple.opacity(0.3), Color.appPurpleLight.opacity(0.2)]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 80, height: 80)
                            .overlay(
                                Image(systemName: "building.columns.fill")
                                    .font(.system(size: 32))
                                    .foregroundColor(.appPurple.opacity(0.6))
                            )
                    @unknown default:
                        EmptyView()
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 16))
                
                // Rating Badge
                if let rating = university.rating {
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            HStack(spacing: 4) {
                                Image(systemName: "star.fill")
                                    .font(.system(size: 10))
                                    .foregroundColor(.yellow)
                                Text(String(format: "%.1f", rating))
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                Capsule()
                                    .fill(Color.black.opacity(0.7))
                                    .blur(radius: 0.5)
                            )
                            .offset(x: -4, y: -4)
                        }
                    }
                    .frame(width: 80, height: 80)
                }
            }
            
            // University Info
            VStack(alignment: .leading, spacing: 6) {
                Text(university.name)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.primary)
                    .lineLimit(2)
                
                HStack(spacing: 6) {
                    Image(systemName: "mappin.circle.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.appPurple.opacity(0.7))
                    
                    Text(university.location)
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .lineLimit(1)
                }
                
                // Majors preview
                if !university.majors.isEmpty {
                    HStack(spacing: 6) {
                        Image(systemName: "book.fill")
                            .font(.system(size: 10))
                            .foregroundColor(.appOrange.opacity(0.7))
                        
                        Text(university.majors.prefix(2).joined(separator: ", "))
                            .font(.system(size: 12))
                            .foregroundColor(.gray.opacity(0.8))
                            .lineLimit(1)
                    }
                }
            }
            
            Spacer()
  
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    onBookmarkTap()
                }
            }) {
                Image(systemName: university.isBookmarked ? "bookmark.fill" : "bookmark")
                    .font(.system(size: 22))
                    .foregroundColor(university.isBookmarked ? .appPurple : .gray.opacity(0.5))
                    .scaleEffect(university.isBookmarked ? 1.1 : 1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: university.isBookmarked)
            }
            .buttonStyle(ScaleButtonStyle())
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 4)
                .shadow(color: Color.black.opacity(0.03), radius: 3, x: 0, y: 1)
        )
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.easeInOut(duration: 0.15), value: isPressed)
    }
}

// MARK: - Category Button Component
struct CategoryButton: View {
    let icon: String
    let title: String
    let action: () -> Void
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            withAnimation(.easeInOut(duration: 0.2)) {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isPressed = false
                }
            }
            action()
        }) {
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.white.opacity(0.3), Color.white.opacity(0.1)]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 56, height: 56)
                    
                    if icon.count == 1 {
                        // For emoji flags
                        Text(icon)
                            .font(.system(size: 32))
                    } else {
                        // For SF Symbols
                        Image(systemName: icon)
                            .font(.system(size: 26, weight: .semibold))
                            .foregroundColor(.white)
                    }
                }
                
                Text(title)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white.opacity(0.8))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 20)
            .background(
                ZStack {
                    // Gradient Background
                    LinearGradient(
                        gradient: Gradient(colors: [Color.appPurple, Color.appPurpleLight]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    
                    // Shine effect
                    LinearGradient(
                        gradient: Gradient(colors: [Color.white.opacity(0.2), Color.clear]),
                        startPoint: .topLeading,
                        endPoint: .center
                    )
                }
            )
            .cornerRadius(20)
            .shadow(color: Color.appPurple.opacity(0.3), radius: 15, x: 0, y: 8)
            .shadow(color: Color.appPurple.opacity(0.1), radius: 5, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isPressed ? 0.97 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isPressed)
    }
}

// MARK: - News Card Component
struct NewsCard: View {
    let news: News
    let onBookmarkTap: () -> Void

    private let cardHeight: CGFloat = 320
    private let imageHeight: CGFloat = 200
    private let contentHeight: CGFloat = 120

    var body: some View {

        VStack(spacing: 0) {

            // MARK: Image
            ZStack {

                AsyncImage(url: URL(string: news.imageURL)) { phase in
                    switch phase {

                    case .empty:
                        ShimmerView()

                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()

                    case .failure:
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.appPurple.opacity(0.3),
                                Color.appPurpleLight.opacity(0.2)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )

                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(
                    width: UIScreen.main.bounds.width - 32,
                    height: imageHeight
                )
                .clipped()


                // Gradient overlay
                LinearGradient(
                    gradient: Gradient(colors: [
                        .clear,
                        .black.opacity(0.4)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )


                // Bookmark
                VStack {
                    HStack {
                        Spacer()

                        Button {
                            onBookmarkTap()
                        } label: {
                            Image(systemName: news.isBookmarked ? "bookmark.fill" : "bookmark")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                                .padding(10)
                                .background(.black.opacity(0.4))
                                .clipShape(Circle())
                        }
                        .padding(12)
                    }

                    Spacer()
                }


                // Category badge
                VStack {
                    Spacer()

                    HStack {
                        CategoryBadge(category: news.category)
                        Spacer()
                    }
                    .padding(12)
                }
            }
            .frame(height: imageHeight)



            // MARK: Content
            VStack(alignment: .leading, spacing: 8) {

                if let uni = news.universityName {
                    HStack(spacing: 6) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 10))
                            .foregroundColor(.appOrange)

                        Text(uni)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.appPurple)
                            .lineLimit(1)
                    }
                }


                // Title (fixed)
                Text(news.title)
                    .font(.system(size: 16, weight: .bold))
                    .lineLimit(2)
                    .frame(height: 42, alignment: .top)


                // Date
                HStack(spacing: 6) {
                    Image(systemName: "clock")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)

                    Text(news.formattedDate)
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                }

                Spacer()
            }
            .padding(14)
            .frame(height: contentHeight)
        }

        // MARK: Card Container
        .frame(height: cardHeight)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: 5)
    }
}


// MARK: - Category Badge
struct CategoryBadge: View {
    let category: News.NewsCategory
    
    var categoryColor: Color {
        switch category {
        case .grants: return .green
        case .admissions: return .blue
        case .deadline: return .red
        }
    }
    
    var body: some View {
        Text(category.rawValue.uppercased())
            .font(.system(size: 11, weight: .bold))
            .foregroundColor(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(categoryColor)
                    .shadow(color: categoryColor.opacity(0.4), radius: 8, x: 0, y: 4)
            )
    }
}

// MARK: - News Category Chip
struct NewsCategoryChip: View {
    let category: News.NewsCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                action()
            }
        }) {
            Text(category.rawValue)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(isSelected ? .white : .appPurple)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(
                    ZStack {
                        if isSelected {
                            LinearGradient(
                                gradient: Gradient(colors: [Color.appPurple, Color.appPurpleLight]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        } else {
                            Color.white
                        }
                    }
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 25)
                        .stroke(isSelected ? Color.clear : Color.appPurple, lineWidth: 2)
                )
                .cornerRadius(25)
                .shadow(color: isSelected ? Color.appPurple.opacity(0.3) : Color.clear, radius: 8, x: 0, y: 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Notification Item Component
struct NotificationItem: View {
    let notification: AppNotification
    let onTap: () -> Void
    let onMenuTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                // Notification Image/Icon
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.appPurple.opacity(0.2), Color.appPurpleLight.opacity(0.1)]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 70, height: 70)
                    
                    Image(systemName: "bell.badge.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.appPurple)
                    
                    if !notification.isRead {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 12, height: 12)
                            .offset(x: 20, y: -20)
                    }
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(notification.title)
                        .font(.system(size: 16, weight: notification.isRead ? .medium : .bold))
                        .foregroundColor(.primary)
                        .lineLimit(2)
                    
                    HStack(spacing: 8) {
                        Text("Today")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.gray)
                        
                        Text("•")
                            .foregroundColor(.gray.opacity(0.5))
                        
                        Text(notification.timeAgo)
                            .font(.system(size: 13))
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
                
                Button(action: onMenuTap) {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.gray)
                        .rotationEffect(.degrees(90))
                        .padding(8)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(notification.isRead ? Color.white : Color.appPurple.opacity(0.05))
                    .shadow(color: Color.black.opacity(notification.isRead ? 0.04 : 0.08), radius: 8, x: 0, y: 4)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Certificate Card Component
struct CertificateCard: View {
    let certificate: Certificate
    let onMenuTap: () -> Void
    
    var certificateColor: Color {
        switch certificate.type {
        case .unt: return .blue
        case .sat: return .green
        case .ielts: return .red
        case .toefl: return .purple
        }
    }
    
    var body: some View {
        HStack(spacing: 16) {
            // Certificate Icon
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [certificateColor.opacity(0.2), certificateColor.opacity(0.1)]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 70, height: 70)
                
                Image(systemName: "doc.text.fill")
                    .font(.system(size: 32))
                    .foregroundColor(certificateColor)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Certificate")
                    .font(.system(size: 13))
                    .foregroundColor(.gray)
                
                Text(certificate.type.rawValue)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.primary)
            }
            
            Spacer()
            
            Button(action: onMenuTap) {
                Image(systemName: "ellipsis.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.gray.opacity(0.3))
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 4)
        )
    }
}

// MARK: - Custom TextField (Улучшенный)
struct CustomTextField: View {
    let title: String
    @Binding var text: String
    var isSecure: Bool = false
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isFocused ? .appPurple : .gray)
                .animation(.easeInOut(duration: 0.2), value: isFocused)
            
            Group {
                if isSecure {
                    SecureField(title, text: $text)
                } else {
                    TextField(title, text: $text)
                }
            }
            .font(.system(size: 17, weight: .medium))
            .foregroundColor(.primary)
            .padding(.bottom, 8)
            .focused($isFocused)
            
            Rectangle()
                .fill(isFocused ? Color.appPurple : Color.gray.opacity(0.3))
                .frame(height: isFocused ? 2 : 1)
                .animation(.easeInOut(duration: 0.2), value: isFocused)
        }
    }
}

// MARK: - Primary Button
struct PrimaryButton: View {
    let title: String
    let action: () -> Void
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            withAnimation(.easeInOut(duration: 0.15)) {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.easeInOut(duration: 0.15)) {
                    isPressed = false
                }
            }
            action()
        }) {
            Text(title)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(
                    ZStack {
                        LinearGradient(
                            gradient: Gradient(colors: [Color.appPurple, Color.appPurpleLight]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        
                        LinearGradient(
                            gradient: Gradient(colors: [Color.white.opacity(0.2), Color.clear]),
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    }
                )
                .cornerRadius(16)
                .shadow(color: Color.appPurple.opacity(0.4), radius: 15, x: 0, y: 8)
                .shadow(color: Color.appPurple.opacity(0.2), radius: 5, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isPressed ? 0.97 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isPressed)
    }
}

// MARK: - Secondary Button
struct SecondaryButton: View {
    let title: String
    let icon: String?
    let action: () -> Void
    @State private var isPressed = false
    
    init(title: String, icon: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }
    
    var body: some View {
        Button(action: {
            withAnimation(.easeInOut(duration: 0.15)) {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.easeInOut(duration: 0.15)) {
                    isPressed = false
                }
            }
            action()
        }) {
            HStack(spacing: 12) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                }
                
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                
                Spacer()
            }
            .foregroundColor(.primary)
            .padding(.vertical, 16)
            .padding(.horizontal, 20)
            .background(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1.5)
            )
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isPressed)
    }
}

// MARK: - Shimmer Effect
struct ShimmerView: View {
    @State private var isAnimating = false
    
    var body: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color.gray.opacity(0.2),
                Color.gray.opacity(0.3),
                Color.gray.opacity(0.2)
            ]),
            startPoint: isAnimating ? .leading : .trailing,
            endPoint: isAnimating ? .trailing : .leading
        )
        .onAppear {
            withAnimation(Animation.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                isAnimating.toggle()
            }
        }
    }
}

// MARK: - Scale Button Style 
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - Glass Background Effect
struct GlassBackground: View {
    var body: some View {
        ZStack {
            Color.white.opacity(0.7)
            
            // Blur effect
            Rectangle()
                .fill(Color.white.opacity(0.3))
                .background(.ultraThinMaterial)
        }
    }
}
