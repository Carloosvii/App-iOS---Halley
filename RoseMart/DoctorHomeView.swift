import SwiftUI
import PhotosUI

struct DoctorHomeView: View {
    let doctorName: String
    @Binding var patient: DoctorPatientRecord

    @State private var selectedMenu: DoctorMenu = .digitalTwin
    @State private var selectedOrgan3D: AnatomicalOrgan = .heart
    @State private var shieldProgress: Double = 0.72
    @State private var selectedFamilyMember: FamilyMember?
    @State private var showAddFamilySheet = false

    private let clinics: [ClinicComparison] = [
        ClinicComparison(name: "Clínica Norte", checkupCost: "$500", futureCost: "$200k", distance: "1.2 km"),
        ClinicComparison(name: "Vital Care", checkupCost: "$620", futureCost: "$185k", distance: "2.8 km"),
        ClinicComparison(name: "Blue Heart", checkupCost: "$540", futureCost: "$210k", distance: "4.1 km")
    ]

    private var healthScore: Int {
        max(58, 96 - Int(selectedOrgan3D.stressLevel * 38))
    }

    private var organStressLevel: Double {
        selectedOrgan3D.stressLevel
    }

    private var geneticRisks: [GeneticRisk] {
        GeneticEngine.risks(from: patient.familyMembers)
    }

    private var omnivitalNarrative: String {
        GeneticEngine.narrative(from: geneticRisks)
    }

    private var preventionRecommendations: [PreventiveRecommendation] {
        GeneticEngine.recommendations(from: geneticRisks)
    }

    var body: some View {
        AppChrome {
            VStack(spacing: 16) {
                doctorHeader
                    .padding(.horizontal, 18)
                    .padding(.top, 18)

                topMenu
                    .padding(.horizontal, 18)

                ScrollView(showsIndicators: false) {
                    activeSection
                        .padding(.horizontal, 18)
                        .padding(.top, 4)
                        .padding(.bottom, 34)
                }
            }
        }
        .navigationTitle("Panel Doctor")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .sheet(isPresented: $showAddFamilySheet) {
            AddFamilyMemberSheet { member in
                withAnimation(.spring(response: 0.34, dampingFraction: 0.84)) {
                    patient.familyMembers.append(member)
                    selectedFamilyMember = member
                }
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
    }

    @ViewBuilder
    private var activeSection: some View {
        switch selectedMenu {
        case .digitalTwin:
            digitalTwinSection
        case .data:
            dataSection
        case .prevention:
            preventionSection
        case .family:
            familySection
        case .action:
            actionSection
        }
    }

    private var doctorHeader: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 10) {
                Text("Buenos días")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.82))

