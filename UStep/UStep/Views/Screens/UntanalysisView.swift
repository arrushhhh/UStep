import SwiftUI

// MARK: - UNT Analysis View (UPDATED TO USE CERTIFICATES)
struct UNTAnalysisView: View {
    @StateObject private var dataService = DataService.shared
    @State private var selectedTab = 0
    @State private var showResults = false
    @State private var analysisCompleted = false
    
    // Manual Scores (Tab 1)
    @State private var mathLiteracy: Double = 0
    @State private var readingLiteracy: Double = 0
    @State private var historyKZ: Double = 0
    @State private var subject1Score: Double = 0
    @State private var subject2Score: Double = 0
    
    // Selections
    @State private var selectedSubject1: String = ""
    @State private var selectedSubject2: String = ""
    @State private var selectedField: String = ""
    @State private var selectedLocation: String = ""
    
    // Dropdowns
    @State private var showSubject1Picker = false
    @State private var showSubject2Picker = false
    @State private var showFieldPicker = false
    @State private var showLocationPicker = false
    
    // ✅ Certificate selection for "By Certificate" tab
    @State private var selectedCertificateID: UUID?
    
    var body: some View {
        ZStack {
            Color(UIColor.systemGroupedBackground).ignoresSafeArea()
            
            VStack(spacing: 0) {
                
                // MARK: - Header
                ZStack {
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(red: 0.42, green: 0.27, blue: 0.77),
                            Color(red: 0.52, green: 0.35, blue: 0.85)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .ignoresSafeArea(edges: .top)
                    
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(alignment: .firstTextBaseline, spacing: 0) {
                            Text("UNT Analysis")
                                .font(.system(size: 44, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text(".")
                                .font(.system(size: 44, weight: .bold))
                                .foregroundColor(.orange)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 30)
                    .padding(.top, 60)
                    .padding(.bottom, 40)
                }
                .frame(height: 200)
                
                // MARK: - Tab Selector
                HStack(spacing: 12) {
                    TabButton(
                        title: "By Certificate",
                        isSelected: selectedTab == 0,
                        action: { selectedTab = 0 }
                    )
                    
                    TabButton(
                        title: "Manual Scores",
                        isSelected: selectedTab == 1,
                        action: { selectedTab = 1 }
                    )
                }
                .padding(.horizontal, 20)
                .padding(.top, -30)
                .padding(.bottom, 20)
                
                // MARK: - Content
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        
                        if selectedTab == 0 {
                            // ✅ BY CERTIFICATE TAB
                            byCertificateContent
                        } else {
                            // Manual Scores Tab (не трогаем)
                            manualScoresContent
                        }
                    }
                    .padding(.bottom, 100)
                }
            }
            
            // Calculate Button
            if !showResults {
                VStack {
                    Spacer()
                    
                    Button(action: {
                        withAnimation(.spring()) {
                            showResults = true
                        }
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 18, weight: .semibold))
                            
                            Text("Calculate Results")
                                .font(.system(size: 18, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.purple, Color.purple.opacity(0.8)]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(16)
                        .shadow(color: Color.purple.opacity(0.4), radius: 15, x: 0, y: 8)
                    }
                    .disabled(selectedTab == 0 && selectedCertificateID == nil) // ✅ Disable if no certificate selected
                    .opacity((selectedTab == 0 && selectedCertificateID == nil) ? 0.5 : 1.0)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            } else if showResults && !analysisCompleted && !selectedField.isEmpty && !selectedLocation.isEmpty {
                VStack {
                    Spacer()
                    
                    Button(action: {
                        withAnimation(.spring()) {
                            analysisCompleted = true
                        }
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "chart.bar.fill")
                                .font(.system(size: 18, weight: .semibold))
                            
                            Text("Start Analysis")
                                .font(.system(size: 18, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.purple, Color.pink]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(16)
                        .shadow(color: Color.purple.opacity(0.4), radius: 15, x: 0, y: 8)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            } else if analysisCompleted {
                VStack {
                    Spacer()
                    
                    Button(action: {
                        withAnimation(.spring()) {
                            analysisCompleted = false
                        }
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 18, weight: .semibold))
                            
                            Text("Recalculate")
                                .font(.system(size: 18, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.purple, Color.blue]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(16)
                        .shadow(color: Color.purple.opacity(0.4), radius: 15, x: 0, y: 8)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
        }
        .sheet(isPresented: $showSubject1Picker) {
            SubjectPickerView(selectedSubject: $selectedSubject1, showPicker: $showSubject1Picker)
        }
        .sheet(isPresented: $showSubject2Picker) {
            SubjectPickerView(selectedSubject: $selectedSubject2, showPicker: $showSubject2Picker)
        }
        .sheet(isPresented: $showFieldPicker) {
            FieldPickerView(selectedField: $selectedField, showPicker: $showFieldPicker, selectedTab: $selectedTab)
        }
        .sheet(isPresented: $showLocationPicker) {
            LocationPickerView(selectedLocation: $selectedLocation, showPicker: $showLocationPicker, selectedTab: $selectedTab)
        }
    }
    
    // ✅ Computed property для доступных сертификатов
    private var availableCerts: [Certificate] {
        (dataService.currentUser?.certificates ?? []).filter { cert in
            cert.type == .ielts || cert.type == .sat || cert.type == .toefl
        }
    }
    
    // MARK: - BY CERTIFICATE CONTENT
    private var byCertificateContent: some View {
        VStack(spacing: 20) {
            // Certificate Selection Card
            VStack(alignment: .leading, spacing: 16) {
                Text("Select Your Certificate")
                    .font(.system(size: 22, weight: .bold))
                    .padding(.top, 4)
                
                if availableCerts.isEmpty {
                    // No certificates
                    VStack(spacing: 12) {
                        Image(systemName: "doc.text")
                            .font(.system(size: 50))
                            .foregroundColor(.gray.opacity(0.5))
                        
                        Text("No certificates added")
                            .font(.system(size: 16))
                            .foregroundColor(.gray)
                        
                        Text("Add certificates in your Profile")
                            .font(.system(size: 14))
                            .foregroundColor(.gray.opacity(0.7))
                        
                        // ✅ ДОБАВЛЕНО: кнопка перехода в профиль
                        Button(action: {
                            // User can navigate to profile tab manually
                        }) {
                            Text("Go to Profile →")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.appPurple)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.appPurple.opacity(0.1))
                                )
                        }
                        .padding(.top, 8)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                } else {
                    ForEach(availableCerts) { cert in
                        CertificateSelectionCard(
                            certificate: cert,
                            isSelected: selectedCertificateID == cert.id,
                            onTap: {
                                selectedCertificateID = cert.id
                            }
                        )
                    }
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(Color.purple.opacity(0.3), lineWidth: 2)
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color.white)
                    )
            )
            .padding(.horizontal, 20)
            
            // ✅ Показываем только Field и Location выбор (убрали блок с баллами)
            if let certID = selectedCertificateID, !availableCerts.isEmpty, showResults {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 10) {
                        Image(systemName: "graduationcap.fill")
                            .font(.system(size: 22))
                        Text("Fields")
                            .font(.system(size: 22, weight: .bold))
                    }
                    
                    Button(action: { showFieldPicker = true }) {
                        HStack {
                            Text(selectedField.isEmpty ? "What field excites you?" : selectedField)
                                .font(.system(size: 16))
                                .foregroundColor(selectedField.isEmpty ? .gray : .primary)
                            
                            Spacer()
                            
                            Image(systemName: "chevron.down")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 18)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(UIColor.systemGray6))
                        )
                    }
                }
                .padding(.horizontal, 20)
                
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 10) {
                        Image(systemName: "mappin.circle.fill")
                            .font(.system(size: 22))
                            .foregroundColor(.red)
                        Text("Preferred Location")
                            .font(.system(size: 22, weight: .bold))
                    }
                    
                    Button(action: { showLocationPicker = true }) {
                        HStack {
                            Text(selectedLocation.isEmpty ? "Where do you want to study?" : selectedLocation)
                                .font(.system(size: 16))
                                .foregroundColor(selectedLocation.isEmpty ? .gray : .primary)
                            
                            Spacer()
                            
                            Image(systemName: "chevron.down")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 18)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(UIColor.systemGray6))
                        )
                    }
                }
                .padding(.horizontal, 20)
                
                if analysisCompleted {
                    resultsSection
                }
            }
        }
    }
    
    // MARK: - MANUAL SCORES CONTENT (НЕ ТРОГАЕМ)
    private var manualScoresContent: some View {
        VStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 16) {
                Text("Let's Find Your Perfect University!")
                    .font(.system(size: 22, weight: .bold))
                    .padding(.top, 4)
                
                ScoreCard(
                    title: "Mathematical Literacy",
                    score: $mathLiteracy,
                    maxScore: 10,
                    color: .purple
                )
                
                ScoreCard(
                    title: "Reading Literacy",
                    score: $readingLiteracy,
                    maxScore: 10,
                    color: .purple
                )
                
                ScoreCard(
                    title: "History of Kazakhstan",
                    score: $historyKZ,
                    maxScore: 20,
                    color: .purple
                )
                
                SubjectCard(
                    title: "Subject Combination 1",
                    selectedSubject: $selectedSubject1,
                    score: $subject1Score,
                    showPicker: $showSubject1Picker
                )
                
                SubjectCard(
                    title: "Subject Combination 2",
                    selectedSubject: $selectedSubject2,
                    score: $subject2Score,
                    showPicker: $showSubject2Picker
                )
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(Color.purple.opacity(0.3), lineWidth: 2)
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color.white)
                    )
            )
            .padding(.horizontal, 20)
            
            if showResults {
                VStack(spacing: 16) {
                    Text("Your Average Score")
                        .font(.system(size: 22, weight: .bold))
                    
                    Text("\(totalScore)")
                        .font(.system(size: 64, weight: .bold))
                        .foregroundColor(.purple)
                    
                    HStack(spacing: 6) {
                        Image(systemName: "target")
                            .font(.system(size: 16))
                        Text("Great!")
                            .font(.system(size: 16, weight: .medium))
                    }
                    .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 28)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color.purple.opacity(0.08))
                )
                .padding(.horizontal, 20)
                
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 10) {
                        Image(systemName: "graduationcap.fill")
                            .font(.system(size: 22))
                        Text("Fields")
                            .font(.system(size: 22, weight: .bold))
                    }
                    
                    Button(action: { showFieldPicker = true }) {
                        HStack {
                            Text(selectedField.isEmpty ? "What field excites you?" : selectedField)
                                .font(.system(size: 16))
                                .foregroundColor(selectedField.isEmpty ? .gray : .primary)
                            
                            Spacer()
                            
                            Image(systemName: "chevron.down")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 18)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(UIColor.systemGray6))
                        )
                    }
                }
                .padding(.horizontal, 20)
                
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 10) {
                        Image(systemName: "mappin.circle.fill")
                            .font(.system(size: 22))
                            .foregroundColor(.red)
                        Text("Preferred Location")
                            .font(.system(size: 22, weight: .bold))
                    }
                    
                    Button(action: { showLocationPicker = true }) {
                        HStack {
                            Text(selectedLocation.isEmpty ? "Where do you want to study?" : selectedLocation)
                                .font(.system(size: 16))
                                .foregroundColor(selectedLocation.isEmpty ? .gray : .primary)
                            
                            Spacer()
                            
                            Image(systemName: "chevron.down")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 18)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(UIColor.systemGray6))
                        )
                    }
                }
                .padding(.horizontal, 20)
                
                if analysisCompleted {
                    resultsSection
                }
            }
        }
    }
    
    private var resultsSection: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                Text("🎉")
                    .font(.system(size: 40))
                
                VStack(alignment: .leading, spacing: 6) {
                    Text("Amazing Results!")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("Your AI-powered career roadmap is ready. Let's explore your future!")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.95))
                        .lineLimit(2)
                }
                
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 22)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.2, green: 0.5, blue: 1.0),
                        Color(red: 0.6, green: 0.3, blue: 0.9),
                        Color(red: 1.0, green: 0.3, blue: 0.6)
                    ]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(20)
            .padding(.horizontal, 20)
            
            VStack(spacing: 14) {
                HStack(spacing: 8) {
                    Image(systemName: "rosette")
                        .font(.system(size: 22))
                        .foregroundColor(.purple)
                    
                    Text("Your Career Readiness Score")
                        .font(.system(size: 16, weight: .semibold))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                Text("\(careerReadinessScore)%")
                    .font(.system(size: 52, weight: .bold))
                    .foregroundColor(.purple)
                
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 14)
                        
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.purple)
                            .frame(width: geometry.size.width * CGFloat(careerReadinessScore) / 100, height: 14)
                    }
                }
                .frame(height: 14)
            }
            .padding(22)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 6)
            )
            .padding(.horizontal, 20)
            
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Image(systemName: "graduationcap.fill")
                        .font(.system(size: 20))
                    Text("Top University Matches")
                        .font(.system(size: 22, weight: .bold))
                    
                    Spacer()
                    
                    Text("\(matchedUniversities.count) matches")
                        .font(.system(size: 15))
                        .foregroundColor(.purple)
                }
                .padding(.horizontal, 20)
                
                ForEach(Array(matchedUniversities.enumerated()), id: \.offset) { index, university in
                    UNTUniversityCard(
                        name: university.name,
                        location: university.city,
                        field: university.field,
                        matchScore: university.matchScore,
                        chanceLevel: university.chance
                    )
                }
            }
            
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 10) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.system(size: 20))
                        .foregroundColor(.purple)
                    
                    Text("Recommended Career Paths")
                        .font(.system(size: 22, weight: .bold))
                }
                
                Text("Top career options aligned with your profile")
                    .font(.system(size: 15))
                    .foregroundColor(.gray)
                
                VStack(alignment: .leading, spacing: 10) {
                    if selectedTab == 0 {
                        // ✅ For certificate-based: show general careers
                        HStack(spacing: 10) {
                            CareerPill(title: "Business Analyst")
                            CareerPill(title: "Data Scientist")
                        }
                        HStack(spacing: 10) {
                            CareerPill(title: "Project Manager")
                            CareerPill(title: "Software Engineer")
                        }
                    } else if (selectedSubject1 == "Mathematics" && selectedSubject2 == "Informatics") ||
                       (selectedSubject1 == "Informatics" && selectedSubject2 == "Mathematics") {
                        // IT careers
                        HStack(spacing: 10) {
                            CareerPill(title: "Software Engineer")
                            CareerPill(title: "Data Scientist")
                        }
                        HStack(spacing: 10) {
                            CareerPill(title: "AI Specialist")
                            CareerPill(title: "Cybersecurity Expert")
                        }
                        HStack(spacing: 10) {
                            CareerPill(title: "Full Stack Developer")
                        }
                    } else if (selectedSubject1 == "World History" && selectedSubject2 == "Law Basics") ||
                              (selectedSubject1 == "Law Basics" && selectedSubject2 == "World History") {
                        // Law/Politics careers
                        HStack(spacing: 10) {
                            CareerPill(title: "Lawyer")
                            CareerPill(title: "Political Analyst")
                        }
                        HStack(spacing: 10) {
                            CareerPill(title: "Diplomat")
                            CareerPill(title: "Policy Advisor")
                        }
                        HStack(spacing: 10) {
                            CareerPill(title: "Legal Consultant")
                        }
                    } else {
                        // Default careers
                        HStack(spacing: 10) {
                            CareerPill(title: "Psychologist")
                            CareerPill(title: "Sociologist")
                        }
                        HStack(spacing: 10) {
                            CareerPill(title: "Social Worker")
                            CareerPill(title: "Anthropologist")
                        }
                        HStack(spacing: 10) {
                            CareerPill(title: "Policy Analyst")
                        }
                    }
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.purple.opacity(0.3), lineWidth: 2)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.white)
                    )
            )
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
    }
    
    // ✅ Calculate score based on selected certificate
    private var certificateScore: Int {
        guard let certID = selectedCertificateID,
              let cert = dataService.currentUser?.certificates.first(where: { $0.id == certID }),
              let scores = cert.scores else {
            return 0
        }
        
        switch cert.type {
        case .ielts:
            if let overall = scores["overall"], let score = Double(overall) {
                return Int(score * 15) // Convert 9.0 scale to ~135
            }
        case .sat:
            if let total = scores["total"], let score = Double(total) {
                return Int(score / 12) // Convert 1600 to ~133
            }
        case .toefl:
            if let total = scores["total"], let score = Double(total) {
                return Int(score * 1.1) // Convert 120 to ~132
            }
        case .unt:
            break
        }
        
        return 0
    }
    
    private var totalScore: Int {
        if selectedTab == 0 {
            return certificateScore
        } else {
            return Int(mathLiteracy + readingLiteracy + historyKZ + subject1Score + subject2Score)
        }
    }
    
    private var careerReadinessScore: Int {
        let total = totalScore
        
        if selectedTab == 0 {
            // Certificate-based scoring
            if total >= 120 {
                return 90
            } else if total >= 90 {
                return 70
            } else {
                return 50
            }
        } else {
            // Manual scoring logic
            let isMathCS = (selectedSubject1 == "Mathematics" && selectedSubject2 == "Computer Science") ||
                           (selectedSubject1 == "Computer Science" && selectedSubject2 == "Mathematics")
            
            let isHistoryLaw = (selectedSubject1 == "World History" && selectedSubject2 == "Law Basics") ||
                              (selectedSubject1 == "Law Basics" && selectedSubject2 == "World History")
            
            if isMathCS {
                if total >= 120 {
                    return 95
                } else if total >= 90 {
                    return 65
                } else {
                    return 45
                }
            } else if isHistoryLaw {
                if total >= 120 {
                    return 90
                } else if total >= 90 {
                    return 55
                } else {
                    return 35
                }
            }
            
            return 70
        }
    }
    
    private var matchedUniversities: [(name: String, city: String, field: String, matchScore: Int, chance: ChanceLevel)] {
        let total = totalScore
        
        if selectedTab == 0 {
            // ✅ CERTIFICATE-BASED: Зарубежные университеты с фильтрацией по стране И специальности
            
            // Определяем список всех университетов по странам и специальностям
            var allUniversities: [(name: String, city: String, country: String, field: String, matchScore: Int, chance: ChanceLevel)] = []
            
            if total >= 120 {
                allUniversities = [
                    // USA - Medicine
                    ("Johns Hopkins\nUniversity", "Baltimore", "🇺🇸 United States", "Medicine", 92, .high),
                    ("Stanford\nMedicine", "California", "🇺🇸 United States", "Medicine", 90, .high),
                    
                    // USA - Computer Science
                    ("MIT", "Cambridge", "🇺🇸 United States", "Computer Science", 92, .high),
                    ("Stanford\nUniversity", "California", "🇺🇸 United States", "Computer Science", 90, .high),
                    ("Carnegie Mellon\nUniversity", "Pittsburgh", "🇺🇸 United States", "Computer Science", 91, .high),
                    
                    // USA - Business
                    ("Harvard Business\nSchool", "Cambridge", "🇺🇸 United States", "Business Administration", 88, .high),
                    ("Wharton School", "Philadelphia", "🇺🇸 United States", "Business Administration", 89, .high),
                    
                    // USA - Engineering
                    ("MIT", "Cambridge", "🇺🇸 United States", "Engineering", 92, .high),
                    ("Stanford\nUniversity", "California", "🇺🇸 United States", "Engineering", 90, .high),
                    
                    // USA - Law
                    ("Yale Law\nSchool", "New Haven", "🇺🇸 United States", "Law", 91, .high),
                    ("Harvard Law\nSchool", "Cambridge", "🇺🇸 United States", "Law", 90, .high),
                    
                    // UK - Medicine
                    ("Oxford\nMedicine", "Oxford", "🇬🇧 United Kingdom", "Medicine", 89, .high),
                    ("Cambridge\nMedicine", "Cambridge", "🇬🇧 United Kingdom", "Medicine", 88, .high),
                    ("Imperial College\nMedicine", "London", "🇬🇧 United Kingdom", "Medicine", 87, .high),
                    
                    // UK - Computer Science
                    ("Cambridge\nUniversity", "Cambridge", "🇬🇧 United Kingdom", "Computer Science", 88, .high),
                    ("Imperial College\nLondon", "London", "🇬🇧 United Kingdom", "Computer Science", 86, .high),
                    
                    // UK - Business
                    ("London Business\nSchool", "London", "🇬🇧 United Kingdom", "Business Administration", 87, .high),
                    
                    // UK - Engineering
                    ("Cambridge\nEngineering", "Cambridge", "🇬🇧 United Kingdom", "Engineering", 88, .high),
                    ("Imperial College\nLondon", "London", "🇬🇧 United Kingdom", "Engineering", 87, .high),
                    
                    // Canada - Medicine
                    ("University of\nToronto Medicine", "Toronto", "🇨🇦 Canada", "Medicine", 86, .high),
                    ("McGill\nMedicine", "Montreal", "🇨🇦 Canada", "Medicine", 85, .high),
                    ("UBC\nMedicine", "Vancouver", "🇨🇦 Canada", "Medicine", 84, .high),
                    
                    // Canada - Computer Science
                    ("University of\nWaterloo", "Waterloo", "🇨🇦 Canada", "Computer Science", 85, .high),
                    ("University of\nToronto", "Toronto", "🇨🇦 Canada", "Computer Science", 84, .high),
                    
                    // Canada - Business
                    ("Rotman School", "Toronto", "🇨🇦 Canada", "Business Administration", 83, .high),
                    
                    // Canada - Engineering
                    ("University of\nWaterloo", "Waterloo", "🇨🇦 Canada", "Engineering", 85, .high),
                    ("UBC", "Vancouver", "🇨🇦 Canada", "Engineering", 82, .high),
                    
                    // Australia - Medicine
                    ("University of\nMelbourne Medicine", "Melbourne", "🇦🇺 Australia", "Medicine", 83, .high),
                    ("University of\nSydney Medicine", "Sydney", "🇦🇺 Australia", "Medicine", 82, .high),
                    
                    // Australia - Engineering
                    ("University of\nMelbourne", "Melbourne", "🇦🇺 Australia", "Engineering", 81, .high),
                    ("UNSW Sydney", "Sydney", "🇦🇺 Australia", "Engineering", 82, .high),
                    
                    // Singapore - Engineering
                    ("NUS", "Singapore", "🇸🇬 Singapore", "Engineering", 85, .high),
                    
                    // Germany - Engineering
                    ("TU Munich", "Munich", "🇩🇪 Germany", "Engineering", 84, .high),
                    
                    // Switzerland - Engineering
                    ("ETH Zurich", "Zurich", "🇨🇭 Switzerland", "Engineering", 88, .high)
                ]
            } else if total >= 100 {
                allUniversities = [
                    // USA - Medicine
                    ("University of\nCalifornia SF", "San Francisco", "🇺🇸 United States", "Medicine", 76, .medium),
                    
                    // USA - Computer Science
                    ("UC Berkeley", "Berkeley", "🇺🇸 United States", "Computer Science", 75, .medium),
                    ("University of\nWashington", "Seattle", "🇺🇸 United States", "Computer Science", 74, .medium),
                    
                    // UK - Medicine
                    ("King's College\nMedicine", "London", "🇬🇧 United Kingdom", "Medicine", 74, .medium),
                    ("University of\nEdinburgh Medicine", "Edinburgh", "🇬🇧 United Kingdom", "Medicine", 73, .medium),
                    
                    // UK - Computer Science
                    ("University of\nEdinburgh", "Edinburgh", "🇬🇧 United Kingdom", "Computer Science", 73, .medium),
                    
                    // Canada - Medicine
                    ("McMaster\nMedicine", "Hamilton", "🇨🇦 Canada", "Medicine", 75, .medium),
                    ("University of\nAlberta Medicine", "Edmonton", "🇨🇦 Canada", "Medicine", 74, .medium),
                    
                    // Canada - Computer Science
                    ("UBC", "Vancouver", "🇨🇦 Canada", "Computer Science", 73, .medium),
                    
                    // Australia - Medicine
                    ("Monash\nMedicine", "Melbourne", "🇦🇺 Australia", "Medicine", 73, .medium),
                    
                    // Germany - Engineering
                    ("RWTH Aachen", "Aachen", "🇩🇪 Germany", "Engineering", 74, .medium)
                ]
            } else if total >= 80 {
                allUniversities = [
                    // UK - Medicine
                    ("University of\nBristol Medicine", "Bristol", "🇬🇧 United Kingdom", "Medicine", 66, .medium),
                    
                    // UK - Computer Science
                    ("University of\nWarwick", "Coventry", "🇬🇧 United Kingdom", "Computer Science", 65, .medium),
                    
                    // Canada - Medicine
                    ("Dalhousie\nMedicine", "Halifax", "🇨🇦 Canada", "Medicine", 64, .medium),
                    
                    // Australia - Medicine
                    ("University of\nQueensland Medicine", "Brisbane", "🇦🇺 Australia", "Medicine", 65, .medium),
                    
                    // New Zealand - Medicine
                    ("University of\nOtago Medicine", "Dunedin", "🇳🇿 New Zealand", "Medicine", 64, .medium)
                ]
            } else {
                allUniversities = [
                    // UK - various
                    ("University of\nLeeds", "Leeds", "🇬🇧 United Kingdom", "Business Administration", 52, .low),
                    
                    // Australia - various
                    ("Griffith\nUniversity", "Brisbane", "🇦🇺 Australia", "Business Administration", 49, .low),
                    
                    // Ireland
                    ("University College\nDublin", "Dublin", "🇮🇪 Ireland", "Business Administration", 50, .low)
                ]
            }
            
            // ✅ Фильтруем по выбранной стране И специальности
            var filtered = allUniversities
            
            if !selectedLocation.isEmpty {
                filtered = filtered.filter { $0.country == selectedLocation }
            }
            
            if !selectedField.isEmpty {
                filtered = filtered.filter { $0.field == selectedField }
            }
            
            if filtered.isEmpty {
                // Если не найдено подходящих универов
                if !selectedLocation.isEmpty && !selectedField.isEmpty {
                    return [
                        ("No universities\nfound", "for \(selectedField)", "in \(selectedLocation)", 0, .low)
                    ]
                } else if !selectedLocation.isEmpty {
                    return [
                        ("No universities\nfound", selectedLocation, "Try different field", 0, .low)
                    ]
                } else {
                    return [
                        ("Select location\nand field", "to see matches", "", 0, .low)
                    ]
                }
            }
            
            return filtered.map { (name: $0.name, city: $0.city, field: $0.field, matchScore: $0.matchScore, chance: $0.chance) }
            
        } else {
            // MANUAL SCORES: Казахстанские университеты (как было)
            let isMathCS = (selectedSubject1 == "Mathematics" && selectedSubject2 == "Informatics") ||
                           (selectedSubject1 == "Informatics" && selectedSubject2 == "Mathematics")
            
            let isHistoryLaw = (selectedSubject1 == "World History" && selectedSubject2 == "Law Basics") ||
                              (selectedSubject1 == "Law Basics" && selectedSubject2 == "World History")
            
            if isMathCS {
                if total >= 120 {
                    return [
                        ("Astana IT\nUniversity", "Astana", "Information Technology", 95, .high),
                        ("SDU\nUniversity", "Almaty", "Computer Science", 92, .high),
                        ("Narxoz\nUniversity", "Almaty", "Information Technology", 90, .high),
                        ("ENU\nUniversity", "Astana", "Computer Science", 94, .high)
                    ]
                } else if total >= 90 {
                    return [
                        ("Astana IT\nUniversity", "Astana", "Information Technology", 85, .medium),
                        ("SDU\nUniversity", "Almaty", "Computer Science", 65, .low),
                        ("Narxoz\nUniversity", "Almaty", "Information Technology", 75, .medium),
                        ("ENU\nUniversity", "Astana", "Computer Science", 88, .high)
                    ]
                } else {
                    return [
                        ("Astana IT\nUniversity", "Astana", "Information Technology", 45, .low),
                        ("SDU\nUniversity", "Almaty", "Computer Science", 35, .low),
                        ("Narxoz\nUniversity", "Almaty", "Information Technology", 50, .low),
                        ("ENU\nUniversity", "Astana", "Computer Science", 55, .medium)
                    ]
                }
            } else if isHistoryLaw {
                if total >= 120 {
                    return [
                        ("MNU\nUniversity", "Almaty", "Political Science", 90, .high),
                        ("ENU\nUniversity", "Astana", "Law", 93, .high),
                        ("Nazarbayev\nUniversity", "Astana", "Political Science", 91, .high),
                        ("Al-Farabi\nUniversity", "Almaty", "Law", 92, .high)
                    ]
                } else if total >= 90 {
                    return [
                        ("MNU\nUniversity", "Almaty", "Political Science", 60, .low),
                        ("ENU\nUniversity", "Astana", "Law", 72, .medium),
                        ("Nazarbayev\nUniversity", "Astana", "Political Science", 58, .low),
                        ("Al-Farabi\nUniversity", "Almaty", "Law", 75, .medium)
                    ]
                } else {
                    return [
                        ("MNU\nUniversity", "Almaty", "Political Science", 40, .low),
                        ("ENU\nUniversity", "Astana", "Law", 45, .low),
                        ("Nazarbayev\nUniversity", "Astana", "Political Science", 35, .low),
                        ("Al-Farabi\nUniversity", "Almaty", "Law", 48, .low)
                    ]
                }
            }
            
            return [
                ("State\nUniversity", selectedLocation.isEmpty ? "Astana" : selectedLocation, selectedField.isEmpty ? "General" : selectedField, 61, .medium),
                ("National\nTechnical Institute", selectedLocation.isEmpty ? "Almaty" : selectedLocation, selectedField.isEmpty ? "Engineering" : selectedField, 60, .low),
                ("Metropolitan\nCollege", selectedLocation.isEmpty ? "Astana" : selectedLocation, selectedField.isEmpty ? "Business" : selectedField, 64, .low),
                ("Asian Institute of\nTechnology", selectedLocation.isEmpty ? "Almaty" : selectedLocation, selectedField.isEmpty ? "Technology" : selectedField, 64, .low)
            ]
        }
    }
}

