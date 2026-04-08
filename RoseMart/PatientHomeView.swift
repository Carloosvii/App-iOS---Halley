import SwiftUI
import MapKit
import PhotosUI

struct PatientHomeView: View {
    @State private var selectedMenu: PatientMenu = .overview
    @State private var panicActive = false
    @State private var selectedRelative: PatientFamilyMember?
    @State private var showAddRelativeSheet = false
    @State private var familyMembers = PatientFamilyMember.samples
    @State private var mapPosition = MapCameraPosition.region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 19.4194, longitude: -99.1657),
            span: MKCoordinateSpan(latitudeDelta: 0.12, longitudeDelta: 0.12)
        )
    )

    private let quickActions: [PatientQuickAction] = [
        PatientQuickAction(title: "Citas", icon: "calendar", accent: .royalBlue),
        PatientQuickAction(title: "Recetas", icon: "pills.fill", accent: .skyBlue),
        PatientQuickAction(title: "Chat", icon: "message.fill", accent: .royalBlue)
    ]

    private let doses: [PatientDose] = [
        PatientDose(name: "Vitamina D", time: "09:00 AM", detail: "1 cápsula después del desayuno"),
        PatientDose(name: "Omega 3", time: "02:00 PM", detail: "02:00 PM • 1 tableta con agua"),
        PatientDose(name: "Magnesio", time: "09:00 PM", detail: "1 cápsula antes de dormir")
    ]

    private let clinics: [PatientClinic] = [
        PatientClinic(
            name: "Médica Roma",
            area: "Roma Norte, CDMX",
            cost: "$500",
            eta: "12 min",
            coordinate: CLLocationCoordinate2D(latitude: 19.4196, longitude: -99.1617)
        ),
        PatientClinic(
            name: "Hospital Condesa",
            area: "Condesa, CDMX",
            cost: "$650",
            eta: "18 min",
            coordinate: CLLocationCoordinate2D(latitude: 19.4127, longitude: -99.1749)
        ),
        PatientClinic(
            name: "Centro Polanco",
            area: "Polanco, CDMX",
            cost: "$720",
            eta: "22 min",
            coordinate: CLLocationCoordinate2D(latitude: 19.4284, longitude: -99.1947)
        )
    ]

    var body: some View {
        AppChrome {
            VStack(spacing: 16) {
                patientHeader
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
        .navigationTitle("Paciente")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .sheet(isPresented: $showAddRelativeSheet) {
            AddPatientFamilySheet { member in
                withAnimation(.spring(response: 0.34, dampingFraction: 0.84)) {
                    familyMembers.append(member)
                    selectedRelative = member
                }
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
    }

    @ViewBuilder
    private var activeSection: some View {
        switch selectedMenu {
        case .overview:
            overviewSection
        case .family:
            familySection
        case .action:
            actionSection
        }
    }

    private var patientHeader: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 10) {
                Text("Tu salud hoy")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.82))

                Text("Carlos")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.white)

                HStack(spacing: 10) {
                    PatientStatusPill(text: "Estable", tint: .green)
                    PatientStatusPill(text: "1 seguimiento", tint: .orangeAlert)
                }
            }

            Spacer()

            PatientProgressRing(score: 87)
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
        HStack(spacing: 10) {
            ForEach(PatientMenu.allCases) { menu in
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
                    .frame(maxWidth: .infinity)
                    .frame(height: 62)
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
    }

    private var overviewSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HeaderBlock(
                eyebrow: "Bienestar",
                title: "Resumen personal",
                subtitle: "Tus acciones rápidas, estado general y próximas dosis."
            )

            HealthStatusCard()

            VStack(alignment: .leading, spacing: 16) {
                SectionTitle("Acciones rápidas")

                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: 16),
                        GridItem(.flexible(), spacing: 16),
                        GridItem(.flexible(), spacing: 16)
                    ],
                    spacing: 16
                ) {
                    ForEach(quickActions) { action in
                        PatientQuickActionCard(action: action)
                    }
                }
            }
            .padding(20)
            .liquidCardStyle()

            VStack(alignment: .leading, spacing: 16) {
                SectionTitle("Próximas dosis")

                ForEach(doses) { dose in
                    PatientDoseRow(dose: dose)
                }
            }
            .padding(20)
            .liquidCardStyle()
        }
    }

    private var familySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HeaderBlock(
                eyebrow: "Familia",
                title: "Árbol genealógico",
                subtitle: "Consulta antecedentes heredados y mantén tu historia familiar actualizada."
            )

            HStack {
                PatientLegendDot(label: "Alto", color: .patientRiskRed)
                PatientLegendDot(label: "Medio", color: .orangeAlert)
                PatientLegendDot(label: "Sano", color: .patientHealthyGreen)

                Spacer()

                Button {
                    showAddRelativeSheet = true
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

            VStack(spacing: 20) {
                PatientGenerationSection(
                    title: "GENERACIÓN ABUELOS",
                    members: familyMembers.filter { $0.generation == .grandparents },
                    selectedID: selectedRelative?.id,
                    action: selectRelative
                )

                PatientGenerationSection(
                    title: "PADRES / TÍOS",
                    members: familyMembers.filter { $0.generation == .parentsAndUncles },
                    selectedID: selectedRelative?.id,
                    action: selectRelative
                )

                PatientGenerationSection(
                    title: "TÚ Y HERMANOS",
                    members: familyMembers.filter { $0.generation == .siblings },
                    selectedID: selectedRelative?.id,
                    action: selectRelative
                )
            }
            .padding(20)
            .liquidCardStyle()

            if let selectedRelative {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        if let photoData = selectedRelative.photoData,
                           let image = UIImage(data: photoData) {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 56, height: 56)
                                .clipShape(Circle())
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text(selectedRelative.name)
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundStyle(Color.deepNavy)

                            Text("\(selectedRelative.relationship.title) • \(selectedRelative.branch.title) • \(selectedRelative.age) años")
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundStyle(Color.deepNavy.opacity(0.56))
                        }

                        Spacer()

                        Button(role: .destructive) {
                            removeRelative(selectedRelative)
                        } label: {
                            Label("Eliminar", systemImage: "trash")
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                        }
                    }

                    Text(selectedRelative.conditions.isEmpty ? "Sin condiciones registradas." : selectedRelative.conditions.map(\.title).joined(separator: ", "))
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.deepNavy.opacity(0.62))
                }
                .padding(20)
                .liquidCardStyle(cornerRadius: 30)
            }
        }
    }

    private var actionSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HeaderBlock(
                eyebrow: "Acción",
                title: "Respuesta rápida",
                subtitle: "Acceso inmediato, comparación preventiva y clínicas cercanas en CDMX."
            )

            Button {
                withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) {
                    panicActive.toggle()
                }
            } label: {
                HStack {
                    Image(systemName: panicActive ? "shield.checkered" : "exclamationmark.triangle.fill")
                    Text(panicActive ? "Pánico Proactivo Activado" : "Botón de Pánico Proactivo")
                    Spacer()
                    Text(panicActive ? "ON" : "OFF")
                }
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundStyle(Color.white)
                .padding(.horizontal, 18)
                .padding(.vertical, 18)
                .background(
                    LinearGradient(
                        colors: panicActive ? [Color.patientHealthyGreen, Color.royalBlue] : [Color.orangeAlert, Color.orangeAlert.opacity(0.8)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            }
            .buttonStyle(LiquidButtonStyle())

            HStack(spacing: 16) {
                CostCard(title: "Chequeo hoy", amount: "$500", tint: .patientHealthyGreen, detail: "Prevención inmediata")
                CostCard(title: "Tratamiento futuro", amount: "$200k", tint: .orangeAlert, detail: "Si se posterga")
            }

            VStack(alignment: .leading, spacing: 14) {
                Text("Clínicas cercanas en CDMX")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.deepNavy)

                PatientClinicsMapCard(position: $mapPosition, clinics: clinics)

                ForEach(clinics) { clinic in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(clinic.name)
                                .font(.system(size: 15, weight: .bold, design: .rounded))
                                .foregroundStyle(Color.deepNavy)

                            Text("\(clinic.area) • \(clinic.eta)")
                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                .foregroundStyle(Color.deepNavy.opacity(0.52))
                        }

                        Spacer()

                        Text(clinic.cost)
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.royalBlue)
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

    private func selectRelative(_ member: PatientFamilyMember) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.82)) {
            selectedRelative = member
        }
    }

    private func removeRelative(_ member: PatientFamilyMember) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.82)) {
            familyMembers.removeAll { $0.id == member.id }
            if selectedRelative?.id == member.id {
                selectedRelative = nil
            }
        }
    }
}

