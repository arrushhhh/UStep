import SwiftUI

// MARK: - Create Account View
struct CreateAccountView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var name = ""
    @State private var surname = ""
    @State private var email = ""
    @State private var password = ""
    @State private var showCertificateSetup = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 30) {
                        // Logo
                        Text("UStep")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.appPurple)
                            .padding(.top, 40)
                        
                        // Title
                        Text("Create account")
                            .font(.system(size: 42, weight: .bold))
                            .foregroundColor(.primary)
                        
                        VStack(spacing: 24) {
                            // Name Field
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Name")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.gray)
                                
                                TextField("Name Surname", text: Binding(
                                    get: { "\(name) \(surname)".trimmingCharacters(in: .whitespaces) },
                                    set: { newValue in
                                        let components = newValue.split(separator: " ", maxSplits: 1)
                                        name = String(components.first ?? "")
                                        surname = components.count > 1 ? String(components[1]) : ""
                                    }
                                ))
                                .font(.system(size: 17, weight: .medium))
                                .padding(.bottom, 8)
                                
                                Rectangle()
                                    .fill(Color.gray.opacity(0.3))
                                    .frame(height: 1)
                            }
                            
                            // Email
                            CustomTextField(title: "E-mail", text: $email)
                            
                            // Password
                            CustomTextField(title: "Password", text: $password, isSecure: true)
                        }
                        .padding(.horizontal, 20)
                        
                        // Create Account Button
                        PrimaryButton(title: "Create Account") {
                            authViewModel.name = name
                            authViewModel.surname = surname
                            authViewModel.email = email
                            authViewModel.password = password
                            showCertificateSetup = true
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        
                        // OR Divider
                        HStack {
                            Rectangle()
                                .fill(Color.gray.opacity(0.3))
                                .frame(height: 1)
                            
                            Text("OR")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.gray)
                                .padding(.horizontal, 16)
                            
                            Rectangle()
                                .fill(Color.gray.opacity(0.3))
                                .frame(height: 1)
                        }
                        .padding(.horizontal, 20)
                        
                        // Social Buttons
                        VStack(spacing: 16) {
                            SecondaryButton(title: "Continue with Google") {
                                // Google auth
                            }
                            
                            SecondaryButton(title: "Continue with Apple") {
                                // Apple auth
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        // Log In Link
                        HStack(spacing: 6) {
                            Text("Already have an account?")
                                .font(.system(size: 16))
                                .foregroundColor(.primary)
                            
                            Button("Log In") {
                                // Navigate to login
                            }
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.appPurple)
                        }
                        .padding(.top, 10)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationBarHidden(true)
            .fullScreenCover(isPresented: $showCertificateSetup) {
                CertificateSetupFlow()
                    .environmentObject(authViewModel)
            }
        }
    }
}

// MARK: - Sign In View (для будущего)
struct SignInView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var email = ""
    @State private var password = ""
    
    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            
            VStack(spacing: 30) {
                Text("Welcome Back")
                    .font(.system(size: 36, weight: .bold))
                
                CustomTextField(title: "Email", text: $email)
                    .padding(.horizontal, 20)
                
                CustomTextField(title: "Password", text: $password, isSecure: true)
                    .padding(.horizontal, 20)
                
                PrimaryButton(title: "Log In") {
                    authViewModel.signIn()
                }
                .padding(.horizontal, 20)
            }
        }
    }
}




