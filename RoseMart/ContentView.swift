import SwiftUI

// MARK: - VISTA PRINCIPAL
struct ContentView: View {
    var body: some View {
        NavigationStack {
            RoleSelectorView()
        }
    }
}

// MARK: - SELECTOR DE ROL
struct RoleSelectorView: View {
    var body: some View {
        AppChrome {
            VStack(spacing: 36) {
                Spacer()

                VStack(spacing: 14) {
                    Text("Bienvenido")
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.deepNavy)

                    Text("Selecciona tu perfil para continuar")
                        .font(.system(size: 18, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.deepNavy.opacity(0.62))
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 24)

                VStack(spacing: 20) {
                    NavigationLink {
                        DoctorLoginView()
                    } label: {
                        RoleCard(
                            title: "Soy Doctor",
                            subtitle: "Panel clínico y métricas del día",
                            icon: "stethoscope",
                            accent: .royalBlue
                        )
                    }

                    NavigationLink {
                        PatientDashboard()
                    } label: {
                        RoleCard(
                            title: "Soy Paciente",
                            subtitle: "Seguimiento, citas y bienestar",
                            icon: "person.fill",
                            accent: .skyBlue
                        )
                    }
                }
                .padding(.horizontal, 24)

                NavigationLink {
                    RegistrationView()
                } label: {
                    Text("Crear cuenta")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color.deepNavy)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(.ultraThinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 26, style: .continuous)
                                .stroke(Color.royalBlue.opacity(0.28), lineWidth: 1)
                        }
                }
                .padding(.horizontal, 24)

                Spacer()

                Text("Privacidad y seguridad garantizada")
                    .font(.caption)
                    .foregroundStyle(Color.deepNavy.opacity(0.45))
                    .padding(.bottom, 8)
            }
            .padding(.vertical, 24)
        }
        .navigationBarHidden(true)
    }
}

// MARK: - DASHBOARD PACIENTE
struct PatientDashboard: View {
    var body: some View {
        PatientHomeView()
    }
}

// MARK: - ESTRUCTURA BASE REUTILIZABLE
struct AppChrome<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        ZStack {
            AnimatedBackground()

            content
        }
    }
}

// MARK: - FONDO ANIMADO
struct AnimatedBackground: View {
    var body: some View {
        TimelineView(.animation) { context in
            let t = context.date.timeIntervalSinceReferenceDate

            ZStack {
                LinearGradient(
                    colors: [
                        Color.skyBlue.opacity(0.58),
                        Color.white.opacity(0.92),
                        Color.royalBlue.opacity(0.42)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                movingCircle(
                    color: .royalBlue.opacity(0.62),
                    blur: 125,
                    size: 430,
                    t: t,
                    speedX: 0.24,
                    speedY: 0.20,
                    amplitudeX: 160,
                    amplitudeY: 120,
                    phase: 0.3
                )

                movingCircle(
                    color: .skyBlue.opacity(0.55),
                    blur: 140,
                    size: 380,
                    t: t,
                    speedX: 0.17,
                    speedY: 0.26,
                    amplitudeX: 180,
                    amplitudeY: 150,
                    phase: 1.1
                )

                movingCircle(
                    color: .white.opacity(0.82),
                    blur: 110,
                    size: 340,
                    t: t,
                    speedX: 0.22,
                    speedY: 0.18,
                    amplitudeX: 140,
                    amplitudeY: 170,
                    phase: 2.4
                )

                movingCircle(
                    color: .deepNavy.opacity(0.28),
                    blur: 135,
                    size: 360,
                    t: t,
                    speedX: 0.14,
                    speedY: 0.21,
                    amplitudeX: 150,
                    amplitudeY: 140,
                    phase: 3.1
                )
            }
        }
    }

    private func movingCircle(
        color: Color,
        blur: CGFloat,
        size: CGFloat,
        t: TimeInterval,
        speedX: Double,
        speedY: Double,
        amplitudeX: Double,
        amplitudeY: Double,
        phase: Double
    ) -> some View {
        Circle()
            .fill(color)
            .frame(width: size, height: size)
            .offset(
                x: CGFloat(cos(t * speedX + phase) * amplitudeX),
                y: CGFloat(sin(t * speedY + phase) * amplitudeY)
            )
            .blur(radius: blur)
    }
}

// MARK: - COMPONENTES LIQUID
struct RoleCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let accent: Color

    var body: some View {
        HStack(spacing: 18) {
            Image(systemName: icon)
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(accent)
                .frame(width: 58, height: 58)
                .background(
                    Circle()
                        .fill(accent.opacity(0.24))
                )

            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.deepNavy)

                Text(subtitle)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.deepNavy.opacity(0.62))
                    .multilineTextAlignment(.leading)
            }

            Spacer(minLength: 12)

            Image(systemName: "arrow.right")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(Color.deepNavy.opacity(0.7))
        }
        .padding(22)
        .liquidCardStyle()
    }
}

