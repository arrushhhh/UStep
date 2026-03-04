import SwiftUI
import Combine

// MARK: - AI Chat View
struct AIAssistantView: View {
    @StateObject private var viewModel = AIChatViewModel()
    @Environment(\.dismiss) var dismiss
    @State private var messageText = ""
    @State private var showAttachmentOptions = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                Color(UIColor.systemGroupedBackground)
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    headerView
                    
                    // Messages
                    if viewModel.messages.isEmpty {
                        welcomeView
                    } else {
                        messagesScrollView
                    }
                    
                    // Input Bar
                    inputBar
                }
            }
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showAttachmentOptions) {
            attachmentOptionsView
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "line.3.horizontal")
                    .font(.system(size: 20))
                    .foregroundColor(.primary)
            }
            
            Spacer()
            
            Text("UStep")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.primary)
            
            Spacer()
            
            Circle()
                .fill(Color.appPurple)
                .frame(width: 35, height: 35)
                .overlay(
                    Text("AI")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                )
        }
        .padding()
        .background(Color.white)
    }
    
    // MARK: - Welcome View
    private var welcomeView: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // AI Icon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.appPurple.opacity(0.2), Color.appPurple.opacity(0.1)]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                
                Circle()
                    .fill(Color.appPurple)
                    .frame(width: 80, height: 80)
                    .overlay(
                        Text("AI")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                    )
            }
            
            Text("Welcome back! 👋")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.primary)
            
            // Suggested Topics
            VStack(spacing: 12) {
                SuggestedTopicButton(icon: "🎓", title: "Tell me about Universities") {
                    sendMessage("Tell me about top universities")
                }
                
                SuggestedTopicButton(icon: "📚", title: "How to pass IELTS") {
                    sendMessage("How to pass IELTS")
                }
            }
            .padding(.horizontal, 40)
            
            Spacer()
        }
    }
    
    // MARK: - Messages Scroll View
    private var messagesScrollView: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 16) {
                    ForEach(viewModel.messages) { message in
                        MessageBubble(message: message)
                            .id(message.id)
                    }
                    
                    if viewModel.isLoading {
                        TypingIndicator()
                    }
                }
                .padding()
            }
            .onChange(of: viewModel.messages.count) { _ in
                if let lastMessage = viewModel.messages.last {
                    withAnimation {
                        proxy.scrollTo(lastMessage.id, anchor: .bottom)
                    }
                }
            }
        }
    }
    
    // MARK: - Input Bar
    private var inputBar: some View {
        HStack(spacing: 12) {
            // Attachment Button
            Button(action: { showAttachmentOptions = true }) {
                Image(systemName: "paperclip")
                    .font(.system(size: 22))
                    .foregroundColor(.gray)
            }
            
            // Text Field
            HStack {
                TextField("Type here", text: $messageText)
                    .font(.system(size: 16))
                    .padding(.vertical, 12)
                    .padding(.horizontal, 16)
                
                Button(action: {
                    // Voice input placeholder
                }) {
                    Image(systemName: "mic.fill")
                        .font(.system(size: 18))
                        .foregroundColor(.gray)
                }
                .padding(.trailing, 12)
            }
            .background(
                RoundedRectangle(cornerRadius: 25)
                    .fill(Color(UIColor.systemGray6))
            )
            
            // Send Button
            Button(action: {
                sendMessage(messageText)
            }) {
                Circle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.appPurple, Color.appPurple.opacity(0.8)]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 44, height: 44)
                    .overlay(
                        Image(systemName: "paperplane.fill")
                            .font(.system(size: 18))
                            .foregroundColor(.white)
                    )
            }
            .disabled(messageText.isEmpty)
            .opacity(messageText.isEmpty ? 0.5 : 1.0)
        }
        .padding()
        .background(Color.white)
    }
    
    // MARK: - Attachment Options
    private var attachmentOptionsView: some View {
        VStack(spacing: 0) {
            Text("Add attachment")
                .font(.system(size: 18, weight: .semibold))
                .padding(.top, 20)
                .padding(.bottom, 16)
            
            VStack(spacing: 0) {
                AttachmentOption(icon: "camera.fill", title: "Take photograph") {
                    // Camera action
                    showAttachmentOptions = false
                }
                
                Divider().padding(.leading, 60)
                
                AttachmentOption(icon: "photo.fill", title: "Add from album") {
                    // Photo library action
                    showAttachmentOptions = false
                }
                
                Divider().padding(.leading, 60)
                
                AttachmentOption(icon: "doc.fill", title: "Add from files") {
                    // Files action
                    showAttachmentOptions = false
                }
            }
            .background(Color(UIColor.systemGray6))
            .cornerRadius(12)
            .padding(.horizontal, 20)
            
            Spacer()
        }
        .presentationDetents([.height(280)])
    }
    
    // MARK: - Send Message
    private func sendMessage(_ text: String) {
        guard !text.isEmpty else { return }
        viewModel.sendMessage(text)
        messageText = ""
    }
}

