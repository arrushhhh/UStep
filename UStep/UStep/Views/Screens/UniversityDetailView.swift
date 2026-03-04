import SwiftUI

// MARK: - University Detail View
struct UniversityDetailView: View {
    let university: University
    @State private var isBookmarked: Bool
    @Environment(\.presentationMode) var presentationMode
    
    init(university: University) {
        self.university = university
        _isBookmarked = State(initialValue: university.isBookmarked)
    }
    
    // Sample preview images
    private let previewImages = [
        "https://images.unsplash.com/photo-1555854877-bab0e564b8d5?w=400",
        "https://images.unsplash.com/photo-1522071820081-009f0129c71c?w=400",
        "https://images.unsplash.com/photo-1562790351-d273a961e0e9?w=400",
        "https://images.unsplash.com/photo-1571624436279-b272aff752b5?w=400"
    ]
    
    // Sample dormitory images
    private let dormitoryImages = [
        "https://images.unsplash.com/photo-1555854877-bab0e564b8d5?w=400",
        "https://images.unsplash.com/photo-1497366216548-37526070297c?w=400",
        "https://images.unsplash.com/photo-1481277542470-605612bd2d61?w=400"
    ]
    
    var body: some View {
        ZStack(alignment: .top) {
            Color.white.ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    
                    // MARK: - Hero Image
                    ZStack(alignment: .topLeading) {
                        AsyncImage(url: URL(string: university.imageURL)) { phase in
                            switch phase {
                            case .success(let image):
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(height: 280)
                                    .clipped()
                            case .failure, .empty:
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color.appPurple.opacity(0.3),
                                        Color.appPurpleLight.opacity(0.2)
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                                .frame(height: 280)
                            @unknown default:
                                EmptyView()
                            }
                        }
                  
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.black.opacity(0.3),
                                Color.clear
                            ]),
                            startPoint: .top,
                            endPoint: .center
                        )
                        .frame(height: 280)
           
                        HStack {
                            Button(action: {
                                presentationMode.wrappedValue.dismiss()
                            }) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(width: 44, height: 44)
                                    .background(
                                        Circle()
                                            .fill(Color.black.opacity(0.3))
                                            .blur(radius: 10)
                                    )
                            }
                            
                            Spacer()
                            