                Text(doctorName)
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.white)

                Text("Paciente activo: \(patient.name)")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.9))

                HStack(spacing: 10) {
                    StatusPill(text: "En línea", tint: .green)
                    StatusPill(text: "2 Alertas", tint: .orangeAlert)
                }
            }

            Spacer()

            ProgressRing(score: healthScore)
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [Color.royalBlue, Color.deepNavy],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .stroke(Color.white.opacity(0.18), lineWidth: 1)
        }
    }

    private var topMenu: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(DoctorMenu.allCases) { menu in
                    Button {
                        withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                            selectedMenu = menu
                        }
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: menu.icon)
                                .font(.system(size: 16, weight: .semibold))

                            Text(menu.title)
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                        }
                        .foregroundStyle(selectedMenu == menu ? Color.royalBlue : Color.deepNavy.opacity(0.55))
                        .frame(width: 84, height: 62)
                        .background(selectedMenu == menu ? Color.white : Color.white.opacity(0.55))
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .stroke(selectedMenu == menu ? Color.royalBlue.opacity(0.35) : Color.clear, lineWidth: 1.2)
                        }
                    }
                    .buttonStyle(LiquidButtonStyle())
                }
            }
            .padding(.horizontal, 2)
        }
    }

    private var digitalTwinSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader(
                title: "Órganos 3D",
                subtitle: "Selecciona un órgano, explora su modelo 3D y revisa su condición clínica junto al mapa anatómico.",
                icon: "rotate.3d"
            )

            DoctorOrgan3DModuleView(selectedOrgan: $selectedOrgan3D)
        }
    }

    private var dataSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader(
                title: "Dashboard de Datos",
                subtitle: "Monitoreo estilo Apple Watch para agotamiento, ECG y rigidez arterial.",
                icon: "waveform.path.ecg"
            )

            VStack(spacing: 14) {
                HStack(spacing: 14) {
                    ExhaustionGaugeCard(level: organStressLevel)
                    ECGCard(isAlerting: organStressLevel >= 0.65)
                }

                PressureCard(level: organStressLevel)
            }
            .padding(20)
            .liquidCardStyle()
        }
    }

    private var preventionSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader(
                title: "Escudo Preventivo",
                subtitle: "Más actividad física, más protección genética proyectada.",
                icon: "shield.lefthalf.filled"
            )

            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("10 km hoy = +0.5% protección genética")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.deepNavy)

                        Text("El sistema adapta la prevención en función de ejercicio, sueño y adherencia.")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundStyle(Color.deepNavy.opacity(0.58))
                    }

                    Spacer()

                    Button("+0.5%") {
                        shieldProgress = min(1.0, shieldProgress + 0.005)
                    }
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color.orangeAlert, in: Capsule())
                }

                GeometryReader { proxy in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.deepNavy.opacity(0.1))

                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [Color.royalBlue, Color.orangeAlert],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: proxy.size.width * shieldProgress)
                    }
                }
                .frame(height: 16)

                Text("\(Int(shieldProgress * 100))% de escudo activo")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.royalBlue)
            }
            .padding(20)
            .liquidCardStyle()
        }
    }

    private var familySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader(
                title: "Familia",
                subtitle: "Árbol genealógico interactivo, riesgo por herencia y predicciones IA del paciente seleccionado.",
                icon: "person.3.fill"
            )

            HStack {
                RiskLegendDot(label: "Grave", color: .riskRed)
                RiskLegendDot(label: "Medio", color: .orangeAlert)
                RiskLegendDot(label: "Sano", color: .healthyGreen)

                Spacer()

                Button {
                    showAddFamilySheet = true
                } label: {
                    Label("Agregar", systemImage: "plus")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color.orangeAlert, in: Capsule())
                }
                .buttonStyle(LiquidButtonStyle())
            }

            Text("Árbol de \(patient.name)")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(Color.deepNavy)

            familyTreeCard

            if let selectedFamilyMember {
                familyDetailCard(for: selectedFamilyMember)
            }

            geneticPredictionsCard
        }
    }

    private var actionSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader(
                title: "Acción y Costos",
                subtitle: "Decisiones rápidas frente a riesgos, con comparación preventiva.",
                icon: "bolt.heart.fill"
            )

            VStack(alignment: .leading, spacing: 16) {
                Button {
                } label: {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                        Text("Pánico Proactivo")
                        Spacer()
                        Image(systemName: "arrow.up.right")
                    }
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 18)
                    .background(
                        LinearGradient(
                            colors: [Color.orangeAlert, Color.orangeAlert.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                }
                .buttonStyle(LiquidButtonStyle())

                ForEach(clinics) { clinic in
                    HStack(alignment: .top, spacing: 12) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(clinic.name)
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                .foregroundStyle(Color.deepNavy)

                            Text(clinic.distance)
                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                .foregroundStyle(Color.royalBlue)
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 4) {
                            Text("Hoy \(clinic.checkupCost)")
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundStyle(Color.green)

                            Text("Futuro \(clinic.futureCost)")
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .foregroundStyle(Color.orangeAlert)
                        }
                    }
                    .padding(16)
                    .background(Color.white.opacity(0.74))
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                }
            }
            .padding(20)
            .liquidCardStyle()
        }
    }

    private var familyTreeCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            FamilyGenerationSection(
                title: "GENERACIÓN ABUELOS",
                members: patient.familyMembers.filter { $0.generation == .grandparents },
                selectedID: selectedFamilyMember?.id,
                action: selectFamilyMember
            )

            FamilyGenerationSection(
                title: "PADRES / TÍOS",
                members: patient.familyMembers.filter { $0.generation == .parentsAndUncles },
                selectedID: selectedFamilyMember?.id,
                action: selectFamilyMember
            )

            FamilyGenerationSection(
                title: "TÚ Y HERMANOS",
                members: patient.familyMembers.filter { $0.generation == .siblings },
                selectedID: selectedFamilyMember?.id,
                action: selectFamilyMember
            )
        }
        .padding(20)
        .liquidCardStyle()
    }

    private func familyDetailCard(for member: FamilyMember) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                if let photoData = member.photoData,
                   let image = UIImage(data: photoData) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 56, height: 56)
                        .clipShape(Circle())
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(member.name)
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.deepNavy)

                    Text("\(member.relationship.title) • \(member.branch.title) • \(member.age) años")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color.deepNavy.opacity(0.58))
                }

                Spacer()

                Text(member.riskLevel.label)
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(member.riskLevel.color)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(member.riskLevel.color.opacity(0.14), in: Capsule())
            }

            if member.isDeceased {
                Label("Familiar fallecido", systemImage: "cross.case.fill")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.deepNavy.opacity(0.7))
            }

            Text(member.conditions.isEmpty ? "Sin condiciones registradas." : member.conditions.map(\.title).joined(separator: ", "))
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(Color.deepNavy.opacity(0.62))

            HStack {
                Button("Cerrar") {
                    selectedFamilyMember = nil
                }
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.royalBlue)

                Spacer()

                Button(role: .destructive) {
                    deleteFamilyMember(member)
                } label: {
                    Label("Eliminar", systemImage: "trash")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                }
            }
        }
        .padding(20)
        .liquidCardStyle(cornerRadius: 30)
    }

    private var geneticPredictionsCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("Predicciones Genéticas IA")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.deepNavy)

                Spacer()

                Text("OmniVital IA")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.royalBlue)
            }

            VStack(spacing: 14) {
                ForEach(geneticRisks) { risk in
                    AnimatedRiskBar(risk: risk)
                }
            }

            Text(omnivitalNarrative)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(Color.deepNavy.opacity(0.64))

            VStack(alignment: .leading, spacing: 12) {
                Text("Recomendaciones priorizadas")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.deepNavy)

                ForEach(preventionRecommendations) { recommendation in
                    RecommendationRow(recommendation: recommendation)
                }
            }
        }
        .padding(20)
        .liquidCardStyle()
    }

    private func sectionHeader(title: String, subtitle: String, icon: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color.royalBlue)
                .frame(width: 40, height: 40)
                .background(Color.royalBlue.opacity(0.14), in: Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.deepNavy)

                Text(subtitle)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.deepNavy.opacity(0.58))
            }

            Spacer()
        }
    }

    private func selectFamilyMember(_ member: FamilyMember) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.82)) {
            selectedFamilyMember = member
        }
    }

    private func deleteFamilyMember(_ member: FamilyMember) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.82)) {
            patient.familyMembers.removeAll { $0.id == member.id }
            if selectedFamilyMember?.id == member.id {
                selectedFamilyMember = nil
            }
        }
    }
}

