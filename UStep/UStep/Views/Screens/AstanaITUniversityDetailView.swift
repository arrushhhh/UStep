import SwiftUI

// MARK: - University Detail View
struct AstanaITUniversityDetailView : View {
    let university: University
    @State private var isBookmarked: Bool
    @Environment(\.presentationMode) var presentationMode
    
    init(university: University) {
        self.university = university
        _isBookmarked = State(initialValue: university.isBookmarked)
    }
    
    // Sample preview images
    private let previewImages = [
        "https://informburo.kz/storage/uploads/oldArticles/as4adzqyLGikpx0C.jpg",
        "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSFcW-xse11y2xfoQA40Lnm-GjTKvX-glm2yAJbTGfn&s",
        "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQMYjBR7bmr6nqKwrrZMpi1weGuT8hFFH-N5w&s",
        "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQlF-lHs-yUmkleA5csm9xUcfPEXNmtYKxbpQ&s"
    ]
    
    // Sample dormitory images
    private let dormitoryImages = [
        "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR0HsReo09wiy0csFXNqoXB7I1f_mtUY4k3ft8ho9vsiA&s",
        "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT6xp-0iv41O2_iXmsCU-UomGfv9PnewijK2t1PVP1r7A&s",
        "https://static-pano.maps.yandex.ru/v1/?panoid=1499686686_719838937_23_1713425497&size=500%2C240&azimuth=101.5&tilt=10&api_key=maps&signature=s4uF5MrXekzxCQwT9g-OKmMn4P_RENCGTxg9q_ZrOU8="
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
                                value: "Public (IT-focused)",
                                isFirst: true
                            )
                            
                            DetailRow(
                                label: "Students:",
                                value: "5,000+"
                            )
                            
                            DetailRow(
                                label: "International students:",
                                value: "Yes (15%)"
                            )
                            
                            DetailRow(
                                label: "Global ranking:",
                                value: "Top IT university Kazakhstan",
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
                                text: "High school diploma with strong math/ science grades"
                            )
                            
                            RequirementRow(
                                icon: "doc.text.fill",
                                text: "UNT 100+ or SAT 1200+ or equivalent"
                            )
                        }
                        
                        // MARK: - Language Requirements
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Language:")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(.primary)
                            
                            RequirementRow(
                                icon: "doc.text.fill",
                                text: "Programs available in English, Kazakh, and Russian"
                            )
                            
                            RequirementRow(
                                icon: "doc.text.fill",
                                text: "IELTS 5.5+ or TOEFL 70+ for English programs"
                            )
                        }
                        
                        // MARK: - IT Programs:
                        VStack(alignment: .leading, spacing: 12) {
                            Text("IT Programs:")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(.primary)
                            
                            RequirementRow(
                                icon: "doc.text.fill",
                                text: "Software Engineering & Computer Science"
                            )
                            
                            RequirementRow(
                                icon: "doc.text.fill",
                                text: "Artificial Intelligence & Machine Learning"
                            )
                            RequirementRow(
                                icon: "doc.text.fill",
                                text: "Data Science & Big Data Analytics"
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
                                
                                Text("$680 - $730")
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundColor(.primary)
                            }
                            .padding(.top, 6)
                        }
                        // MARK: - IT Programs:
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Tech Partners:")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(.primary)
                            
                            RequirementRow(
                                icon: "building.2.fill",
                                text: "Partnerships with Microsoft, Huawei, Samsung"
                            )
                            
                            RequirementRow(
                                icon: "briefcase.fill",
                                text: "Internship opportunities in tech companies"
                            )
                            RequirementRow(
                                icon: "person.2.fill",
                                text: "Guest lectures from industry professionals"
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
                                value: "admission.astanait.edu.kz"
                            )
                            
                            ContactRow(
                                icon: "envelope.fill",
                                label: "Email:",
                                value: "astanait.edu.kz"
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
struct AITUDetailRow: View {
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
struct AITURequirementRow: View {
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
struct AITUContactRow: View {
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
struct AITUUniversityDetailView_Previews: PreviewProvider {
    static var previews: some View {
        AstanaITUniversityDetailView(
            university: University(
                name: "Astana IT University",
                location: "Astana",
                region: "Kazakstan",
                imageURL: "https://egemen.kz/media/2022/04/11/it-1.jpg",
                rating: 4.9,
                majors: ["Software Engineering", "Cyber Security", "Engineering"],
                tuitionFee: "$680 - $730",
                description: "Astana IT University (AITU) is a modern university focused on IT, engineering and digital technologies in Astana, Kazakhstan.\nIt offers practice-oriented programs, strong industry connections, and an English-friendly learning environment for international students.",
                isBookmarked: false
            )
        )
    }
}
