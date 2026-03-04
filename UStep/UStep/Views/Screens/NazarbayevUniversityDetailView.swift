import SwiftUI

// MARK: - University Detail View
struct NUDetailView : View {
    let university: University
    @State private var isBookmarked: Bool
    @Environment(\.presentationMode) var presentationMode
    
    init(university: University) {
        self.university = university
        _isBookmarked = State(initialValue: university.isBookmarked)
    }
    
    // Sample preview images
    private let previewImages = [
        "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTSBMpv2g-CJGlDLHDpry27LQnZVwJAO1pb0Q&s",
        "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT7XAxIuCGdx0CiTrdTZFE7u66BJYrJ0PgZWg&s",
        "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRzc74RUnQhcy2PyioVAgASypMW4W7_gTgvZw&s",
        "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR7FpL8GsoluVKiXMJ8t0XCCDNC_3kSCYqJEg&s"
    ]
    
    // Sample dormitory images
    private let dormitoryImages = [
        "https://weproject.media/media/userfiles/images/%D0%B4%D0%B5%D0%B2%D0%B0%D0%B9%D1%81%D1%8B%20%D0%B4%D0%BB%D1%8F%20%20(8).jpg",
        "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSdAsbF_uCBoIG13toKtDvre8ksVnU1KggiSA&s",
        "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRI8SJ1XZjfKAb3I-d3lXIYBSJfvTQdsWschA&s"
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
                        Text(university.description.isEmpty ? "Astana IT University is Kazakhstan's leading IT university, established to train highly qualified IT specialists.AITU partners with global tech companies and offers international programs." : university.description)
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
                                value: "Public Research",
                                isFirst: true
                            )
                            
                            DetailRow(
                                label: "Students:",
                                value: "7,000+"
                            )
                            
                            DetailRow(
                                label: "International students:",
                                value: "Yes (30%)"
                            )
                            
                            DetailRow(
                                label: "Global ranking:",
                                value: "Top university in Kazakhstan",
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
                                text: "High school diploma with excellent grades (GPA 4.0+)"
                            )
                            
                            RequirementRow(
                                icon: "doc.text.fill",
                                text: " / SAT (1400+) or UNT (120+) or IB (35+)"
                            )
                            
                            RequirementRow(
                                icon: "doc.text.fill",
                                text: "Personal statement and motivation letter"
                            )
                        }
                        
                        // MARK: - Language Requirements
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Language:")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(.primary)
                            
                            RequirementRow(
                                icon: "doc.text.fill",
                                text: "IELTS 6.5+ or TOEFL 90+ (all programs in English)"
                            )
                            
                            RequirementRow(
                                icon: "doc.text.fill",
                                text: "Some programs require Kazakh/ Russian knowledge"
                            )
                        }
                        
                        // MARK: - Scholarships:
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Scholarships:")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(.primary)
                            
                            RequirementRow(
                                icon: "star.fill",
                                text: "Full scholarships: tuition + stipend for top students"
                            )
                            
                            RequirementRow(
                                icon: "star.fill",
                                text: "Partial scholarships (50-75%) available"
                            )
                            RequirementRow(
                                icon: "star.fill",
                                text: "Merit-based financial aid packages"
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
                                Text("Available: Yes (on-campus)")
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundColor(.primary)
                                
                                Text("Type: Single and double rooms")
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundColor(.primary)
                                
                                Text("FREE for scholarship students /$1,200/sem")
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundColor(.primary)
                            }
                            .padding(.top, 6)
                        }
                        // MARK: - Language Requirements
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Campus Life:")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(.primary)
                            
                            RequirementRow(
                                icon: "building.2.fill",
                                text: "Modern campus with state-of-the-art facilities"
                            )
                            
                            RequirementRow(
                                icon: "fork.knife",
                                text: "Multiple dining halls with international cuisine"
                            )
                            
                            RequirementRow(
                                icon: "figure.run",
                                text: "Sports complex, gym, pool, outdoor facilities"
                            )

                            RequirementRow(
                                icon: "person.3.fill",
                                text: "100+ student clubs (academics, arts, sports)"
                            )

                        }
                        
                        // MARK: - Contacts & Apply
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Contacts")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(.primary)
                            
                            ContactRow(
                                icon: "globe",
                                label: "Website:",
                                value: "nu.edu.kz"
                            )
                            
                            ContactRow(
                                icon: "envelope.fill",
                                label: "Email:",
                                value: "admissions@nu.edu.kz"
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
struct NUDetailRow: View {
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
struct NURequirementRow: View {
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
struct NUContactRow: View {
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
struct NUUniversityDetailView_Previews: PreviewProvider {
    static var previews: some View {
        NUDetailView(
            university: University(
                name: "Nazarbaev University",
                location: "Astana",
                region: "Kazakstan",
                imageURL: "https://abai.kz/content/uploads/2023/09/univer.c545faf2f1af67d19a0e-1000x_.jpg?token=f04ce3dc45aad9ee9e4823701b98816b",
                rating: 4.9,
                majors: ["Software Engineering", "Cyber Security", "Engineering"],
                tuitionFee: "$680 - $730",
                description: "Nazarbayev University is Kazakhstan's first autonomous research university, established in 2010 in Astana.The university offers world-class education with international faculty and partnerships with leading global universities",
                isBookmarked: false
            )
        )
    }
}
