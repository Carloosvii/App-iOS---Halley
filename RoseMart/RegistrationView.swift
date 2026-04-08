import SwiftUI

struct RegistrationView: View {
    @AppStorage(DoctorCredentialStore.fullNameKey) private var savedDoctorName = ""
    @AppStorage(DoctorCredentialStore.emailKey) private var savedDoctorEmail = ""
    @AppStorage(DoctorCredentialStore.passwordKey) private var savedDoctorPassword = ""

    @State private var fullName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var selectedRole: AccountRole = .patient
    @State private var shouldNavigate = false

    private var isFormValid: Bool {
        !fullName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        email.contains("@") &&
        password.count >= 6
    }

    var body: some View {
        AppChrome {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    HeaderBlock(
                        eyebrow: "Registro",
                        title: "Crea tu cuenta",
                        subtitle: "Completa tus datos y selecciona si ingresarás como doctor o usuario."
                    )

                    VStack(alignment: .leading, spacing: 18) {
                        Text("Tipo de cuenta")
                            .font(.system(size: 17, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.deepNavy)

                        Picker("Tipo de cuenta", selection: $selectedRole) {
                            ForEach(AccountRole.allCases) { role in
                                Text(role.title).tag(role)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    .padding(22)
                    .liquidCardStyle()

                    VStack(spacing: 16) {
                        FormField(
                            title: "Nombre completo",
                            placeholder: "Escribe tu nombre",
                            text: $fullName,
                            keyboardType: .default,
                            textContentType: .name
                        )

                        FormField(
                            title: "Correo electrónico",
                            placeholder: "correo@ejemplo.com",
                            text: $email,
                            keyboardType: .emailAddress,
                            textContentType: .emailAddress
                        )

                        SecureFormField(
                            title: "Contraseña",
                            placeholder: "Mínimo 6 caracteres",
                            text: $password
                        )
                    }
                    .padding(22)
                    .liquidCardStyle()

                    Button {
                        persistRegistration()
                        shouldNavigate = true
                    } label: {
                        HStack {
                            Text("Continuar como \(selectedRole.title)")
                            Spacer()
                            Image(systemName: "arrow.right.circle.fill")
                        }
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundStyle(isFormValid ? Color.white : Color.deepNavy.opacity(0.4))
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 18)
                        .background(isFormValid ? Color.royalBlue : Color.white.opacity(0.35))
                        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                    }
                    .buttonStyle(LiquidButtonStyle())
                    .disabled(!isFormValid)

                    Text("El rol seleccionado ajustará la experiencia inicial dentro de la app.")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.deepNavy.opacity(0.55))
                }
                .padding(.horizontal, 20)
                .padding(.top, 28)
                .padding(.bottom, 32)
            }
        }
        .navigationTitle("Registro")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .navigationDestination(isPresented: $shouldNavigate) {
            destinationView
        }
    }

    @ViewBuilder
    private var destinationView: some View {
        switch selectedRole {
        case .doctor:
            DoctorLoginView(prefilledEmail: email, registrationCompleted: true)
        case .patient:
            PatientDashboard()
        }
    }

    private func persistRegistration() {
        guard selectedRole == .doctor else { return }

        savedDoctorName = fullName
        savedDoctorEmail = email
        savedDoctorPassword = password
    }
}

private enum AccountRole: String, CaseIterable, Identifiable {
    case doctor
    case patient

    var id: String { rawValue }

    var title: String {
        switch self {
        case .doctor:
            return "Doctor"
        case .patient:
            return "Usuario"
        }
    }
}

private struct FormField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    let keyboardType: UIKeyboardType
    let textContentType: UITextContentType?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.deepNavy.opacity(0.72))

            TextField(placeholder, text: $text)
                .textInputAutocapitalization(.never)
                .keyboardType(keyboardType)
                .textContentType(textContentType)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(Color.white.opacity(0.5))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }
}

private struct SecureFormField: View {
    let title: String
    let placeholder: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.deepNavy.opacity(0.72))

            SecureField(placeholder, text: $text)
                .textContentType(.password)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(Color.white.opacity(0.5))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }
}

#Preview {
    NavigationStack {
        RegistrationView()
    }
}