private enum DoctorMenu: CaseIterable, Identifiable {
    case digitalTwin
    case data
    case prevention
    case family
    case action

    var id: Self { self }

    var title: String {
        switch self {
        case .digitalTwin: return "Gemelo"
        case .data: return "Datos"
        case .prevention: return "Escudo"
        case .family: return "Familia"
        case .action: return "Acción"
        }
    }

    var icon: String {
        switch self {
        case .digitalTwin: return "gearshape"
        case .data: return "waveform.path"
        case .prevention: return "shield"
        case .family: return "person.3"
        case .action: return "bolt"
        }
    }
}

private enum OrganHotspot: CaseIterable {
    case heart
    case lungs
    case kidneys

    var title: String {
        switch self {
        case .heart: return "Corazón"
        case .lungs: return "Pulmones"
        case .kidneys: return "Riñones"
        }
    }

    func tint(for stress: Double) -> Color {
        stress > 0.55 ? .orangeAlert : .royalBlue
    }

    func summary(for years: Int) -> String {
        switch self {
        case .heart:
            return "Riesgo de fatiga cardiovascular estimado para \(max(1, years + 6)) años si no mejora la recuperación."
        case .lungs:
            return "Capacidad respiratoria estable, con estrés leve proyectado si continúa la carga laboral."
        case .kidneys:
            return "Prioridad hereditaria media-alta. Se recomienda vigilar hidratación y presión pulsátil."
        }
    }

    func timeline(for years: Int) -> [RiskEvent] {
        switch self {
        case .heart:
            return [
                RiskEvent(year: "Hoy", detail: "HRV baja y patrón de agotamiento elevado.", tint: .orangeAlert),
                RiskEvent(year: "\(years + 3) años", detail: "Sube la probabilidad de inflamación vascular.", tint: .orangeAlert),
                RiskEvent(year: "\(years + 7) años", detail: "Conviene chequeo cardiometabólico preventivo.", tint: .royalBlue)
            ]
        case .lungs:
            return [
                RiskEvent(year: "Hoy", detail: "Saturación normal, tolerancia estable al esfuerzo.", tint: .royalBlue),
                RiskEvent(year: "\(years + 4) años", detail: "Estrés ocupacional puede reducir recuperación.", tint: .orangeAlert),
                RiskEvent(year: "\(years + 8) años", detail: "Monitorizar capacidad pulmonar en revisiones.", tint: .royalBlue)
            ]
        case .kidneys:
            return [
                RiskEvent(year: "Hoy", detail: "La rigidez arterial ya sugiere vigilar función renal.", tint: .orangeAlert),
                RiskEvent(year: "\(years + 2) años", detail: "Aumenta el foco preventivo por antecedente familiar.", tint: .orangeAlert),
                RiskEvent(year: "\(years + 6) años", detail: "Chequeo renal anual recomendado.", tint: .royalBlue)
            ]
        }
    }
}