// MARK: - Certificate Selection Card
struct CertificateSelectionCard: View {
    let certificate: Certificate
    let isSelected: Bool
    let onTap: () -> Void
    
    var certificateIcon: String {
        switch certificate.type {
        case .ielts: return "🇬🇧"
        case .sat: return "🇺🇸"
        case .toefl: return "📝"
        case .unt: return "📄"
        }
    }
    
    var totalScore: String {
        guard let scores = certificate.scores else { return "N/A" }
        
        switch certificate.type {
        case .ielts:
            return scores["overall"] ?? "N/A"
        case .sat, .toefl:
            return scores["total"] ?? "N/A"
        case .unt:
            return scores["total"] ?? "N/A"
        }
    }
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                Text(certificateIcon)
                    .font(.system(size: 40))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(certificate.type.rawValue)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Text("Score: \(totalScore)")
                        .font(.system(size: 15))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 28))
                    .foregroundColor(isSelected ? .purple : .gray.opacity(0.3))
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? Color.purple.opacity(0.1) : Color(UIColor.systemGray6))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(isSelected ? Color.purple : Color.clear, lineWidth: 2)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Tab Button
struct TabButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(isSelected ? .white : .purple)
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 25)
                        .fill(isSelected ? Color.purple : Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 25)
                                .stroke(Color.purple, lineWidth: 2)
                        )
                )
        }
    }
}