private enum PatientMenu: CaseIterable, Identifiable {
    case overview
    case family
    case action

    var id: Self { self }

    var title: String {
        switch self {
        case .overview: return "Inicio"
        case .family: return "Familia"
        case .action: return "Acción"
        }
    }

    var icon: String {
        switch self {
        case .overview: return "heart.text.square"
        case .family: return "person.3"
        case .action: return "bolt.heart"
        }
    }
}

private struct PatientQuickAction: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
    let accent: Color
}

private struct PatientQuickActionCard: View {
    let action: PatientQuickAction

    var body: some View {
        Button {
        } label: {
            VStack(spacing: 12) {
                Image(systemName: action.icon)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(action.accent)
                    .frame(width: 46, height: 46)
                    .background(action.accent.opacity(0.2), in: Circle())

                Text(action.title)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.deepNavy)
            }
            .frame(maxWidth: .infinity, minHeight: 116)
            .padding(.horizontal, 8)
            .liquidCardStyle(cornerRadius: 30)
        }
        .buttonStyle(LiquidButtonStyle())
    }
}

private struct PatientDose: Identifiable {
    let id = UUID()
    let name: String
    let time: String
    let detail: String
}

private struct PatientDoseRow: View {
    let dose: PatientDose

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
        .background(Color.white.opacity(0.74))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

private enum PatientGeneration {
    case grandparents
    case parentsAndUncles
    case siblings
}

private enum PatientBranch: String, CaseIterable, Identifiable {
    case paternal
    case maternal