private struct RiskEvent: Identifiable {
    let id = UUID()
    let year: String
    let detail: String
    let tint: Color
}

private struct ClinicComparison: Identifiable {
    let id = UUID()
    let name: String
    let checkupCost: String
    let futureCost: String
    let distance: String
}

struct DoctorPatientRecord: Identifiable {
    let id: UUID
    var name: String
    var familyMembers: [FamilyMember]

    init(id: UUID = UUID(), name: String, familyMembers: [FamilyMember]) {
        self.id = id
        self.name = name
        self.familyMembers = familyMembers
    }

    static let samples: [DoctorPatientRecord] = [
        DoctorPatientRecord(name: "Carlos Lopez", familyMembers: FamilyMember.samples),
        DoctorPatientRecord(
            name: "Hector Hernandez",
            familyMembers: [
                FamilyMember(name: "Alicia", relationship: .grandmother, branch: .maternal, age: 79, conditions: [.diabetes], isDeceased: false),
                FamilyMember(name: "Luis", relationship: .father, branch: .paternal, age: 60, conditions: [.hypertension, .heartAttack], isDeceased: false),
                FamilyMember(name: "Hector", relationship: .selfPerson, branch: .paternal, age: 34, conditions: [], isDeceased: false),
                FamilyMember(name: "Mariana", relationship: .sibling, branch: .paternal, age: 27, conditions: [], isDeceased: false)
            ]
        ),
        DoctorPatientRecord(
            name: "Edgar",
            familyMembers: [
                FamilyMember(name: "Marta", relationship: .grandmother, branch: .maternal, age: 81, conditions: [.alzheimer], isDeceased: false),
                FamilyMember(name: "Ruben", relationship: .grandfather, branch: .paternal, age: 84, conditions: [.stroke], isDeceased: true),
                FamilyMember(name: "Edgar", relationship: .selfPerson, branch: .paternal, age: 29, conditions: [], isDeceased: false)
            ]
        )
    ]
}

enum FamilyGeneration {
    case grandparents
    case parentsAndUncles
    case siblings
}

enum FamilyBranch: String, CaseIterable, Identifiable {
    case paternal
    case maternal

    var id: String { rawValue }

    var title: String {
        switch self {
        case .paternal: return "Rama paterna"
        case .maternal: return "Rama materna"
        }
    }
}

enum RelationshipType: String, CaseIterable, Identifiable {
    case grandfather
    case grandmother
    case father
    case mother
    case uncle
    case aunt
    case sibling
    case selfPerson

    var id: String { rawValue }

    var title: String {
        switch self {
        case .grandfather: return "Abuelo"
        case .grandmother: return "Abuela"
        case .father: return "Padre"
        case .mother: return "Madre"
        case .uncle: return "Tío"
        case .aunt: return "Tía"
        case .sibling: return "Hermano/a"
        case .selfPerson: return "Tú"
        }
    }

    var generation: FamilyGeneration {
        switch self {
        case .grandfather, .grandmother:
            return .grandparents
        case .father, .mother, .uncle, .aunt:
            return .parentsAndUncles
        case .sibling, .selfPerson:
            return .siblings
        }
    }

    var weight: Double {
        switch self {
        case .selfPerson:
            return 1.0
        case .father, .mother:
            return 0.95
        case .grandfather, .grandmother:
            return 0.80
        case .sibling:
            return 0.72
        case .uncle, .aunt:
            return 0.45
        }
    }
}

enum ConditionType: String, CaseIterable, Identifiable {
    case hypertension
    case diabetes
    case kidneyDisease
    case stroke
    case colonCancer
    case obesity
    case arrhythmia
    case alzheimer
    case pancreatitis
    case heartAttack

    var id: String { rawValue }

    var title: String {
        switch self {
        case .hypertension: return "Hipertensión"
        case .diabetes: return "Diabetes"
        case .kidneyDisease: return "Enf. renal"
        case .stroke: return "ACV"
        case .colonCancer: return "Cáncer colon"
        case .obesity: return "Obesidad"
        case .arrhythmia: return "Arritmia"
        case .alzheimer: return "Alzheimer"
        case .pancreatitis: return "Pancreatitis"
        case .heartAttack: return "Infarto"
        }
    }

