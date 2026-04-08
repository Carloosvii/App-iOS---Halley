import SwiftUI

struct DoctorPatientSelectionView: View {
    let doctorName: String

    @State private var patients = DoctorPatientRecord.samples
    @State private var showAddPatientSheet = false

    var body: some View {
        AppChrome {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    HeaderBlock(
                        eyebrow: "Pacientes",
                        title: "Selecciona un paciente",
                        subtitle: "Elige entre tus pacientes registrados o agrega uno nuevo antes de abrir el panel clínico."
                    )

                    HStack {
                        Text("Pacientes activos")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.deepNavy)

                        Spacer()

                        Button {
                            showAddPatientSheet = true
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

                    ForEach($patients) { $patient in
                        NavigationLink {
                            DoctorHomeView(doctorName: doctorName, patient: $patient)
                        } label: {
                            HStack(spacing: 14) {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(patient.name)
                                        .font(.system(size: 18, weight: .bold, design: .rounded))
                                        .foregroundStyle(Color.deepNavy)

                                    Text("\(patient.familyMembers.count) familiares registrados")
                                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                                        .foregroundStyle(Color.deepNavy.opacity(0.56))
                                }

                                Spacer()

                                Button(role: .destructive) {
                                    deletePatient(patient.id)
                                } label: {
                                    Image(systemName: "trash")
                                        .font(.system(size: 15, weight: .bold))
                                        .foregroundStyle(Color.orangeAlert)
                                        .frame(width: 36, height: 36)
                                        .background(Color.orangeAlert.opacity(0.12), in: Circle())
                                }
                                .buttonStyle(.plain)

                                Image(systemName: "chevron.right")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundStyle(Color.deepNavy.opacity(0.34))
                            }
                            .padding(20)
                            .liquidCardStyle(cornerRadius: 28)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 28)
                .padding(.bottom, 32)
            }
        }
        .navigationTitle("Pacientes")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .sheet(isPresented: $showAddPatientSheet) {
            AddDoctorPatientSheet { name in
                withAnimation(.spring(response: 0.34, dampingFraction: 0.84)) {
                    patients.append(DoctorPatientRecord(name: name, familyMembers: FamilyMember.samples))
                }
            }
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
        }
    }

    private func deletePatient(_ id: UUID) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.82)) {
            patients.removeAll { $0.id == id }
        }
    }
}

private struct AddDoctorPatientSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var patientName = ""

    let onSave: (String) -> Void

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                DoctorPatientNameField(text: $patientName)
            }
            .padding(20)
            .navigationTitle("Nuevo Paciente")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Guardar") {
                        onSave(patientName)
                        dismiss()
                    }
                    .disabled(patientName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

private struct DoctorPatientNameField: View {
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Nombre del paciente")
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.deepNavy.opacity(0.72))

            TextField("Ej. Mariana Gómez", text: $text)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(Color.white.opacity(0.7))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }
}

#Preview {
    NavigationStack {
        DoctorPatientSelectionView(doctorName: "Carlos")
    }
}