// MARK: - Suggested Topic Button
struct SuggestedTopicButton: View {
    let icon: String
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(icon)
                    .font(.system(size: 20))
                
                Text(title)
                    .font(.system(size: 15))
                    .foregroundColor(.primary)
                
                Spacer()
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(UIColor.systemGray6))
            )
        }
    }
}

// MARK: - Message Bubble
struct MessageBubble: View {
    let message: ChatMessage
    
    var body: some View {
        HStack {
            if message.isUser {
                Spacer(minLength: 50)
            }
            
            VStack(alignment: message.isUser ? .trailing : .leading, spacing: 4) {
                Text(message.text)
                    .font(.system(size: 16))
                    .foregroundColor(message.isUser ? .white : .primary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(message.isUser ? Color.appPurple : Color(UIColor.systemGray6))
                    )
                
                Text(message.timestamp, style: .time)
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
                    .padding(.horizontal, 4)
            }
            
            if !message.isUser {
                Spacer(minLength: 50)
            }
        }
    }
}

// MARK: - Typing Indicator
struct TypingIndicator: View {
    @State private var animating = false
    
    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<3) { index in
                Circle()
                    .fill(Color.gray)
                    .frame(width: 8, height: 8)
                    .scaleEffect(animating ? 1.0 : 0.5)
                    .animation(
                        Animation.easeInOut(duration: 0.6)
                            .repeatForever()
                            .delay(Double(index) * 0.2),
                        value: animating
                    )
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(UIColor.systemGray6))
        )
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear {
            animating = true
        }
    }
}

// MARK: - Attachment Option
struct AttachmentOption: View {
    let icon: String
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(.appPurple)
                    .frame(width: 30)
                
                Text(title)
                    .font(.system(size: 16))
                    .foregroundColor(.primary)
                
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
    }
}

// MARK: - Chat Message Model
struct ChatMessage: Identifiable {
    let id = UUID()
    let text: String
    let isUser: Bool
    let timestamp: Date
}

// MARK: - AI Chat ViewModel
class AIChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var isLoading = false
    
    // ✅ НАСТРОЙКИ API - ЗАМЕНИТЕ НА ВАШИ
    private let apiURL = "http://localhost:5000/chat" // Замените на ваш URL
    
    func sendMessage(_ text: String) {
        // Добавляем сообщение пользователя
        let userMessage = ChatMessage(text: text, isUser: true, timestamp: Date())
        messages.append(userMessage)
        
        // Показываем индикатор загрузки
        isLoading = true
        
        // Отправляем запрос к Python API
        sendToAPI(text) { [weak self] response in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let response = response {
                    let aiMessage = ChatMessage(text: response, isUser: false, timestamp: Date())
                    self?.messages.append(aiMessage)
                } else {
                    let errorMessage = ChatMessage(text: "Sorry, I couldn't process your request. Please try again.", isUser: false, timestamp: Date())
                    self?.messages.append(errorMessage)
                }
            }
        }
    }
    
    private func sendToAPI(_ message: String, completion: @escaping (String?) -> Void) {
        guard let url = URL(string: apiURL) else {
            completion(nil)
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // ✅ ФОРМАТ ЗАПРОСА - настройте под ваш API
        let body: [String: Any] = [
            "message": message,
            "user_id": "user_123" // опционально
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
        } catch {
            print("Error encoding request: \(error)")
            completion(nil)
            return
        }
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Network error: \(error)")
                completion(nil)
                return
            }
            
            guard let data = data else {
                completion(nil)
                return
            }
            
            do {
                // ✅ ФОРМАТ ОТВЕТА - настройте под ваш API
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let responseText = json["response"] as? String {
                    completion(responseText)
                } else {
                    completion(nil)
                }
            } catch {
                print("Error decoding response: \(error)")
                completion(nil)
            }
        }.resume()
    }
}

// MARK: - Preview
struct AIAssistantView_Previews: PreviewProvider {
    static var previews: some View {
        AIAssistantView()
    }
}