struct MetricCard: View {
    let metric: QuickMetric

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Image(systemName: metric.icon)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Color.royalBlue)
                .frame(width: 48, height: 48)
                .background(
                    Circle()
                        .fill(Color.royalBlue.opacity(0.18))
                )

            Text(metric.value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(Color.deepNavy)

            Text(metric.title)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(Color.deepNavy.opacity(0.6))
        }
        .frame(width: 148, alignment: .leading)
        .padding(20)
        .liquidCardStyle()
    }
}

struct PatientRow: View {
    let item: PatientDayItem

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: item.icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Color.royalBlue)
                .frame(width: 46, height: 46)
                .background(
                    Circle()
                        .fill(Color.skyBlue.opacity(0.22))
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.deepNavy)

                Text(item.detail)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.deepNavy.opacity(0.58))
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Color.deepNavy.opacity(0.38))
        }
        .padding(18)
        .liquidCardStyle(cornerRadius: 28)
    }
}

struct HealthStatusCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Estado de salud")
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.deepNavy.opacity(0.7))

            HStack(alignment: .lastTextBaseline, spacing: 8) {
                Text("87")
                    .font(.system(size: 54, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.deepNavy)

                Text("/ 100")
                    .font(.system(size: 22, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.deepNavy.opacity(0.5))
            }

            Text("Tu balance general está estable. Continúa con hidratación y descanso regular.")
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundStyle(Color.deepNavy.opacity(0.62))

            HStack(spacing: 12) {
                Label("Sueño estable", systemImage: "bed.double.fill")
                Label("Ritmo normal", systemImage: "heart.fill")
            }
            .font(.system(size: 13, weight: .semibold, design: .rounded))
            .foregroundStyle(Color.royalBlue)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(24)
        .liquidCardStyle(cornerRadius: 35)
    }
}

struct QuickActionCard: View {
    let action: QuickAction

    var body: some View {
        Button {
        } label: {
            VStack(spacing: 12) {
                Image(systemName: action.icon)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(action.accent)
                    .frame(width: 46, height: 46)
                    .background(
                        Circle()
                            .fill(action.accent.opacity(0.2))
                    )

                Text(action.title)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.deepNavy)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, minHeight: 116)
            .padding(.horizontal, 8)
            .liquidCardStyle(cornerRadius: 30)
        }
        .buttonStyle(LiquidButtonStyle())
    }
}

struct MedicationDoseRow: View {
    let dose: MedicationDose

    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(dose.name)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.deepNavy)

                Text(dose.detail)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.deepNavy.opacity(0.56))
            }

            Spacer()

            Text(dose.time)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(Color.royalBlue)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.skyBlue.opacity(0.22), in: Capsule())
        }
        .padding(18)
        .liquidCardStyle(cornerRadius: 28)
    }
}

struct HeaderBlock: View {
    let eyebrow: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(eyebrow.uppercased())
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .tracking(1.2)
                .foregroundStyle(Color.royalBlue)

            Text(title)
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(Color.deepNavy)

            Text(subtitle)
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundStyle(Color.deepNavy.opacity(0.6))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct SectionTitle: View {
    let title: String

    init(_ title: String) {
        self.title = title
    }

    var body: some View {
        Text(title)
            .font(.system(size: 20, weight: .bold, design: .rounded))
            .foregroundStyle(Color.deepNavy)
    }
}

// MARK: - MODELOS
struct QuickMetric: Identifiable {
    let id = UUID()
    let title: String
    let value: String
    let icon: String
}

struct PatientDayItem: Identifiable {
    let id = UUID()
    let name: String
    let detail: String
    let icon: String
}

struct QuickAction: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
    let accent: Color
}

struct MedicationDose: Identifiable {
    let id = UUID()
    let name: String
    let time: String
    let detail: String
}

// MARK: - ESTILO
struct LiquidButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .opacity(configuration.isPressed ? 0.94 : 1.0)
            .animation(.spring(response: 0.28, dampingFraction: 0.72), value: configuration.isPressed)
    }
}

extension View {
    func liquidCardStyle(cornerRadius: CGFloat = 35) -> some View {
        self
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                .white.opacity(0.72),
                                Color.skyBlue.opacity(0.24),
                                Color.royalBlue.opacity(0.42)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.1
                    )
            }
            .shadow(color: Color.deepNavy.opacity(0.08), radius: 24, x: 0, y: 12)
    }
}

extension Color {
    static let skyBlue = Color(red: 0.42, green: 0.82, blue: 1.0)
    static let royalBlue = Color(red: 0.00, green: 0.33, blue: 1.0)
    static let deepNavy = Color(red: 0.04, green: 0.09, blue: 0.24)
    static let orangeAlert = Color(red: 1.0, green: 0.58, blue: 0.0)
}

// MARK: - PREVIEW
#Preview {
    ContentView()
}
