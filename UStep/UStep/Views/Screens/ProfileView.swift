import SwiftUI
import Combine

// MARK: - Profile View
struct ProfileView: View {
    @StateObject private var dataService = DataService.shared
    @State private var showAddCertificate = false
    @State private var showCertificateDetail = false
    @State private var selectedCertForDetail: Certificate?

    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        profileCard
                        certificatesSection
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showAddCertificate) {
                AddCertificateView()
            }
            .sheet(isPresented: $showCertificateDetail) {
                if let cert = selectedCertForDetail {
                    CertificateDetailView(certificate: cert)
                }
            }
        }
        .onAppear {
            dataService.ensureUserAndCertificates()
        }
    }
    
    private var profileCard: some View {
        VStack(spacing: 16) {
            HStack {
                Circle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 80, height: 80)
                    .overlay(
                        Image(systemName: "person.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.white)
                    )

                VStack(alignment: .leading, spacing: 4) {
                    Text(dataService.currentUser?.fullName ?? "Name Surname")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(.white)

                    Text(dataService.currentUser?.role.rawValue ?? "Student")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.8))
                }

                Spacer()

                NavigationLink(destination: SettingsView()) {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.white)
                }
            }
            .padding()
        }
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color.appPurple, Color.appPurple.opacity(0.8)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(20)
        .padding(.horizontal)
        .padding(.top, 20)
    }
    
    private var certificatesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Certificates")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.primary)

                Spacer()

                Button {
                    showAddCertificate = true
                } label: {
                    Text("+add")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.appPurple)
                }
            }
            .padding(.horizontal)

            // ✅ ИСПРАВЛЕНО: Показываем только IELTS, SAT, TOEFL
            let displayCertificates = (dataService.currentUser?.certificates ?? []).filter { cert in
                cert.type == .ielts || cert.type == .sat || cert.type == .toefl
            }
            
            if displayCertificates.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "doc.text")
                        .font(.system(size: 50))
                        .foregroundColor(.gray.opacity(0.5))
                    
                    Text("No certificates yet")
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                    
                    Text("Tap +add to add your first certificate")
                        .font(.system(size: 14))
                        .foregroundColor(.gray.opacity(0.7))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
            } else {
                VStack(spacing: 12) {
                    ForEach(displayCertificates) { certificate in
                        CertificateCard(
                            certificate: certificate,
                            onMenuTap: {
                                selectedCertForDetail = certificate
                                showCertificateDetail = true
                            }
                        )
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.top, 8)
        .padding(.bottom, 100)
    }
}

// MARK: - Add Certificate View (UPDATED - ONLY 3 TYPES)
struct AddCertificateView: View {
    @Environment(\.dismiss) var dismiss
    @State private var selectedType: Certificate.CertificateType?
    
    var body: some View {
        NavigationView {
            if let type = selectedType {
                CertificateInputFormView(certificateType: type) { certificate in
                    DataService.shared.addCertificate(certificate)
                    dismiss()
                }
            } else {
                certificateTypeList
            }
        }
    }
    
    private var certificateTypeList: some View {
        List {
            // ✅ ТОЛЬКО 3 ТИПА: IELTS, SAT, TOEFL
            certificateTypeButton(.ielts, icon: "🇬🇧", description: "International English Language Testing")
            certificateTypeButton(.sat, icon: "🇺🇸", description: "Scholastic Assessment Test")
            certificateTypeButton(.toefl, icon: "📝", description: "Test of English as a Foreign Language")
        }
        .navigationTitle("Add Certificate")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Cancel") { dismiss() }
            }
        }
    }
    
    private func certificateTypeButton(_ type: Certificate.CertificateType, icon: String, description: String) -> some View {
        Button {
            selectedType = type
        } label: {
            HStack(spacing: 16) {
                Text(icon)
                    .font(.system(size: 32))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(type.rawValue)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Text(description)
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
            .padding(.vertical, 8)
        }
    }
}

