import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                // Tab 0: Home (News Feed)
                HomeView()
                    .tag(0)
                
                // Tab 1: UNT Analysis
                UNTAnalysisView()
                    .tag(1)
                
                // Tab 2: AI Button (placeholder)
                Color.clear
                    .tag(2)
                
                // Tab 3: Universities (Bookmarks)
                NewsView()
                    .tag(3)
                
                // Tab 4: Profile
                ProfileView()
                    .tag(4)
            }
 
            CustomTabBar(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(.keyboard)
    }
}

// MARK: - Custom Tab Bar
struct CustomTabBar: View {
    @Binding var selectedTab: Int
    @State private var showAISheet = false
    
    var body: some View {
        ZStack {
            // Tab Bar Background
            HStack(spacing: 0) {
                // HOME (News Feed)
                TabBarButton(
                    icon: "house.fill",
                    isSelected: selectedTab == 0,
                    action: { selectedTab = 0 }
                )
                
                // UNT Analysis
                TabBarButton(
                    icon: "chart.bar.fill",
                    isSelected: selectedTab == 1,
                    action: { selectedTab = 1 }
                )
                
                // AI Button Spacer
                Spacer()
                    .frame(width: 80)
                
                // UNIVERSITIES (Bookmarks)
                TabBarButton(
                    icon: "bookmark.fill",
                    isSelected: selectedTab == 3,
                    action: { selectedTab = 3 }
                )
                
                // PROFILE
                TabBarButton(
                    icon: "person.fill",
                    isSelected: selectedTab == 4,
                    action: { selectedTab = 4 }
                )
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 30)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: -5)
            )
            .padding(.horizontal)
            .padding(.bottom, 10)

            // AI Button (Center)
            Button(action: { showAISheet = true }) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.purple, Color.appPurple]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 70, height: 70)
                        .shadow(color: Color.appPurple.opacity(0.4), radius: 10, x: 0, y: 5)
                    
                    Text("AI")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            .offset(y: -15)
        }
        .sheet(isPresented: $showAISheet) {
            AIAssistantView()
        }
    }
}

// MARK: - Tab Bar Button
struct TabBarButton: View {
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? .appPurple : .gray)
            }
            .frame(maxWidth: .infinity)
        }
    }
}

// MARK: - AI Assistant View
struct AIAssistantView: View {
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [Color.appPurple, Color.appPurpleLight]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 100))
                        .foregroundColor(.white)
                    
                    Text("AI Assistant")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("Your personal university advisor")
                        .font(.system(size: 18))
                        .foregroundColor(.white.opacity(0.8))
                    
                    Text("Coming Soon")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 30)
                        .padding(.vertical, 12)
                        .background(
                            Capsule()
                                .fill(Color.white.opacity(0.2))
                        )
                }
            }
            .navigationBarItems(trailing: Button(action: {
                presentationMode.wrappedValue.dismiss()
            }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 28))
                    .foregroundColor(.white)
            })
        }
    }
}

struct MainTabView_Previews: PreviewProvider {
    static var previews: some View {
        MainTabView()
    }
}