// MARK: - Score Card (Manual Scores - Draggable)
struct ScoreCard: View {
    let title: String
    @Binding var score: Double
    let maxScore: Double
    let color: Color
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(color)
                
                Spacer()
                
                Text("\(Int(score))/\(Int(maxScore))")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.black)
            }
            .padding(.horizontal, 18)
            .padding(.top, 16)
            .padding(.bottom, 12)
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.gray.opacity(0.15))
                        .frame(height: 30)
                    
                    if score > 0 {
                        Capsule()
                            .fill(color)
                            .frame(width: geometry.size.width * (score / maxScore), height: 30)
                    }
                    
                    Circle()
                        .fill(Color.white)
                        .frame(width: 30, height: 30)
                        .overlay(
                            Circle()
                                .stroke(color, lineWidth: 3)
                        )
                        .offset(x: max(0, min(geometry.size.width - 30, (geometry.size.width * (score / maxScore)) - 15)))
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            let newValue = min(max(0, value.location.x / geometry.size.width * maxScore), maxScore)
                            score = round(newValue)
                        }
                )
            }
            .frame(height: 30)
            .padding(.horizontal, 18)
            .padding(.bottom, 16)
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(UIColor.systemGray6))
        )
    }
}

// MARK: - Subject Card
struct SubjectCard: View {
    let title: String
    @Binding var selectedSubject: String
    @Binding var score: Double
    @Binding var showPicker: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            Button(action: { showPicker = true }) {
                HStack {
                    Text(title)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.purple)
                    
                    Image(systemName: "chevron.down")
                        .font(.system(size: 14))
                        .foregroundColor(.purple)
                    
                    Spacer()
                    
                    Text("\(Int(score))/50")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 16)
            .padding(.bottom, 12)
            