// MARK: - Certificate Input Form View (UPDATED WITH PROPER FIELDS)
struct CertificateInputFormView: View {
    let certificateType: Certificate.CertificateType
    let onSave: (Certificate) -> Void
    
    @Environment(\.dismiss) var dismiss
    
    // IELTS Fields
    @State private var ieltsOverall = ""
    @State private var ieltsListening = ""
    @State private var ieltsReading = ""
    @State private var ieltsWriting = ""
    @State private var ieltsSpeaking = ""
    
    // SAT Fields
    @State private var satTotal = ""
    @State private var satReading = ""
    @State private var satMath = ""
    
    // TOEFL Fields
    @State private var toeflTotal = ""
    @State private var toeflReading = ""
    @State private var toeflListening = ""
    @State private var toeflSpeaking = ""
    @State private var toeflWriting = ""
    
    var icon: String {
        switch certificateType {
        case .ielts: return "🇬🇧"
        case .sat: return "🇺🇸"
        case .toefl: return "📝"
        case .unt: return "📄"
        }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text(icon)
                    .font(.system(size: 80))
                    .padding(.top, 20)
                
                Text("Enter Your \(certificateType.rawValue) Scores")
                    .font(.system(size: 28, weight: .bold))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                VStack(spacing: 16) {
                    formFields
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
            }
            .padding(.bottom, 100)
        }
        .background(Color(UIColor.systemGroupedBackground))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Back") {
                    dismiss()
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save") {
                    saveAction()
                }
                .fontWeight(.bold)
                .disabled(!isFormValid)
            }
        }
    }
    
    // ✅ ИСПРАВЛЕНО: Правильные поля для каждого экзамена
    @ViewBuilder
    private var formFields: some View {
        switch certificateType {
        case .ielts:
            ScoreInputField(title: "Overall Score", text: $ieltsOverall, placeholder: "0.0 - 9.0")
            ScoreInputField(title: "Listening", text: $ieltsListening, placeholder: "0.0 - 9.0")
            ScoreInputField(title: "Reading", text: $ieltsReading, placeholder: "0.0 - 9.0")
            ScoreInputField(title: "Writing", text: $ieltsWriting, placeholder: "0.0 - 9.0")
            ScoreInputField(title: "Speaking", text: $ieltsSpeaking, placeholder: "0.0 - 9.0")
            
        case .sat:
            ScoreInputField(title: "Total Score", text: $satTotal, placeholder: "400 - 1600")
            ScoreInputField(title: "Evidence-Based Reading & Writing", text: $satReading, placeholder: "200 - 800")
            ScoreInputField(title: "Math", text: $satMath, placeholder: "200 - 800")
            
        case .toefl:
            ScoreInputField(title: "Total Score", text: $toeflTotal, placeholder: "0 - 120")
            ScoreInputField(title: "Reading", text: $toeflReading, placeholder: "0 - 30")
            ScoreInputField(title: "Listening", text: $toeflListening, placeholder: "0 - 30")
            ScoreInputField(title: "Speaking", text: $toeflSpeaking, placeholder: "0 - 30")
            ScoreInputField(title: "Writing", text: $toeflWriting, placeholder: "0 - 30")
            
        case .unt:
            EmptyView()
        }
    }
    
    // ✅ Валидация формы
    private var isFormValid: Bool {
        switch certificateType {
        case .ielts:
            return !ieltsOverall.isEmpty
        case .sat:
            return !satTotal.isEmpty
        case .toefl:
            return !toeflTotal.isEmpty
        case .unt:
            return false
        }
    }
    
    private func saveAction() {
        let scores: [String: String]
        let name: String
        
        switch certificateType {
        case .ielts:
            scores = [
                "overall": ieltsOverall,
                "listening": ieltsListening,
                "reading": ieltsReading,
                "writing": ieltsWriting,
                "speaking": ieltsSpeaking
            ]
            name = "IELTS - Overall \(ieltsOverall)"
            
        case .sat:
            scores = [
                "total": satTotal,
                "reading": satReading,
                "math": satMath
            ]
            name = "SAT - \(satTotal)"
            
        case .toefl:
            scores = [
                "total": toeflTotal,
                "reading": toeflReading,
                "listening": toeflListening,
                "speaking": toeflSpeaking,
                "writing": toeflWriting
            ]
            name = "TOEFL - \(toeflTotal)"
            
        case .unt:
            scores = [:]
            name = "UNT"
        }
        
        let certificate = Certificate(
            id: UUID(),
            name: name,
            type: certificateType,
            imageURL: nil,
            scores: scores
        )
        
        onSave(certificate)
    }
}