    var organWeights: [OrganType: Double] {
        switch self {
        case .hypertension:
            return [.heart: 0.42, .kidneys: 0.30, .brain: 0.18]
        case .diabetes:
            return [.pancreas: 0.52, .kidneys: 0.26, .heart: 0.16]
        case .kidneyDisease:
            return [.kidneys: 0.68, .heart: 0.14]
        case .stroke:
            return [.brain: 0.60, .heart: 0.18]
        case .colonCancer:
            return [.colon: 0.72]
        case .obesity:
            return [.heart: 0.24, .pancreas: 0.28, .colon: 0.14]
        case .arrhythmia:
            return [.heart: 0.58]
        case .alzheimer:
            return [.brain: 0.54]
        case .pancreatitis:
            return [.pancreas: 0.70]
        case .heartAttack:
            return [.heart: 0.75, .brain: 0.10]
        }
    }
}

struct FamilyMember: Identifiable, Equatable {
    let id: UUID
    var name: String
    var relationship: RelationshipType
    var branch: FamilyBranch
    var age: Int
    var conditions: [ConditionType]
    var isDeceased: Bool
    var photoData: Data?

    init(
        id: UUID = UUID(),
        name: String,
        relationship: RelationshipType,
        branch: FamilyBranch,
        age: Int,
        conditions: [ConditionType],
        isDeceased: Bool,
        photoData: Data? = nil
    ) {
        self.id = id
        self.name = name
        self.relationship = relationship
        self.branch = branch
        self.age = age
        self.conditions = conditions
        self.isDeceased = isDeceased
        self.photoData = photoData
    }

    var generation: FamilyGeneration {
        relationship.generation
    }

    var badgeCount: Int {
        conditions.count
    }

    var riskLevel: FamilyRiskLevel {
        if conditions.count >= 2 || conditions.contains(.heartAttack) || conditions.contains(.kidneyDisease) || conditions.contains(.stroke) {
            return .high
        }
        if conditions.count == 1 {
            return .medium
        }
        return .healthy
    }

    var shortLabel: String {
        String(name.prefix(1)).uppercased()
    }

    static let samples: [FamilyMember] = [
        FamilyMember(name: "Rosa", relationship: .grandmother, branch: .paternal, age: 78, conditions: [.hypertension, .stroke], isDeceased: false),
        FamilyMember(name: "Jorge", relationship: .grandfather, branch: .maternal, age: 82, conditions: [.diabetes, .kidneyDisease], isDeceased: true),
        FamilyMember(name: "Elena", relationship: .grandmother, branch: .maternal, age: 75, conditions: [.obesity], isDeceased: false),
        FamilyMember(name: "Roberto", relationship: .father, branch: .paternal, age: 58, conditions: [.hypertension], isDeceased: false),
        FamilyMember(name: "Sofía", relationship: .mother, branch: .maternal, age: 54, conditions: [.diabetes], isDeceased: false),
        FamilyMember(name: "Carlos", relationship: .selfPerson, branch: .paternal, age: 31, conditions: [], isDeceased: false),
        FamilyMember(name: "Andrés", relationship: .sibling, branch: .paternal, age: 28, conditions: [], isDeceased: false)
    ]
}

enum FamilyRiskLevel {
    case high
    case medium
    case healthy

    var color: Color {
        switch self {
        case .high: return .riskRed
        case .medium: return .orangeAlert
        case .healthy: return .healthyGreen
        }
    }

    var label: String {
        switch self {
        case .high: return "Riesgo alto"
        case .medium: return "Riesgo medio"
        case .healthy: return "Sano"
        }
    }
}

enum OrganType: String, CaseIterable, Identifiable {
    case heart
    case kidneys
    case brain
    case pancreas
    case colon

    var id: String { rawValue }

    var title: String {
        switch self {
        case .heart: return "Corazón"
        case .kidneys: return "Riñones"
        case .brain: return "Cerebro"
        case .pancreas: return "Páncreas"
        case .colon: return "Colon"
        }
    }
}

private struct GeneticRisk: Identifiable {
    let id = UUID()
    let organ: OrganType
    let value: Double

    var tint: Color {
        if value >= 0.65 { return .riskRed }
        if value >= 0.38 { return .orangeAlert }
        return .healthyGreen
    }

    var label: String {
        if value >= 0.65 { return "Alto" }
        if value >= 0.38 { return "Moderado" }
        return "Bajo"
    }
}

private struct PreventiveRecommendation: Identifiable {
    let id = UUID()
    let title: String
    let detail: String
    let urgency: Int

    var tint: Color {
        urgency <= 1 ? .riskRed : urgency == 2 ? .orangeAlert : .royalBlue
    }
}

private enum GeneticEngine {
    static func risks(from members: [FamilyMember]) -> [GeneticRisk] {
        let totalWeight = max(1.0, members.reduce(0) { $0 + $1.relationship.weight })

        return OrganType.allCases.map { organ in
            let accumulated = members.reduce(0.0) { partial, member in
                let conditionLoad = member.conditions.reduce(0.0) { running, condition in
                    running + (condition.organWeights[organ] ?? 0)
                }
                return partial + (conditionLoad * member.relationship.weight)
            }

            return GeneticRisk(organ: organ, value: min(1.0, accumulated / totalWeight))
        }
    }