            if !selectedSubject.isEmpty {
                Text(selectedSubject)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 18)
                    .padding(.bottom, 8)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.gray.opacity(0.15))
                        .frame(height: 30)
                    
                    if score > 0 {
                        Capsule()
                            .fill(Color.purple)
                            .frame(width: geometry.size.width * (score / 50), height: 30)
                    }
                    
                    Circle()
                        .fill(Color.white)
                        .frame(width: 30, height: 30)
                        .overlay(
                            Circle()
                                .stroke(Color.purple, lineWidth: 3)
                        )
                        .offset(x: max(0, min(geometry.size.width - 30, (geometry.size.width * (score / 50)) - 15)))
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            let newValue = min(max(0, value.location.x / geometry.size.width * 50), 50)
                            score = round(newValue)
                        }
                )
            }
            .frame(height: 30)
            .padding(.horizontal, 18)
            .padding(.bottom, 16)
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(UIColor.systemGray6))
        )
    }
}

// MARK: - University Card
struct UNTUniversityCard: View {
    let name: String
    let location: String
    let field: String
    let matchScore: Int
    let chanceLevel: ChanceLevel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                Text("🏛️")
                    .font(.system(size: 36))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(name)
                        .font(.system(size: 17, weight: .bold))
                        .lineSpacing(2)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "mappin.circle")
                            .font(.system(size: 12))
                        Text(location)
                            .font(.system(size: 13))
                    }
                    .foregroundColor(.gray)
                }
                
                Spacer()
                
                Text(chanceLevel.title)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(chanceLevel.color)
                    )
            }
            
            HStack(spacing: 6) {
                Image(systemName: "graduationcap.fill")
                    .font(.system(size: 14))
                    .foregroundColor(.purple)
                
                Text(field)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.purple)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Match Score")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                    
                    Spacer()
                    
                    Text("\(matchScore)%")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(.purple)
                }
                
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.gray.opacity(0.15))
                            .frame(height: 10)
                        
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.black)
                            .frame(width: geometry.size.width * CGFloat(matchScore) / 100, height: 10)
                    }
                }
                .frame(height: 10)
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 6)
        )
        .padding(.horizontal, 20)
    }
}

