import SwiftUI

// MARK: - ГЛАВНЫЙ NEWS VIEW
struct HomeView: View {
    @StateObject private var viewModel = NewsViewModel()
    @StateObject private var notificationViewModel = NotificationViewModel()
    @State private var searchText = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    NewsHeaderView(searchText: $searchText, unreadCount: notificationViewModel.unreadCount)
                    
                    VStack(alignment: .leading, spacing: 0) {
                        // Section Header
                        HStack {
                            Text("News").font(.system(size: 28, weight: .bold)).foregroundColor(.primary)
                            Spacer()
                            NavigationLink {
                                AllNewsView()
                            } label: {
                                Text("View All").font(.system(size: 15, weight: .semibold)).foregroundColor(.appPurple)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(Capsule().fill(Color.appPurple.opacity(0.1)))
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        .padding(.bottom, 16)
                        
                        // Category Tabs
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 14) {
                                ForEach(News.NewsCategory.allCases, id: \.self) { category in
                                    NewsCategoryChip(category: category, isSelected: viewModel.selectedCategory == category, action: {
                                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                            viewModel.selectedCategory = category
                                        }
                                    })
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                        .padding(.bottom, 16)
                        
                        // News Feed
                        ScrollView(showsIndicators: false) {
                            LazyVStack(spacing: 20) {
                                ForEach(viewModel.filteredNews) { news in
                                    NavigationLink {
                                        NewsDetailView(news: news)
                                    } label: {
                                        NewsCard(news: news, onBookmarkTap: { viewModel.toggleBookmark(for: news) })
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 120)
                        }
                    }
                }
            }
            .navigationBarHidden(true)
        }
    }
}

// MARK: - NEWS HEADER
struct NewsHeaderView: View {
    @Binding var searchText: String
    let unreadCount: Int
    @State private var titleAnimation = false
    
