import SwiftUI
import Combine

struct LoginView: View {
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil
    var auth: AuthServicing = AuthService()

    var body: some View {
        VStack(spacing: 16) {
            Text("EventMeet").font(.emTitle(28)).foregroundStyle(Color.emPrimary)
            TextField("E-posta", text: $email).textContentType(.emailAddress).textInputAutocapitalization(.never).autocorrectionDisabled()
                .padding().background(.white).clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
            SecureField("Şifre", text: $password)
                .padding().background(.white).clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))

            if let message = errorMessage {
                Text(message).font(.emBody(12)).foregroundStyle(.red)
            }

            Button {
                login()
            } label: {
                HStack { if isLoading { ProgressView().tint(.white) } ; Text("Giriş Yap").bold() }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.emPrimary)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
            }
            .disabled(isLoading)
            Spacer()
        }
        .padding(20)
        .background(Color.emBackground.ignoresSafeArea())
    }

    private func login() {
        isLoading = true
        errorMessage = nil
        _ = auth.signIn(email: email, password: password)
            .sink(receiveCompletion: { completion in
                isLoading = false
                if case .failure(let error) = completion { errorMessage = error.localizedDescription }
            }, receiveValue: { })
    }
}

#Preview { LoginView() }