// MARK: - Chance Level
enum ChanceLevel {
    case high, medium, low
    
    var title: String {
        switch self {
        case .high: return "High Chance"
        case .medium: return "Medium Chance"
        case .low: return "Low Chance"
        }
    }
    
    var color: Color {
        switch self {
        case .high: return Color.orange
        case .medium: return Color.orange
        case .low: return Color.red
        }
    }
}

// MARK: - Career Pill
struct CareerPill: View {
    let title: String
    
    var body: some View {
        Text(title)
            .font(.system(size: 15))
            .foregroundColor(.black)
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
            )
    }
}

// MARK: - Subject Picker View
struct SubjectPickerView: View {
    @Binding var selectedSubject: String
    @Binding var showPicker: Bool
    @Environment(\.dismiss) private var dismiss
    
    let subjects = [
        "Mathematics","Informatics", "Physics", "Chemistry", "Biology",
        "Geography", "World History", "Computer Science",
        "Foreign Language", "Kazakh Language", "Kazakh Literature",
        "Russian Language", "Russian Literature", "Creative Exam", "Law Basics"
    ]
    
    var body: some View {
        NavigationView {
            List {
                ForEach(subjects, id: \.self) { subject in
                    Button(action: {
                        selectedSubject = subject
                        dismiss()
                    }) {
                        HStack {
                            Text(subject)
                                .font(.system(size: 17))
                                .foregroundColor(.primary)
                            
                            Spacer()
                            
                            if selectedSubject == subject {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.purple)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Select Subject")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Field Picker View
struct FieldPickerView: View {
    @Binding var selectedField: String
    @Binding var showPicker: Bool
    @Binding var selectedTab: Int // ✅ Добавляем selectedTab
    @Environment(\.dismiss) private var dismiss
    
    // ✅ МЕЖДУНАРОДНЫЕ специальности для By Certificate (tab 0)
    let internationalFields = [
        "Business Administration", "Computer Science", "Engineering",
        "Medicine", "Law", "Economics", "Finance",
        "International Relations", "Psychology", "Biology",
        "Chemistry", "Physics", "Mathematics",
        "Liberal Arts", "Political Science", "Philosophy",
        "Environmental Science", "Architecture", "Design",
        "Data Science", "Artificial Intelligence", "Cybersecurity",
        "Biotechnology", "Biochemistry", "Neuroscience"
    ]
    
    // ✅ КАЗАХСТАНСКИЕ специальности для Manual Scores (tab 1)
    let kazakhstanFields = [
        "Information Technology", "Computer Science", "Software Engineering",
        "Engineering", "Engineering Physics", "Physics",
        "Political Science", "Law", "Law Basics",
        "Business & Management", "Economics", "Finance",
        "World History", "History of Kazakhstan",
        "Mathematics", "Informatics",
        "Foreign Language", "Kazakh Language", "Russian Language",
        "Biology", "Chemistry", "Geography",
        "Kazakh Literature", "Russian Literature", "Creative Exam"
    ]
    
    var fields: [String] {
        selectedTab == 0 ? internationalFields : kazakhstanFields
    }
    
    var body: some View {
        NavigationView {
            List {
                ForEach(fields, id: \.self) { field in
                    Button(action: {
                        selectedField = field
                        dismiss()
                    }) {
                        HStack {
                            Text(field)
                                .font(.system(size: 17))
                                .foregroundColor(.primary)
                            
                            Spacer()
                            
                            if selectedField == field {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.purple)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Fields")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Location Picker View
struct LocationPickerView: View {
    @Binding var selectedLocation: String
    @Binding var showPicker: Bool
    @Binding var selectedTab: Int // ✅ Добавляем selectedTab для определения режима
    @Environment(\.dismiss) private var dismiss
    
    // ✅ ЗАРУБЕЖНЫЕ СТРАНЫ для By Certificate (tab 0)
    let worldwideLocations = [
        "🇺🇸 United States", "🇬🇧 United Kingdom", "🇨🇦 Canada",
        "🇦🇺 Australia", "🇳🇿 New Zealand", "🇸🇬 Singapore",
        "🇩🇪 Germany", "🇫🇷 France", "🇳🇱 Netherlands",
        "🇸🇪 Sweden", "🇩🇰 Denmark", "🇨🇭 Switzerland",
        "🇮🇪 Ireland", "🇯🇵 Japan", "🇰🇷 South Korea",
        "🇨🇳 China", "🇭🇰 Hong Kong", "🇪🇸 Spain",
        "🇮🇹 Italy", "🇦🇹 Austria", "🇧🇪 Belgium"
    ]
    
    // ✅ КАЗАХСТАНСКИЕ регионы для Manual Scores (tab 1)
    let kazakhstanLocations = [
        "Astana", "Almaty", "Almaty Region", "Atyrau Region",
        "East Kazakhstan Region", "Zhambyl Region", "Zhetysu Region",
        "Karaganda Region", "Kostanay Region", "Kyzylorda Region",
        "Mangystau Region", "Pavlodar Region", "North Kazakhstan Region",
        "Turkistan Region", "Ulytau Region", "West Kazakhstan Region"
    ]
    
    var locations: [String] {
        selectedTab == 0 ? worldwideLocations : kazakhstanLocations
    }
    
    var body: some View {
        NavigationView {
            List {
                ForEach(locations, id: \.self) { location in
                    Button(action: {
                        selectedLocation = location
                        dismiss()
                    }) {
                        HStack {
                            Text(location)
                                .font(.system(size: 17))
                                .foregroundColor(.primary)
                            
                            Spacer()
                            
                            if selectedLocation == location {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.purple)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Preferred Location")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Preview
struct UNTAnalysisView_Previews: PreviewProvider {
    static var previews: some View {
        UNTAnalysisView()
    }
}