// MARK: - Score Input Field
struct ScoreInputField: View {
    let title: String
    @Binding var text: String
    var placeholder: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.primary)
            
            TextField(placeholder, text: $text)
                .keyboardType(.decimalPad)
                .font(.system(size: 18, weight: .medium))
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white)
                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                )
        }
    }
}

// MARK: - Certificate Detail View
struct CertificateDetailView: View {
    let certificate: Certificate
    @Environment(\.dismiss) var dismiss
    
    var icon: String {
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
    
    var maxScoreText: String {
        switch certificate.type {
        case .ielts: return "out of 9.0"
        case .sat: return "out of 1600"
        case .toefl: return "out of 120"
        case .unt: return "out of 140"
        }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    Text(icon)
                        .font(.system(size: 100))
                        .padding(.top, 30)
                    
                    Text(certificate.type.rawValue + " Certificate")
                        .font(.system(size: 32, weight: .bold))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    VStack(spacing: 12) {
                        Text("Total Score")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.gray)
                        
                        Text(totalScore)
                            .font(.system(size: 64, weight: .bold))
                            .foregroundColor(.appPurple)
                        
                        Text(maxScoreText)
                            .font(.system(size: 16))
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 30)
                    .background(RoundedRectangle(cornerRadius: 20).fill(Color.appPurple.opacity(0.1)))
                    .padding(.horizontal, 20)
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Detailed Scores")
                            .font(.system(size: 22, weight: .bold))
                            .padding(.horizontal, 20)
                        
                        VStack(spacing: 12) {
                            detailScores
                        }
                        .padding(.horizontal, 20)
                    }
                }
                .padding(.bottom, 50)
            }
            .background(Color(UIColor.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Delete") {
                        DataService.shared.removeCertificate(certificate)
                        dismiss()
                    }
                    .foregroundColor(.red)
                }
            }
        }
    }
    
    @ViewBuilder
    private var detailScores: some View {
        switch certificate.type {
        case .ielts:
            if let scores = certificate.scores {
                if let overall = scores["overall"], !overall.isEmpty {
                    DetailScoreRow(title: "Overall", score: overall, isHighlighted: true)
                }
                if let listening = scores["listening"], !listening.isEmpty {
                    DetailScoreRow(title: "Listening", score: listening)
                }
                if let reading = scores["reading"], !reading.isEmpty {
                    DetailScoreRow(title: "Reading", score: reading)
                }
                if let writing = scores["writing"], !writing.isEmpty {
                    DetailScoreRow(title: "Writing", score: writing)
                }
                if let speaking = scores["speaking"], !speaking.isEmpty {
                    DetailScoreRow(title: "Speaking", score: speaking)
                }
            }
        case .sat:
            if let scores = certificate.scores {
                if let total = scores["total"], !total.isEmpty {
                    DetailScoreRow(title: "Total", score: total, isHighlighted: true)
                }
                if let reading = scores["reading"], !reading.isEmpty {
                    DetailScoreRow(title: "Reading & Writing", score: reading)
                }
                if let math = scores["math"], !math.isEmpty {
                    DetailScoreRow(title: "Math", score: math)
                }
            }
        case .toefl:
            if let scores = certificate.scores {
                if let total = scores["total"], !total.isEmpty {
                    DetailScoreRow(title: "Total", score: total, isHighlighted: true)
                }
                if let reading = scores["reading"], !reading.isEmpty {
                    DetailScoreRow(title: "Reading", score: reading)
                }
                if let listening = scores["listening"], !listening.isEmpty {
                    DetailScoreRow(title: "Listening", score: listening)
                }
                if let speaking = scores["speaking"], !speaking.isEmpty {
                    DetailScoreRow(title: "Speaking", score: speaking)
                }
                if let writing = scores["writing"], !writing.isEmpty {
                    DetailScoreRow(title: "Writing", score: writing)
                }
            }
        case .unt:
            if let scores = certificate.scores {
                ForEach(Array(scores.keys.sorted()), id: \.self) { key in
                    if let value = scores[key], !value.isEmpty {
                        DetailScoreRow(title: key.capitalized, score: value)
                    }
                }
            }
        }
    }
}