    var body: some View {
        VStack(spacing: 22) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 0) {
                        Text("UStep").font(.system(size: 44, weight: .black)).foregroundColor(.white)
                        
                    }
                    Text("Latest university news").font(.system(size: 15, weight: .medium)).foregroundColor(.white.opacity(0.8))
                }
                Spacer()
                
                NavigationLink {
                    NotificationsView()
                } label: {
                    ZStack(alignment: .topTrailing) {
                        Circle().fill(LinearGradient(gradient: Gradient(colors: [Color.white.opacity(0.25), Color.white.opacity(0.15)]), startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 52, height: 52)
                        Image(systemName: "bell.fill").font(.system(size: 22, weight: .semibold)).foregroundColor(.white).frame(width: 52, height: 52)
                        if unreadCount > 0 {
                            Text("\(unreadCount)").font(.system(size: 12, weight: .bold)).foregroundColor(.white)
                                .frame(minWidth: 22, minHeight: 22)
                                .background(Circle().fill(LinearGradient(gradient: Gradient(colors: [Color.red, Color.orange]), startPoint: .topLeading, endPoint: .bottomTrailing))
                                    .shadow(color: Color.red.opacity(0.5), radius: 6, x: 0, y: 3))
                                .offset(x: 8, y: -8)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .onAppear { titleAnimation = true }
            
            SearchBar(text: $searchText, placeholder: "Search news")
                .padding(.horizontal, 20)
                .padding(.bottom, 22)
        }
        .background(
            ZStack {
                LinearGradient(gradient: Gradient(colors: [Color.appPurple, Color.appPurpleLight]), startPoint: .topLeading, endPoint: .bottomTrailing)
                Circle().fill(Color.white.opacity(0.1)).frame(width: 180, height: 180).blur(radius: 50).offset(x: -80, y: -40)
                Circle().fill(Color.appOrange.opacity(0.15)).frame(width: 140, height: 140).blur(radius: 40).offset(x: 120, y: 60)
            }
            .clipShape(RoundedRectangle(cornerRadius: 35))
            .ignoresSafeArea(edges: .top)
        )
    }
}

// MARK: - NEWS DETAIL VIEW
struct NewsDetailView: View {
    let news: News
    @Environment(\.presentationMode) var presentationMode
    @State private var isBookmarked: Bool
    
    init(news: News) {
        self.news = news
        _isBookmarked = State(initialValue: news.isBookmarked)
    }
    
    var body: some View {
        ZStack(alignment: .top) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    AsyncImage(url: URL(string: news.imageURL)) { phase in
                        switch phase {
                        case .success(let image):
                            image.resizable().aspectRatio(contentMode: .fill).frame(height: 300).clipped()
                        case .failure, .empty:
                            LinearGradient(gradient: Gradient(colors: [Color.appPurple.opacity(0.3), Color.appPurpleLight.opacity(0.2)]), startPoint: .topLeading, endPoint: .bottomTrailing)
                                .frame(height: 300)
                        @unknown default:
                            EmptyView()
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 20) {
                        if let universityName = news.universityName {
                            HStack(spacing: 8) {
                                Image(systemName: "star.fill").font(.system(size: 14)).foregroundColor(.appOrange)
                                Text(universityName).font(.system(size: 15, weight: .bold)).foregroundColor(.appPurple)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Capsule().fill(Color.appPurple.opacity(0.1)))
                        }
                        
                        Text(news.title).font(.system(size: 30, weight: .bold)).lineSpacing(6)
                        
                        HStack(spacing: 16) {
                            HStack(spacing: 6) {
                                Image(systemName: "clock.fill").font(.system(size: 14)).foregroundColor(.gray.opacity(0.7))
                                Text(news.formattedDate).font(.system(size: 15)).foregroundColor(.gray)
                            }
                            Circle().fill(Color.gray.opacity(0.5)).frame(width: 4, height: 4)
                            Text(news.category.rawValue).font(.system(size: 15, weight: .medium)).foregroundColor(.appPurple)
                        }
                        
                        Divider()
                        Text(news.subtitle).font(.system(size: 20, weight: .semibold)).foregroundColor(.gray.opacity(0.9)).lineSpacing(4)
                        Text(news.content).font(.system(size: 17)).lineSpacing(8)
                        
                        HStack(spacing: 16) {
                            Button(action: {}) {
                                HStack(spacing: 8) {
                                    Image(systemName: "square.and.arrow.up").font(.system(size: 18, weight: .semibold))
                                    Text("Share").font(.system(size: 16, weight: .semibold))
                                }
                                .foregroundColor(.appPurple)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(RoundedRectangle(cornerRadius: 14).fill(Color.appPurple.opacity(0.1)))
                            }
                            
                            Button(action: {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                    isBookmarked.toggle()
                                }
                            }) {
                                Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark").font(.system(size: 22, weight: .semibold))
                                    .foregroundColor(isBookmarked ? .white : .appPurple)
                                    .frame(width: 56, height: 56)
                                    .background(RoundedRectangle(cornerRadius: 14).fill(isBookmarked ? Color.appPurple : Color.appPurple.opacity(0.1)))
                            }
                        }
                    }
                    .padding(24)
                    .background(Color.white)
                }
            }
            .ignoresSafeArea(edges: .top)
            
            HStack {
                Button(action: { presentationMode.wrappedValue.dismiss() }) {
                    Image(systemName: "chevron.left").font(.system(size: 18, weight: .bold)).foregroundColor(.white)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(Color.black.opacity(0.5)))
                }
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 50)
        }
        .navigationBarHidden(true)
    }
}

// MARK: - ALL NEWS VIEW
struct AllNewsView: View {
    @StateObject private var viewModel = NewsViewModel()
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Button(action: { presentationMode.wrappedValue.dismiss() }) {
                        Image(systemName: "chevron.left").font(.system(size: 20, weight: .bold)).foregroundColor(.appPurple)
                    }
                    Text("All News").font(.system(size: 26, weight: .bold)).foregroundColor(.primary)
                    Spacer()
                }
                .padding()
                .background(Color.white)
                
                ScrollView {
                    LazyVStack(spacing: 20) {
                        ForEach(DataService.shared.newsList) { news in
                            NavigationLink {
                                NewsDetailView(news: news)
                            } label: {
                                NewsCard(news: news) { viewModel.toggleBookmark(for: news) }
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(20)
                    .padding(.bottom, 80)
                }
            }
        }
        .navigationBarHidden(true)
    }
}

struct NewsView_Previews: PreviewProvider {
    static var previews: some View {
        NewsView()
    }
}
