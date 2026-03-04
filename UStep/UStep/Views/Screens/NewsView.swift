import SwiftUI

// MARK: - ГЛАВНЫЙ VIEW
struct NewsView: View {
    @StateObject private var viewModel = UniversityViewModel()
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    HomeHeaderView()
                    
                    // Content
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 20) {
                            // Kazakhstan
                            NavigationLink {
                                UniversityListView(category: .kazakhstan)
                            } label: {
                                CategoryButtonView(icon: "🇰🇿", title: "Kazakhstan")
                            }
                            .padding(.horizontal, 20)
                            
                            // World Wide
                            NavigationLink {
                                WorldWideView()
                            } label: {
                                CategoryButtonView(icon: "globe", title: "World Wide")
                            }
                            .padding(.horizontal, 20)
                            
                            // Stats
                            StatsCardsView().padding(.horizontal, 20)
                        }
                        .padding(.top, 25)
                        .padding(.bottom, 120)
                    }
                }
            }
            .navigationBarHidden(true)
        }
    }
}

// MARK: - HOME HEADER
struct HomeHeaderView: View {
    @State private var titleAnimation = false
    @State private var searchText = ""
    
    var body: some View {
        VStack(spacing: 24) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 0) {
                        Text("Univercities").font(.system(size: 44, weight: .black)).foregroundColor(.white)
                        Text(".").font(.system(size: 44, weight: .black)).foregroundColor(.appOrange)
                            .scaleEffect(titleAnimation ? 1.2 : 1.0)
                            .animation(Animation.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: titleAnimation)
                    }
                    Text("Find your perfect university").font(.system(size: 16, weight: .medium)).foregroundColor(.white.opacity(0.8))
                }
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 25)
            .onAppear { titleAnimation = true }
            
            SearchBar(text: $searchText, placeholder: "Search Universities")
                .padding(.horizontal, 20)
                .padding(.bottom, 25)
        }
        .background(
            ZStack {
                LinearGradient(gradient: Gradient(colors: [Color.appPurple, Color.appPurpleLight]), startPoint: .topLeading, endPoint: .bottomTrailing)
                Circle().fill(Color.white.opacity(0.1)).frame(width: 200, height: 200).blur(radius: 50).offset(x: -100, y: -50)
                Circle().fill(Color.appOrange.opacity(0.1)).frame(width: 150, height: 150).blur(radius: 40).offset(x: 150, y: 50)
            }
            .clipShape(RoundedRectangle(cornerRadius: 35))
            .ignoresSafeArea(edges: .top)
        )
    }
}

// MARK: - CATEGORY BUTTON
struct CategoryButtonView: View {
    let icon: String
    let title: String
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle().fill(LinearGradient(gradient: Gradient(colors: [Color.white.opacity(0.3), Color.white.opacity(0.1)]), startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 56, height: 56)
                if icon.count == 1 {
                    Text(icon).font(.system(size: 32))
                } else {
                    Image(systemName: icon).font(.system(size: 26, weight: .semibold)).foregroundColor(.white)
                }
            }
            Text(title).font(.system(size: 22, weight: .bold)).foregroundColor(.white)
            Spacer()
            Image(systemName: "chevron.right").font(.system(size: 20, weight: .bold)).foregroundColor(.white.opacity(0.8))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 20)
        .background(
            ZStack {
                LinearGradient(gradient: Gradient(colors: [Color.appPurple, Color.appPurpleLight]), startPoint: .topLeading, endPoint: .bottomTrailing)
                LinearGradient(gradient: Gradient(colors: [Color.white.opacity(0.2), Color.clear]), startPoint: .topLeading, endPoint: .center)
            }
        )
        .cornerRadius(20)
        .shadow(color: Color.appPurple.opacity(0.3), radius: 15, x: 0, y: 8)
    }
}

// MARK: - STATS CARDS
struct StatsCardsView: View {
    var body: some View {
        HStack(spacing: 15) {
            StatsCard(icon: "building.2.fill", value: "500+", title: "Universities", color: .blue)
            StatsCard(icon: "graduationcap.fill", value: "50K+", title: "Students", color: .green)
            StatsCard(icon: "globe", value: "50+", title: "Countries", color: .orange)
        }
    }
}

struct StatsCard: View {
    let icon: String
    let value: String
    let title: String
    let color: Color
    @State private var isAnimating = false
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon).font(.system(size: 24, weight: .semibold)).foregroundColor(color)
            Text(value).font(.system(size: 20, weight: .bold)).foregroundColor(.primary)
            Text(title).font(.system(size: 11, weight: .medium)).foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.white).shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5))
        .scaleEffect(isAnimating ? 1.0 : 0.8)
        .opacity(isAnimating ? 1.0 : 0.0)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.1)) {
                isAnimating = true
            }
        }
    }
}

// MARK: - UNIVERSITY LIST VIEW
struct UniversityListView: View {
    let category: UniversityCategoryType
    @StateObject private var viewModel = UniversityViewModel()
    @Environment(\.presentationMode) var presentationMode
    @State private var searchText = ""
    