                            Button(action: {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                    isBookmarked.toggle()
                                }
                            }) {
                                Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                                    .font(.system(size: 24, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(width: 44, height: 44)
                                    .background(
                                        Circle()
                                            .fill(Color.black.opacity(0.3))
                                            .blur(radius: 10)
                                    )
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 50)
                        
                        // University Name on Image
                        VStack(alignment: .leading) {
                            Spacer()
                            
                            Text(university.name)
                                .font(.system(size: 36, weight: .bold))
                                .foregroundColor(.white)
                                .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
                                .padding(.horizontal, 20)
                                .padding(.bottom, 16)
                        }
                        .frame(height: 280)
                    }
                    
                    // MARK: - Main Content
                    VStack(alignment: .leading, spacing: 20) {
                        
                        // Location
                        HStack(spacing: 8) {
                            Image(systemName: "mappin.circle.fill")
                                .font(.system(size: 18))
                                .foregroundColor(.appPurple)
                            
                            Text("\(university.region), \(university.location)")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.appPurple)
                        }
                        .padding(.top, 16)
                        
                        // Description
                        Text(university.description.isEmpty ? "Yonsei University is one of the oldest and most prestigious universities in South Korea.\nIt is part of the famous \"SKY\" universities (Seoul National, Korea, Yonsei).\nYonsei is well known for business, international studies, medicine, and engineering." : university.description)
                            .font(.system(size: 16))
                            .foregroundColor(.gray)
                            .lineSpacing(5)
                        
                        // MARK: - Preview Section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Preview")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(.primary)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(previewImages.indices, id: \.self) { index in
                                        AsyncImage(url: URL(string: previewImages[index])) { phase in
                                            switch phase {
                                            case .success(let image):
                                                image
                                                    .resizable()
                                                    .aspectRatio(contentMode: .fill)
                                                    .frame(width: 150, height: 120)
                                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                                            case .failure, .empty:
                                                RoundedRectangle(cornerRadius: 16)
                                                    .fill(Color.gray.opacity(0.2))
                                                    .frame(width: 180, height: 160)
                                            @unknown default:
                                                EmptyView()
                                            }
                                        }
                                    }
                                }
                                .padding(.horizontal, 2)
                            }
                        }
                        
                        // MARK: - Detail Card
                        VStack(spacing: 0) {
                            DetailRow(
                                label: "University type:",
                                value: "Private",
                                isFirst: true
                            )
                            
                            DetailRow(
                                label: "Students:",
                                value: "38,000+"
                            )
                            
                            DetailRow(
                                label: "International students:",
                                value: "Yes"
                            )
                            
                            DetailRow(
                                label: "Global ranking:",
                                value: "Top university in Asia",
                                isLast: true
                            )
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.appPurple.opacity(0.15))
                        )
                        
                        // MARK: - Admission Requirements
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Admission Requirements")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(.primary)
                            
                            RequirementRow(
                                icon: "doc.text.fill",
                                text: "Academic: High school transcript + graduation certificate (and/or national exam certificate)"
                            )
                            
                            RequirementRow(
                                icon: "doc.text.fill",
                                text: "Standardized tests: SAT/ACT/A-Level/AP/IB etc."
                            )
                        }
                        
                        // MARK: - Language Requirements
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Language:")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(.primary)
                            
                            RequirementRow(
                                icon: "doc.text.fill",
                                text: "For English-taught: English proficiency proof required (TOEFL/IELTS/others)"
                            )
                            
                            RequirementRow(
                                icon: "doc.text.fill",
                                text: "For Chinese-English taught: HSK requirements apply + English proficiency"
                            )
                        }
                        
                        // MARK: - Dormitory Section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Dormitory")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(.primary)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(dormitoryImages.indices, id: \.self) { index in
                                        AsyncImage(url: URL(string: dormitoryImages[index])) { phase in
                                            switch phase {
                                            case .success(let image):
                                                image
                                                    .resizable()
                                                    .aspectRatio(contentMode: .fill)
                                                    .frame(width: 150, height: 120)
                                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                                            case .failure, .empty:
                                                RoundedRectangle(cornerRadius: 16)
                                                    .fill(Color.gray.opacity(0.2))
                                                    .frame(width: 180, height: 160)
                                            @unknown default:
                                                EmptyView()
                                            }
                                        }
                                    }
                                }
                                .padding(.horizontal, 2)
                            }
                            
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Available: Yes")
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundColor(.primary)
                                
                                Text("Type: Single / Shared rooms")
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundColor(.primary)
                                
                                Text("Cost: USD 1,000 – 1,500 per semester")
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundColor(.primary)
                            }
                            .padding(.top, 6)
                        }
                        
                        // MARK: - Contacts & Apply
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Contacts & Apply")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(.primary)
                            
                            ContactRow(
                                icon: "globe",
                                label: "Website:",
                                value: "yonsei.ac.kr"
                            )
                            
                            ContactRow(
                                icon: "envelope.fill",
                                label: "Email:",
                                value: "international@yonsei.ac.kr"
                            )
                        }
                        .padding(.bottom, 30)
                    }
                    .padding(.horizontal, 20)
                }
            }
            .ignoresSafeArea(edges: .top)
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Detail Row Component
struct DetailRow: View {
    let label: String
    let value: String
    var isFirst: Bool = false
    var isLast: Bool = false
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 17, weight: .medium))
                .foregroundColor(.primary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(.primary)
                .multilineTextAlignment(.trailing)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            VStack(spacing: 0) {
                if !isFirst {
                    Divider()
                        .padding(.leading, 20)
                }
                Spacer()
            }
        )
    }
}

// MARK: - Requirement Row Component
struct RequirementRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.appPurple.opacity(0.15))
                    .frame(width: 40, height: 40)
                
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.appPurple)
            }
            
            Text(text)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.primary)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
            
            Spacer(minLength: 0)
        }
    }
}

// MARK: - Contact Row Component
struct ContactRow: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.black)
                    .frame(width: 44, height: 44)
                
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                
                Text(value)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.primary)
            }
            
            Spacer()
        }
    }
}

// MARK: - Preview
struct UniversityDetailView_Previews: PreviewProvider {
    static var previews: some View {
        UniversityDetailView(
            university: University(
                name: "Yonsei University",
                location: "Seoul",
                region: "Korea",
                imageURL: "https://images.unsplash.com/photo-1564981797816-1043664bf78d?w=800",
                rating: 4.9,
                majors: ["Business", "Medicine", "Engineering"],
                tuitionFee: "$10,000 - $15,000",
                description: "Yonsei University is one of the oldest and most prestigious universities in South Korea.",
                isBookmarked: false
            )
        )
    }
}
