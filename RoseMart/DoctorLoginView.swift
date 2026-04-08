import SwiftUI

struct DoctorCredentialStore {
    static let fullNameKey = "doctor.fullName"
    static let emailKey = "doctor.email"
    static let passwordKey = "doctor.password"
}

struct DoctorLoginView: View {
    @AppStorage(DoctorCredentialStore.fullNameKey) private var savedDoctorName = ""
    @AppStorage(DoctorCredentialStore.emailKey) private var savedDoctorEmail = ""
    @AppStorage(DoctorCredentialStore.passwordKey) private var savedDoctorPassword = ""

    @State private var email = ""
    @State private var password = ""
    @State private var showPatientSelection = false
    @State private var errorMessage = ""

    private let registrationCompleted: Bool

    init(prefilledEmail: String = "", registrationCompleted: Bool = false) {
        _email = State(initialValue: prefilledEmail)
        self.registrationCompleted = registrationCompleted
    }

    private var hasSavedDoctor: Bool {
        !savedDoctorEmail.isEmpty && !savedDoctorPassword.isEmpty
    }

    var body: some View {
        AppChrome {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    HeaderBlock(
                        eyebrow: "Acceso Médico",
                        title: "Ingresa como doctor",
                        subtitle: "Usa el correo y la contraseña registrados previamente para abrir el panel clínico."
                    )

                    if registrationCompleted {
                        InfoBanner(
                            icon: "checkmark.seal.fill",
                            title: "Cuenta médica registrada",
                            message: "Ahora valida tus credenciales para acceder a la vista del doctor."
                        )
                    } else if !hasSavedDoctor {
                        InfoBanner(
                            icon: "person.crop.circle.badge.exclamationmark",
                            title: "Sin credenciales registradas",
                            message: "Primero crea una cuenta de doctor desde el formulario de registro."
                        )
                    }

                    VStack(spacing: 16) {
                        DoctorInputField(
                            title: "Correo",
                            placeholder: "doctor@clinica.com",
                            text: $email,
                            isSecure: false
                        )

                        DoctorInputField(
                            title: "Contraseña",
                            placeholder: "Ingresa tu contraseña",
                            text: $password,
                            isSecure: true
                        )
                    }
                    .padding(22)
                    .liquidCardStyle()

                    if !errorMessage.isEmpty {
                        Text(errorMessage)
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.orangeAlert)
                            .padding(.horizontal, 6)
                    }

                    Button {
                        validateDoctorAccess()
                    } label: {
                        HStack {
                            Text("Entrar al panel médico")
                            Spacer()
                            Image(systemName: "lock.open.display")
                        }
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.white)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 18)
                        .background(
                            LinearGradient(
                                colors: [Color.royalBlue, Color.deepNavy],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                    }
                    .buttonStyle(LiquidButtonStyle())
                    .disabled(!hasSavedDoctor)
                    .opacity(hasSavedDoctor ? 1.0 : 0.5)

                    Text(hasSavedDoctor ? "Doctor registrado: \(savedDoctorName.isEmpty ? savedDoctorEmail : savedDoctorName)" : "Registra primero una cuenta médica para habilitar este acceso.")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.deepNavy.opacity(0.58))
                }
                .padding(.horizontal, 20)
                .padding(.top, 28)
                .padding(.bottom, 32)
            }
        }
        .navigationTitle("Login Doctor")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .navigationDestination(isPresented: $showPatientSelection) {
            DoctorPatientSelectionView(doctorName: savedDoctorName.isEmpty ? "Carlos" : savedDoctorName)
        }
    }

    private func validateDoctorAccess() {
        errorMessage = ""

        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let savedNormalizedEmail = savedDoctorEmail.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        guard normalizedEmail == savedNormalizedEmail,
              password == savedDoctorPassword else {
            errorMessage = "Correo o contraseña incorrectos. Usa las credenciales que registraste."
            return
        }

        showPatientSelection = true
    }
}

private struct DoctorInputField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    let isSecure: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.deepNavy.opacity(0.72))

            Group {
                if isSecure {
                    SecureField(placeholder, text: $text)
                        .textContentType(.password)
                } else {
                    TextField(placeholder, text: $text)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .textContentType(.emailAddress)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color.white.opacity(0.52))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }
}

private struct InfoBanner: View {
    let icon: String
    let title: String
    let message: String

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color.orangeAlert)
                .frame(width: 34, height: 34)
                .background(Color.orangeAlert.opacity(0.14), in: Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.deepNavy)

                Text(message)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.deepNavy.opacity(0.62))
            }

            Spacer()
        }
        .padding(18)
        .liquidCardStyle(cornerRadius: 28)
    }
}

#Preview {
    NavigationStack {
        DoctorLoginView()
    }
}