    static func narrative(from risks: [GeneticRisk]) -> String {
        let sorted = risks.sorted { $0.value > $1.value }
        guard let first = sorted.first, let second = sorted.dropFirst().first else {
            return "No hay suficientes datos familiares para inferir una señal clara todavía."
        }

        return "OmniVital IA detecta un patrón dominante en \(first.organ.title.lowercased()) y un segundo foco en \(second.organ.title.lowercased()). La carga hereditaria proviene sobre todo de ascendencia directa con eventos cardiovasculares y metabólicos, por lo que conviene adelantar controles preventivos."
    }

    static func recommendations(from risks: [GeneticRisk]) -> [PreventiveRecommendation] {
        let sorted = risks.sorted { $0.value > $1.value }

        return sorted.prefix(4).enumerated().map { index, risk in
            let recommendation: (String, String)

            switch risk.organ {
            case .heart:
                recommendation = ("Solicitar perfil cardiometabólico", "Incluye ECG, HRV y control de presión en la próxima revisión.")
            case .kidneys:
                recommendation = ("Vigilar función renal", "Prioriza creatinina, microalbuminuria e hidratación estructurada.")
            case .brain:
                recommendation = ("Monitoreo neurovascular", "Evalúa sueño, presión y riesgo cerebrovascular con seguimiento anual.")
            case .pancreas:
                recommendation = ("Control glucémico temprano", "Reforzar HbA1c, nutrición y actividad para reducir carga pancreática.")
            case .colon:
                recommendation = ("Tamizaje digestivo preventivo", "Considera colonoscopia temprana y ajuste alimentario con fibra.")
            }

            return PreventiveRecommendation(
                title: recommendation.0,
                detail: recommendation.1,
                urgency: index + 1
            )
        }
    }
}

private struct FamilyGenerationSection: View {
    let title: String
    let members: [FamilyMember]
    let selectedID: UUID?
    let action: (FamilyMember) -> Void

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        VStack(spacing: 14) {
            Text(title)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .tracking(1.6)
                .foregroundStyle(Color.deepNavy.opacity(0.45))

            LazyVGrid(columns: columns, spacing: 18) {
                ForEach(members) { member in
                    FamilyNodeView(
                        member: member,
                        isSelected: member.id == selectedID,
                        action: { action(member) }
                    )
                }
            }
        }
    }
}

private struct FamilyNodeView: View {
    let member: FamilyMember
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack(alignment: .topTrailing) {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 62, height: 62)
                        .overlay {
                            Circle()
                                .stroke(member.riskLevel.color, lineWidth: isSelected ? 4 : 3)
                        }

                    if let photoData = member.photoData,
                       let image = UIImage(data: photoData) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 54, height: 54)
                            .clipShape(Circle())
                    } else {
                        Text(member.shortLabel)
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.deepNavy)
                    }

                    if member.badgeCount > 0 {
                        Text("\(member.badgeCount)")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.white)
                            .frame(width: 20, height: 20)
                            .background(member.riskLevel.color, in: Circle())
                            .offset(x: 8, y: -6)
                    }

                    if member.isDeceased {
                        Image(systemName: "cross.case.fill")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Color.deepNavy.opacity(0.52))
                            .offset(x: 6, y: 42)
                    }
                }

                Text(member.name)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.deepNavy)

                Text("\(member.relationship.title.lowercased()) • \(member.age)a")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.deepNavy.opacity(0.42))
                    .multilineTextAlignment(.center)
            }
        }
        .buttonStyle(.plain)
    }
}

private struct RiskLegendDot: View {
    let label: String
    let color: Color

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)

            Text(label)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(Color.deepNavy.opacity(0.55))
        }
    }
}

private struct AnimatedRiskBar: View {
    let risk: GeneticRisk
    @State private var animatedValue: Double = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(risk.organ.title)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.deepNavy)

                Spacer()

                Text("\(Int(risk.value * 100))% • \(risk.label)")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(risk.tint)
            }

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.deepNavy.opacity(0.1))

                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [risk.tint.opacity(0.7), risk.tint],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: proxy.size.width * animatedValue)
                }
            }
            .frame(height: 14)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.7)) {
                animatedValue = risk.value
            }
        }
        .onChange(of: risk.value) { _, newValue in
            withAnimation(.easeOut(duration: 0.5)) {
                animatedValue = newValue
            }
        }
    }
}