    var universities: [University] {
        category == .kazakhstan ? viewModel.kazakhstanUniversities : viewModel.worldWideUniversities
    }
    
    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            
            VStack(spacing: 0) {
                PremiumNavigationHeader(title: category == .kazakhstan ? "Kazakhstan" : "World Wide", onBack: { presentationMode.wrappedValue.dismiss() })
                
                SearchBar(text: $searchText, placeholder: "Search Universities")
                    .padding(.horizontal, 20)
                    .padding(.bottom, 16)
                    .background(Color.appPurple)
                
                FilterBar(category: category, showFilterSheet: $viewModel.showFilterSheet)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 16) {
                        ForEach(universities) { university in
                            NavigationLink {
                                UniversityDetailView(university: university)
                            } label: {
                                UniversityCard(university: university, onBookmarkTap: { viewModel.toggleBookmark(for: university) })
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 100)
                }
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $viewModel.showFilterSheet) {
            FilterSheetView(regions: viewModel.availableRegions, selectedRegion: $viewModel.filterOptions.selectedRegion, selectedMajor: $viewModel.filterOptions.selectedMajor)
        }
    }
}

// MARK: - PREMIUM NAVIGATION HEADER
struct PremiumNavigationHeader: View {
    let title: String
    let onBack: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            Button(action: onBack) {
                Image(systemName: "chevron.left").font(.system(size: 20, weight: .bold)).foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Color.white.opacity(0.2)))
            }
            Text(title).font(.system(size: 32, weight: .bold)).foregroundColor(.white)
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 50)
        .padding(.bottom, 20)
        .background(LinearGradient(gradient: Gradient(colors: [Color.appPurple, Color.appPurpleLight]), startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea(edges: .top))
    }
}

// MARK: - FILTER BAR
struct FilterBar: View {
    let category: UniversityCategoryType
    @Binding var showFilterSheet: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            Button(action: { showFilterSheet = true }) {
                HStack(spacing: 8) {
                    Image(systemName: "slider.horizontal.3").font(.system(size: 14, weight: .semibold))
                    Text("Filter").font(.system(size: 15, weight: .semibold))
                }
                .foregroundColor(.appPurple)
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(Capsule().fill(Color.white).shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 4))
            }
            
            if category == .kazakhstan {
                FilterChip(title: "Region", icon: "mappin.circle.fill")
                FilterChip(title: "Major", icon: "book.fill")
            }
            Spacer()
        }
    }
}

struct FilterChip: View {
    let title: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon).font(.system(size: 11))
            Text(title).font(.system(size: 14, weight: .medium))
        }
        .foregroundColor(.gray)
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Capsule().fill(Color.white).shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2))
    }
}

// ❌ УДАЛЕНО: struct UniversityDetailView (старая версия)
// ✅ Теперь используется НОВАЯ версия из отдельного файла UniversityDetailView.swift!

// MARK: - FILTER SHEET VIEW
struct FilterSheetView: View {
    let regions: [String]
    @Binding var selectedRegion: String?
    @Binding var selectedMajor: String?
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                VStack(spacing: 0) {
                    HStack {
                        Button(action: { presentationMode.wrappedValue.dismiss() }) {
                            Image(systemName: "chevron.left").font(.system(size: 18, weight: .semibold)).foregroundColor(.appPurple)
                        }
                        Text("Choose Region").font(.system(size: 20, weight: .bold)).foregroundColor(.primary)
                        Spacer()
                        if selectedRegion != nil {
                            Button(action: {
                                selectedRegion = nil
                                presentationMode.wrappedValue.dismiss()
                            }) {
                                Text("Clear").font(.system(size: 16, weight: .semibold)).foregroundColor(.appPurple)
                            }
                        }
                    }
                    .padding()
                    .background(Color.white)
                    
                    Divider()
                    
                    ScrollView {
                        VStack(spacing: 0) {
                            ForEach(regions, id: \.self) { region in
                                Button(action: {
                                    selectedRegion = region
                                    presentationMode.wrappedValue.dismiss()
                                }) {
                                    HStack {
                                        Text(region).font(.system(size: 17, weight: selectedRegion == region ? .semibold : .regular)).foregroundColor(.primary)
                                        Spacer()
                                        if selectedRegion == region {
                                            Image(systemName: "checkmark.circle.fill").font(.system(size: 22)).foregroundColor(.appPurple)
                                        }
                                    }
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 16)
                                    .background(selectedRegion == region ? Color.appPurple.opacity(0.05) : Color.clear)
                                }
                                if region != regions.last {
                                    Divider().padding(.leading, 20)
                                }
                            }
                        }
                    }
                }
            }
            .navigationBarHidden(true)
        }
    }
}

// MARK: - WORLD WIDE VIEW
struct WorldWideView: View {
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            VStack(spacing: 0) {
                PremiumNavigationHeader(title: "World Wide", onBack: { presentationMode.wrappedValue.dismiss() })
                
                SearchBar(text: .constant(""), placeholder: "Search Universities")
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                    .background(Color.appPurple)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        ForEach(DataService.worldWideContinents) { continent in
                            NavigationLink {
                                UniversityListView(category: .worldwide)
                            } label: {
                                CategoryButtonView(icon: continent.icon, title: continent.name)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 100)
                }
            }
        }
        .navigationBarHidden(true)
    }
}

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
    }
}
