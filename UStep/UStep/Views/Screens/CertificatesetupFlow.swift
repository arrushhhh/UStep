import SwiftUI
import Combine

// MARK: - Certificate Setup Flow
struct CertificateSetupFlow: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var certificateVM = CertificateSetupViewModel()
    
    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("Add Certificates")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    Button("Skip") {
                        authViewModel.isAuthenticated = true
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.appPurple)
                }
                .padding(.horizontal, 20)
                .padding(.top, 60)
                .padding(.bottom, 30)
                
                // Certificate Type Selection
                ScrollView {
                    VStack(spacing: 16) {
                        CertificateTypeCard(type: .unt) {
                            certificateVM.selectedType = .unt
                            certificateVM.showScoreInput = true
                        }
                        
                        CertificateTypeCard(type: .sat) {
                            certificateVM.selectedType = .sat
                            certificateVM.showScoreInput = true
                        }
                        
                        CertificateTypeCard(type: .ielts) {
                            certificateVM.selectedType = .ielts
                            certificateVM.showScoreInput = true
                        }
                        
                        CertificateTypeCard(type: .toefl) {
                            certificateVM.selectedType = .toefl
                            certificateVM.showScoreInput = true
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
        .sheet(isPresented: $certificateVM.showScoreInput) {
            if let type = certificateVM.selectedType {
                CertificateScoreInputView(type: type) { certificate in
                    certificateVM.addCertificate(certificate)
                    certificateVM.showScoreInput = false
                    
                    // После добавления - переходим в приложение
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        authViewModel.isAuthenticated = true
                    }
                }
            }
        }
    }
}

// MARK: - Certificate Type Card
struct CertificateTypeCard: View {
    let type: Certificate.CertificateType
    let action: () -> Void
    
    var certificateInfo: (color: Color, icon: String, title: String, description: String) {
        switch type {
        case .unt:
            return (.blue, "doc.text.fill", "UNT", "Unified National Testing")
        case .sat:
            return (.green, "graduationcap.fill", "SAT", "Scholastic Assessment Test")
        case .ielts:
            return (.red, "text.book.closed.fill", "IELTS", "International English Language Testing")
        case .toefl:
            return (.purple, "globe", "TOEFL", "Test of English as a Foreign Language")
        }
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    certificateInfo.color.opacity(0.2),
                                    certificateInfo.color.opacity(0.1)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 70, height: 70)
                    
                    Image(systemName: certificateInfo.icon)
                        .font(.system(size: 32))
                        .foregroundColor(certificateInfo.color)
                }
                
                // Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(certificateInfo.title)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Text(certificateInfo.description)
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .lineLimit(2)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.gray)
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 4)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Certificate Score Input View
struct CertificateScoreInputView: View {
    let type: Certificate.CertificateType
    let onComplete: (Certificate) -> Void
    
    @Environment(\.presentationMode) var presentationMode
    
    // IELTS
    @State private var ieltsOverall = ""
    @State private var ieltsListening = ""
    @State private var ieltsReading = ""
    @State private var ieltsWriting = ""
    @State private var ieltsSpeaking = ""
    
    // SAT
    @State private var satTotal = ""
    @State private var satReading = ""
    @State private var satMath = ""
    
    // TOEFL
    @State private var toeflTotal = ""
    @State private var toeflReading = ""
    @State private var toeflListening = ""
    @State private var toeflSpeaking = ""
    @State private var toeflWriting = ""
    
    // UNT
    @State private var untTotal = ""
    @State private var untMath = ""
    @State private var untLiteracy = ""
    @State private var untHistory = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        Text("Enter Your \(type.rawValue) Scores")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.primary)
                            .padding(.top, 20)
                        
                        VStack(spacing: 20) {
                            switch type {
                            case .ielts: ieltsFields
                            case .sat: satFields
                            case .toefl: toeflFields
                            case .unt: untFields
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        PrimaryButton(title: "Save Certificate") {
                            saveCertificate()
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                }
                .foregroundColor(.appPurple)
            )
        }
    }
    
    // MARK: - IELTS Fields
    private var ieltsFields: some View {
        VStack(spacing: 20) {
            ScoreTextField(title: "Overall Score", text: $ieltsOverall, placeholder: "0.0 - 9.0")
            ScoreTextField(title: "Listening", text: $ieltsListening, placeholder: "0.0 - 9.0")
            ScoreTextField(title: "Reading", text: $ieltsReading, placeholder: "0.0 - 9.0")
            ScoreTextField(title: "Writing", text: $ieltsWriting, placeholder: "0.0 - 9.0")
            ScoreTextField(title: "Speaking", text: $ieltsSpeaking, placeholder: "0.0 - 9.0")
        }
    }
    
    // MARK: - SAT Fields
    private var satFields: some View {
        VStack(spacing: 20) {
            ScoreTextField(title: "Total Score", text: $satTotal, placeholder: "400 - 1600")
            ScoreTextField(title: "Evidence-Based Reading and Writing", text: $satReading, placeholder: "200 - 800")
            ScoreTextField(title: "Math", text: $satMath, placeholder: "200 - 800")
        }
    }
    
    // MARK: - TOEFL Fields
    private var toeflFields: some View {
        VStack(spacing: 20) {
            ScoreTextField(title: "Total Score", text: $toeflTotal, placeholder: "0 - 120")
            ScoreTextField(title: "Reading", text: $toeflReading, placeholder: "0 - 30")
            ScoreTextField(title: "Listening", text: $toeflListening, placeholder: "0 - 30")
            ScoreTextField(title: "Speaking", text: $toeflSpeaking, placeholder: "0 - 30")
            ScoreTextField(title: "Writing", text: $toeflWriting, placeholder: "0 - 30")
        }
    }
    
    // MARK: - UNT Fields
    private var untFields: some View {
        VStack(spacing: 20) {
            ScoreTextField(title: "Total Score", text: $untTotal, placeholder: "0 - 140")
            ScoreTextField(title: "Mathematical Literacy", text: $untMath, placeholder: "0 - 40")
            ScoreTextField(title: "Literacy", text: $untLiteracy, placeholder: "0 - 40")
            ScoreTextField(title: "History of Kazakhstan", text: $untHistory, placeholder: "0 - 40")
        }
    }
    
    // MARK: - Save (ИСПРАВЛЕНО!)
    private func saveCertificate() {
        let scores: [String: String]
        let name: String
        
        switch type {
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
            scores = [
                "total": untTotal,
                "math": untMath,
                "literacy": untLiteracy,
                "history": untHistory
            ]
            name = "UNT - \(untTotal)"
        }
        
        // ИСПРАВЛЕНО: Используем правильный инициализатор
        let certificate = Certificate(
            id: UUID(),
            name: name,
            type: type,
            imageURL: nil,
            scores: scores  // ← Теперь работает!
        )
        
        onComplete(certificate)
    }
}

// MARK: - Score TextField
struct ScoreTextField: View {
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
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white)
                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                )
        }
    }
}

// MARK: - Certificate Setup ViewModel
class CertificateSetupViewModel: ObservableObject {
    @Published var selectedType: Certificate.CertificateType?
    @Published var showScoreInput = false
    @Published var certificates: [Certificate] = []
    
    func addCertificate(_ certificate: Certificate) {
        certificates.append(certificate)
        DataService.shared.addCertificate(certificate)
    }
}