private struct RecommendationRow: View {
    let recommendation: PreventiveRecommendation

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(recommendation.urgency)")
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(Color.white)
                .frame(width: 28, height: 28)
                .background(recommendation.tint, in: Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(recommendation.title)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.deepNavy)

                Text(recommendation.detail)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.deepNavy.opacity(0.56))
            }

            Spacer()
        }
        .padding(14)
        .background(Color.white.opacity(0.72))
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

private struct AddFamilyMemberSheet: View {
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var relationship: RelationshipType = .uncle
    @State private var branch: FamilyBranch = .paternal
    @State private var age = 40.0
    @State private var selectedConditions: Set<ConditionType> = []
    @State private var isDeceased = false
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var selectedPhotoData: Data?

    let onSave: (FamilyMember) -> Void

    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(spacing: 14) {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Foto")
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundStyle(Color.deepNavy.opacity(0.72))

                            HStack(spacing: 14) {
                                Group {
                                    if let selectedPhotoData,
                                       let image = UIImage(data: selectedPhotoData) {
                                        Image(uiImage: image)
                                            .resizable()
                                            .scaledToFill()
                                    } else {
                                        Image(systemName: "person.crop.circle.fill")
                                            .resizable()
                                            .scaledToFit()
                                            .foregroundStyle(Color.royalBlue.opacity(0.7))
                                            .padding(10)
                                    }
                                }
                                .frame(width: 64, height: 64)
                                .background(Color.white.opacity(0.7), in: Circle())
                                .clipShape(Circle())

                                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                                    Text("Seleccionar foto")
                                        .font(.system(size: 14, weight: .bold, design: .rounded))
                                        .foregroundStyle(Color.royalBlue)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 10)
                                        .background(Color.white.opacity(0.7), in: Capsule())
                                }
                            }
                        }

                        DoctorSheetField(title: "Nombre", text: $name, placeholder: "Nombre del familiar")

                        VStack(alignment: .leading, spacing: 10) {
                            Text("Parentesco")
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundStyle(Color.deepNavy.opacity(0.72))

                            Picker("Parentesco", selection: $relationship) {
                                ForEach(RelationshipType.allCases) { relation in
                                    Text(relation.title).tag(relation)
                                }
                            }
                            .pickerStyle(.menu)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .background(Color.white.opacity(0.7))
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            Text("Rama familiar")
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundStyle(Color.deepNavy.opacity(0.72))

                            Picker("Rama", selection: $branch) {
                                ForEach(FamilyBranch.allCases) { branch in
                                    Text(branch.title).tag(branch)
                                }
                            }
                            .pickerStyle(.segmented)
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("Edad")
                                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                                    .foregroundStyle(Color.deepNavy.opacity(0.72))

                                Spacer()

                                Text("\(Int(age)) años")
                                    .font(.system(size: 14, weight: .bold, design: .rounded))
                                    .foregroundStyle(Color.royalBlue)
                            }

                            Slider(value: $age, in: 1...100, step: 1)
                                .tint(Color.royalBlue)
                        }
                    }
                    .padding(20)
                    .liquidCardStyle()

                    VStack(alignment: .leading, spacing: 14) {
                        Text("Condiciones")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.deepNavy)

                        FlexibleConditionGrid(selection: $selectedConditions)

                        Toggle("Fallecido", isOn: $isDeceased)
                            .tint(Color.orangeAlert)
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                    }
                    .padding(20)
                    .liquidCardStyle()
                }
                .padding(20)
            }
            .background(Color.clear)
            .navigationTitle("Agregar Familiar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Guardar") {
                        onSave(
                            FamilyMember(
                                name: name,
                                relationship: relationship,
                                branch: branch,
                                age: Int(age),
                                conditions: Array(selectedConditions).sorted { $0.title < $1.title },
                                isDeceased: isDeceased,
                                photoData: selectedPhotoData
                            )
                        )
                        dismiss()
                    }
                    .disabled(!isValid)
                }
            }
        }
        .onChange(of: selectedPhotoItem) { _, newItem in
            Task {
                selectedPhotoData = try? await newItem?.loadTransferable(type: Data.self)
            }
        }
    }
}

private struct DoctorSheetField: View {
    let title: String
    @Binding var text: String
    let placeholder: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.deepNavy.opacity(0.72))

            TextField(placeholder, text: $text)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(Color.white.opacity(0.7))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }
}

private struct FlexibleConditionGrid: View {
    @Binding var selection: Set<ConditionType>