// MARK: - Detail Score Row
struct DetailScoreRow: View {
    let title: String
    let score: String
    var isHighlighted: Bool = false
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 17, weight: isHighlighted ? .bold : .medium))
                .foregroundColor(isHighlighted ? .appPurple : .primary)
            Spacer()
            Text(score)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(isHighlighted ? .appPurple : .primary)
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 12).fill(isHighlighted ? Color.appPurple.opacity(0.1) : Color.white))
    }
}

// MARK: - Settings View
struct SettingsView: View {
    @StateObject private var authViewModel = AuthViewModel()
    @Environment(\.presentationMode) var presentationMode
    @State private var isDarkMode = false
    @State private var selectedLanguage = "English (US)"

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Button(action: { presentationMode.wrappedValue.dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20))
                            .foregroundColor(.primary)
                    }

                    Text("Settings")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.primary)

                    Spacer()

                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.primary)
                }
                .padding()

                ScrollView {
                    VStack(spacing: 0) {
                        SettingsRow(icon: "person.fill", iconColor: .purple, title: "Personal info", hasChevron: true, action: {})
                        Divider().padding(.leading, 80)

                        SettingsRow(icon: "bookmark.fill", iconColor: .orange, title: "Favorites", hasChevron: true, action: {})
                        Divider().padding(.leading, 80)

                        HStack(spacing: 16) {
                            Circle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 50, height: 50)
                                .overlay(Image(systemName: "moon.fill").foregroundColor(.primary))

                            Text("Dark mode")
                                .font(.system(size: 18))
                                .foregroundColor(.primary)

                            Spacer()

                            Toggle("", isOn: $isDarkMode).labelsHidden()
                        }
                        .padding()

                        Divider().padding(.leading, 80)

                        HStack(spacing: 16) {
                            Circle()
                                .fill(Color.green.opacity(0.2))
                                .frame(width: 50, height: 50)
                                .overlay(Image(systemName: "globe").foregroundColor(.green))

                            Text("Language")
                                .font(.system(size: 18))
                                .foregroundColor(.primary)

                            Spacer()

                            Text(selectedLanguage)
                                .font(.system(size: 16))
                                .foregroundColor(.gray)
                        }
                        .padding()

                        Divider().padding(.leading, 80)

                        SettingsRow(
                            icon: "rectangle.portrait.and.arrow.right",
                            iconColor: .red,
                            title: "Logout",
                            hasChevron: true,
                            action: { authViewModel.logout() }
                        )
                    }
                }
            }
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Settings Row
struct SettingsRow: View {
    let icon: String
    let iconColor: Color
    let title: String
    let hasChevron: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Circle()
                    .fill(iconColor.opacity(0.2))
                    .frame(width: 50, height: 50)
                    .overlay(Image(systemName: icon).foregroundColor(iconColor))

                Text(title)
                    .font(.system(size: 18))
                    .foregroundColor(.primary)

                Spacer()

                if hasChevron {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
            }
            .padding()
        }
    }
}

// MARK: - Preview
struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        ProfileView()
    }
}