    var id: String { rawValue }

    var title: String {
        switch self {
        case .paternal: return "Paterna"
        case .maternal: return "Materna"
        }
    }
}

private enum PatientRelationship: String, CaseIterable, Identifiable {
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

    var generation: PatientGeneration {
        switch self {
        case .grandfather, .grandmother:
            return .grandparents
        case .father, .mother, .uncle, .aunt:
            return .parentsAndUncles
        case .sibling, .selfPerson:
            return .siblings
        }
    }
}

private enum PatientCondition: String, CaseIterable, Identifiable {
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
}

private struct PatientFamilyMember: Identifiable, Equatable {
    let id: UUID
    var name: String
    var relationship: PatientRelationship
    var branch: PatientBranch
    var age: Int
    var conditions: [PatientCondition]
    var isDeceased: Bool
    var photoData: Data?

    init(
        id: UUID = UUID(),
        name: String,
        relationship: PatientRelationship,
        branch: PatientBranch,
        age: Int,
        conditions: [PatientCondition],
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

    var generation: PatientGeneration { relationship.generation }

    var badgeCount: Int { conditions.count }

    var riskColor: Color {
        if conditions.count >= 2 || conditions.contains(.stroke) || conditions.contains(.heartAttack) || conditions.contains(.kidneyDisease) {
            return .patientRiskRed
        }
        if conditions.count == 1 {
            return .orangeAlert
        }
        return .patientHealthyGreen
    }

    var shortLabel: String { String(name.prefix(1)).uppercased() }

    static let samples: [PatientFamilyMember] = [
        PatientFamilyMember(name: "Rosa", relationship: .grandmother, branch: .paternal, age: 78, conditions: [.hypertension, .stroke], isDeceased: false),
        PatientFamilyMember(name: "Jorge", relationship: .grandfather, branch: .maternal, age: 82, conditions: [.diabetes, .kidneyDisease], isDeceased: true),
        PatientFamilyMember(name: "Elena", relationship: .grandmother, branch: .maternal, age: 75, conditions: [.obesity], isDeceased: false),
        PatientFamilyMember(name: "Roberto", relationship: .father, branch: .paternal, age: 58, conditions: [.hypertension], isDeceased: false),
        PatientFamilyMember(name: "Sofía", relationship: .mother, branch: .maternal, age: 54, conditions: [.diabetes], isDeceased: false),
        PatientFamilyMember(name: "Carlos", relationship: .selfPerson, branch: .paternal, age: 31, conditions: [], isDeceased: false),
        PatientFamilyMember(name: "Andrés", relationship: .sibling, branch: .paternal, age: 28, conditions: [], isDeceased: false)
    ]
}

private struct PatientGenerationSection: View {
    let title: String
    let members: [PatientFamilyMember]
    let selectedID: UUID?
    let action: (PatientFamilyMember) -> Void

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
                    Button {
                        action(member)
                    } label: {
                        VStack(spacing: 8) {
                            ZStack(alignment: .topTrailing) {
                                Circle()
                                    .fill(Color.white)
                                    .frame(width: 62, height: 62)
                                    .overlay {
                                        Circle()
                                            .stroke(member.riskColor, lineWidth: member.id == selectedID ? 4 : 3)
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
                                        .background(member.riskColor, in: Circle())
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
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

private struct PatientLegendDot: View {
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

private struct AddPatientFamilySheet: View {
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var relationship: PatientRelationship = .uncle
    @State private var branch: PatientBranch = .paternal
    @State private var age = 40.0
    @State private var selectedConditions: Set<PatientCondition> = []
    @State private var isDeceased = false
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var selectedPhotoData: Data?

    let onSave: (PatientFamilyMember) -> Void

    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 22) {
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

                    PatientSheetField(title: "Nombre", text: $name, placeholder: "Nombre del familiar")

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Parentesco")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.deepNavy.opacity(0.72))

                        Picker("Parentesco", selection: $relationship) {
                            ForEach(PatientRelationship.allCases) { relation in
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
                        Text("Rama")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.deepNavy.opacity(0.72))

                        Picker("Rama", selection: $branch) {
                            ForEach(PatientBranch.allCases) { branch in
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

                    VStack(alignment: .leading, spacing: 14) {
                        Text("Condiciones")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.deepNavy)

                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 10)], spacing: 10) {
                            ForEach(PatientCondition.allCases) { condition in
                                Button {
                                    if selectedConditions.contains(condition) {
                                        selectedConditions.remove(condition)
                                    } else {
                                        selectedConditions.insert(condition)
                                    }
                                } label: {
                                    Text(condition.title)
                                        .font(.system(size: 13, weight: .bold, design: .rounded))
                                        .foregroundStyle(selectedConditions.contains(condition) ? Color.white : Color.deepNavy)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(selectedConditions.contains(condition) ? Color.royalBlue : Color.white.opacity(0.72))
                                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        Toggle("Fallecido", isOn: $isDeceased)
                            .tint(Color.orangeAlert)
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                    }
                }
                .padding(20)
            }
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
                            PatientFamilyMember(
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

private struct CostCard: View {
    let title: String
    let amount: String
    let tint: Color
    let detail: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.deepNavy.opacity(0.62))

            Text(amount)
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(tint)

            Text(detail)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundStyle(Color.deepNavy.opacity(0.52))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .liquidCardStyle(cornerRadius: 28)
    }
}

private struct PatientClinic: Identifiable {
    let id = UUID()
    let name: String
    let area: String
    let cost: String
    let eta: String
    let coordinate: CLLocationCoordinate2D
}

private struct PatientClinicsMapCard: View {
    @Binding var position: MapCameraPosition
    let clinics: [PatientClinic]

    var body: some View {
        Map(position: $position) {
            ForEach(Array(clinics.enumerated()), id: \.element.id) { index, clinic in
                Annotation(clinic.name, coordinate: clinic.coordinate) {
                    VStack(spacing: 4) {
                        Image(systemName: "cross.case.fill")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Color.white)
                            .frame(width: 28, height: 28)
                            .background(index == 0 ? Color.orangeAlert : Color.royalBlue, in: Circle())

                        Text(clinic.name)
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.deepNavy)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.white.opacity(0.92), in: Capsule())
                    }
                }
            }
        }
        .mapStyle(.standard(elevation: .realistic))
        .overlay(alignment: .topLeading) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Ciudad de México")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.deepNavy)

                Text("Roma Norte, Condesa y Polanco")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.deepNavy.opacity(0.56))
            }
            .padding(12)
            .background(Color.white.opacity(0.88), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .padding(12)
        }
        .frame(height: 180)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.royalBlue.opacity(0.14), lineWidth: 1)
        }
    }
}

private struct PatientSheetField: View {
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

private struct PatientStatusPill: View {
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

private struct PatientProgressRing: View {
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
                    AngularGradient(colors: [Color.skyBlue, Color.green, Color.skyBlue], center: .center),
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

private extension Color {
    static let patientRiskRed = Color(red: 0.95, green: 0.32, blue: 0.31)
    static let patientHealthyGreen = Color(red: 0.34, green: 0.78, blue: 0.47)
}

#Preview {
    NavigationStack {
        PatientHomeView()
    }
}