    private let columns = [
        GridItem(.adaptive(minimum: 120), spacing: 10)
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 10) {
            ForEach(ConditionType.allCases) { condition in
                Button {
                    if selection.contains(condition) {
                        selection.remove(condition)
                    } else {
                        selection.insert(condition)
                    }
                } label: {
                    Text(condition.title)
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(selection.contains(condition) ? Color.white : Color.deepNavy)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(selection.contains(condition) ? Color.royalBlue : Color.white.opacity(0.72))
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }
}

private struct StatusPill: View {
    let text: String
    let tint: Color

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(tint)
                .frame(width: 8, height: 8)

            Text(text)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(tint)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.12), in: Capsule())
    }
}

private struct ProgressRing: View {
    let score: Int

    private var progress: Double {
        Double(score) / 100
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.18), lineWidth: 10)
                .frame(width: 82, height: 82)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    AngularGradient(colors: [Color.skyBlue, Color.healthyGreen, Color.skyBlue], center: .center),
                    style: StrokeStyle(lineWidth: 10, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .frame(width: 82, height: 82)

            VStack(spacing: 2) {
                Text("\(score)")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.white)

                Text("SALUD")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.78))
            }
        }
    }
}

private struct ExhaustionGaugeCard: View {
    let level: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("HRV")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(Color.deepNavy)

            ZStack {
                Circle()
                    .trim(from: 0.1, to: 0.9)
                    .stroke(Color.deepNavy.opacity(0.1), style: StrokeStyle(lineWidth: 16, lineCap: .round))
                    .rotationEffect(.degrees(108))

                Circle()
                    .trim(from: 0.1, to: min(0.9, 0.1 + (level * 0.8)))
                    .stroke(Color.orangeAlert, style: StrokeStyle(lineWidth: 16, lineCap: .round))
                    .rotationEffect(.degrees(108))

                VStack(spacing: 6) {
                    Text("ALTO")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.orangeAlert)

                    Text("Descansa 24h")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color.deepNavy.opacity(0.58))
                }
            }
            .frame(height: 160)

            Text("Nivel de agotamiento")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(Color.deepNavy)
        }
        .frame(maxWidth: .infinity)
        .padding(18)
        .background(Color.white.opacity(0.78))
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
    }
}

private struct ECGCard: View {
    let isAlerting: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("ECG")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(Color.deepNavy)

            TimelineView(.animation) { context in
                let phase = context.date.timeIntervalSinceReferenceDate

                ECGWaveShape(phase: phase)
                    .stroke(isAlerting ? Color.orangeAlert : Color.royalBlue, lineWidth: 3)
                    .frame(height: 80)
                    .padding(.top, 22)
                    .overlay(alignment: .topTrailing) {
                        if isAlerting {
                            Circle()
                                .fill(Color.orangeAlert)
                                .frame(width: 10, height: 10)
                                .opacity(sin(phase * 4) > 0 ? 1 : 0.25)
                        }
                    }
            }

            Text(isAlerting ? "Arritmia silenciosa detectada" : "Ritmo sin anomalías")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(isAlerting ? Color.orangeAlert : Color.royalBlue)
        }
        .frame(maxWidth: .infinity)
        .padding(18)
        .background(Color.white.opacity(0.78))
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
    }
}

private struct PressureCard: View {
    let level: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Presión estimada")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.deepNavy)

                Spacer()

                Text(level > 0.55 ? "Rigidez alta" : "Rigidez media")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(level > 0.55 ? Color.orangeAlert : Color.royalBlue)
            }

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.deepNavy.opacity(0.1))

                    Capsule()
                        .fill(level > 0.55 ? Color.orangeAlert : Color.royalBlue)
                        .frame(width: proxy.size.width * max(0.2, level))
                }
            }
            .frame(height: 16)

            Text("Indicador basado en velocidad de pulso y recuperación vascular.")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(Color.deepNavy.opacity(0.56))
        }
        .padding(18)
        .background(Color.white.opacity(0.78))
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
    }
}

private struct ECGWaveShape: Shape {
    let phase: TimeInterval

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let midY = rect.midY
        let width = rect.width

        path.move(to: CGPoint(x: 0, y: midY))

        for x in stride(from: 0.0, through: width, by: 2) {
            let normalized = x / width
            let spike = exp(-pow((normalized - 0.35 - (sin(phase * 0.8) * 0.03)), 2) / 0.0008) * 34
            let wave = sin((normalized * 8 + phase) * .pi * 2) * 5
            let y = midY + wave - spike + exp(-pow(normalized - 0.5, 2) / 0.002) * 16
            path.addLine(to: CGPoint(x: x, y: y))
        }

        return path
    }
}

private extension Color {
    static let riskRed = Color(red: 0.95, green: 0.32, blue: 0.31)
    static let healthyGreen = Color(red: 0.34, green: 0.78, blue: 0.47)
}

#Preview {
    NavigationStack {
        DoctorHomeView(doctorName: "Carlos", patient: .constant(DoctorPatientRecord.samples[0]))
    }
}
