import SwiftUI
import SceneKit

enum AnatomicalOrgan: String, CaseIterable, Identifiable {
    case heart
    case liver
    case kidneys
    case brain

    var id: String { rawValue }

    var title: String {
        switch self {
        case .heart: return "Corazón"
        case .liver: return "Hígado"
        case .kidneys: return "Riñones"
        case .brain: return "Cerebro"
        }
    }

    var icon: String {
        switch self {
        case .heart: return "heart.fill"
        case .liver: return "cross.vial.fill"
        case .kidneys: return "drop.fill"
        case .brain: return "brain.head.profile"
        }
    }

    var tint: Color {
        switch self {
        case .heart: return .orangeAlert
        case .liver: return .royalBlue
        case .kidneys: return .skyBlue
        case .brain: return .deepNavy
        }
    }

    var stressLevel: Double {
        switch self {
        case .heart: return 0.74
        case .liver: return 0.42
        case .kidneys: return 0.61
        case .brain: return 0.33
        }
    }

    var conditionTitle: String {
        switch self {
        case .heart: return "Frecuencia elevada"
        case .liver: return "Carga metabólica media"
        case .kidneys: return "Perfusión irregular"
        case .brain: return "Actividad estable"
        }
    }

    var conditionSummary: String {
        switch self {
        case .heart:
            return "Se detecta una señal de estrés cardiovascular. Conviene reducir carga, revisar HRV y reforzar prevención cardiorrenal."
        case .liver:
            return "El órgano mantiene volumen conservado, con una lectura metabólica compatible con fatiga moderada."
        case .kidneys:
            return "La señal vascular sugiere control temprano de hidratación, presión y función renal."
        case .brain:
            return "No hay indicadores críticos inmediatos, aunque se recomienda seguimiento de sueño y carga cognitiva."
        }
    }

    var metrics: [OrganMetric] {
        switch self {
        case .heart:
            return [
                OrganMetric(title: "Heart Rate", value: "130 bpm"),
                OrganMetric(title: "Blood Status", value: "170/60"),
                OrganMetric(title: "Blood Count", value: "80-90")
            ]
        case .liver:
            return [
                OrganMetric(title: "Carga", value: "68%"),
                OrganMetric(title: "Enzimas", value: "ALT alta"),
                OrganMetric(title: "Riesgo", value: "Moderado")
            ]
        case .kidneys:
            return [
                OrganMetric(title: "Filtrado", value: "74 ml/min"),
                OrganMetric(title: "Hidratación", value: "Media"),
                OrganMetric(title: "Riesgo", value: "Alto")
            ]
        case .brain:
            return [
                OrganMetric(title: "Sueño", value: "7.2 h"),
                OrganMetric(title: "Estrés", value: "Controlado"),
                OrganMetric(title: "Riesgo", value: "Bajo")
            ]
        }
    }
}

struct OrganMetric: Identifiable {
    let id = UUID()
    let title: String
    let value: String
}

struct DoctorOrgan3DModuleView: View {
    @Binding var selectedOrgan: AnatomicalOrgan

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            organSelector

            HStack(alignment: .top, spacing: 16) {
                organViewerCard
                conditionCard
            }

            skeletonCard
        }
        .padding(20)
        .liquidCardStyle()
    }

    private var organSelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(AnatomicalOrgan.allCases) { organ in
                    Button {
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.8)) {
                            selectedOrgan = organ
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: organ.icon)
                            Text(organ.title)
                        }
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundStyle(selectedOrgan == organ ? Color.white : Color.deepNavy)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .background(selectedOrgan == organ ? organ.tint : Color.white.opacity(0.72))
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var organViewerCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(selectedOrgan.title)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.deepNavy)

                Spacer()

                Text("3D")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(selectedOrgan.tint)
            }

            OrganSceneView(selectedOrgan: selectedOrgan)
                .frame(height: 280)
                .background(Color.white.opacity(0.82))
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))

            Text("Arrastra para rotar y explorar el órgano.")
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundStyle(Color.deepNavy.opacity(0.56))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var conditionCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Condición del órgano")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(Color.deepNavy)

            Text(selectedOrgan.conditionTitle)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundStyle(selectedOrgan.tint)

            Text(selectedOrgan.conditionSummary)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(Color.deepNavy.opacity(0.62))

            VStack(spacing: 12) {
                ForEach(selectedOrgan.metrics) { metric in
                    HStack {
                        Text(metric.title)
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.deepNavy.opacity(0.56))

                        Spacer()

                        Text(metric.value)
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.deepNavy)
                    }
                    .padding(14)
                    .background(Color.white.opacity(0.78))
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                }
            }

            Spacer()
        }
        .padding(18)
        .frame(maxWidth: .infinity, minHeight: 380, alignment: .topLeading)
        .background(Color.white.opacity(0.78))
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private var skeletonCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Mapa anatómico")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(Color.deepNavy)

            Text("Vista corporal completa con el órgano seleccionado resaltado.")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(Color.deepNavy.opacity(0.58))

            SkeletonSceneView(selectedOrgan: selectedOrgan)
                .frame(height: 320)
                .background(Color.white.opacity(0.82))
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        }
    }
}

private struct OrganSceneView: UIViewRepresentable {
    let selectedOrgan: AnatomicalOrgan

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.backgroundColor = .clear
        view.autoenablesDefaultLighting = true
        view.allowsCameraControl = true
        view.scene = makeScene(for: selectedOrgan)
        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        uiView.scene = makeScene(for: selectedOrgan)
    }

    private func makeScene(for organ: AnatomicalOrgan) -> SCNScene {
        let scene = SCNScene()
        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.position = SCNVector3(0, 0, 12)
        scene.rootNode.addChildNode(cameraNode)

        let ambient = SCNNode()
        ambient.light = SCNLight()
        ambient.light?.type = .ambient
        ambient.light?.intensity = 700
        scene.rootNode.addChildNode(ambient)

        let omni = SCNNode()
        omni.light = SCNLight()
        omni.light?.type = .omni
        omni.position = SCNVector3(0, 8, 12)
        scene.rootNode.addChildNode(omni)

        let organNode = OrganNodeFactory.makeNode(for: organ)
        organNode.runAction(.repeatForever(.rotateBy(x: 0, y: 0.5, z: 0, duration: 6)))
        scene.rootNode.addChildNode(organNode)
        return scene
    }
}

private struct SkeletonSceneView: UIViewRepresentable {
    let selectedOrgan: AnatomicalOrgan

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.backgroundColor = .clear
        view.autoenablesDefaultLighting = true
        view.allowsCameraControl = true
        view.scene = makeScene(for: selectedOrgan)
        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        uiView.scene = makeScene(for: selectedOrgan)
    }

    private func makeScene(for organ: AnatomicalOrgan) -> SCNScene {
        let scene = SCNScene()
        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.position = SCNVector3(0, 0.8, 16)
        scene.rootNode.addChildNode(cameraNode)

        let ambient = SCNNode()
        ambient.light = SCNLight()
        ambient.light?.type = .ambient
        ambient.light?.intensity = 900
        scene.rootNode.addChildNode(ambient)

        let body = SkeletonNodeFactory.makeBody(highlightedOrgan: organ)
        body.runAction(.repeatForever(.rotateBy(x: 0, y: 0.35, z: 0, duration: 9)))
        scene.rootNode.addChildNode(body)
        return scene
    }
}

private enum OrganNodeFactory {
    static func makeNode(for organ: AnatomicalOrgan) -> SCNNode {
        switch organ {
        case .heart:
            return heartNode()
        case .liver:
            return liverNode()
        case .kidneys:
            return kidneysNode()
        case .brain:
            return brainNode()
        }
    }

    private static func material(_ color: UIColor) -> SCNMaterial {
        let material = SCNMaterial()
        material.diffuse.contents = color
        material.specular.contents = UIColor.white
        material.shininess = 0.9
        return material
    }

    private static func heartNode() -> SCNNode {
        let root = SCNNode()
        let left = SCNNode(geometry: SCNSphere(radius: 1.45))
        left.geometry?.materials = [material(.systemRed)]
        left.position = SCNVector3(-0.9, 0.3, 0)

        let right = SCNNode(geometry: SCNSphere(radius: 1.28))
        right.geometry?.materials = [material(.systemPink)]
        right.position = SCNVector3(0.75, 0.5, 0)

        let ventricle = SCNNode(geometry: SCNCone(topRadius: 0.2, bottomRadius: 1.5, height: 3.8))
        ventricle.geometry?.materials = [material(.systemRed.withAlphaComponent(0.95))]
        ventricle.position = SCNVector3(0, -1.6, 0)

        let aorta = SCNNode(geometry: SCNTube(innerRadius: 0.18, outerRadius: 0.42, height: 2.2))
        aorta.geometry?.materials = [material(.brown)]
        aorta.eulerAngles = SCNVector3(.pi / 2.7, 0, -.pi / 4)
        aorta.position = SCNVector3(0.1, 2.5, 0)

        [left, right, ventricle, aorta].forEach(root.addChildNode)
        return root
    }

    private static func liverNode() -> SCNNode {
        let root = SCNNode()
        let body = SCNNode(geometry: SCNSphere(radius: 2.2))
        body.geometry?.materials = [material(UIColor(red: 0.55, green: 0.22, blue: 0.17, alpha: 1))]
        body.scale = SCNVector3(1.8, 0.8, 1.0)

        let lobe = SCNNode(geometry: SCNSphere(radius: 1.4))
        lobe.geometry?.materials = [material(UIColor(red: 0.48, green: 0.18, blue: 0.14, alpha: 1))]
        lobe.scale = SCNVector3(1.4, 0.7, 0.9)
        lobe.position = SCNVector3(-1.9, -0.2, 0.3)

        [body, lobe].forEach(root.addChildNode)
        return root
    }

    private static func kidneysNode() -> SCNNode {
        let root = SCNNode()
        let left = SCNNode(geometry: SCNSphere(radius: 1.35))
        left.geometry?.materials = [material(UIColor(red: 0.68, green: 0.18, blue: 0.15, alpha: 1))]
        left.scale = SCNVector3(0.9, 1.3, 0.7)
        left.position = SCNVector3(-1.7, 0, 0)

        let right = SCNNode(geometry: SCNSphere(radius: 1.35))
        right.geometry?.materials = [material(UIColor(red: 0.74, green: 0.23, blue: 0.18, alpha: 1))]
        right.scale = SCNVector3(0.9, 1.3, 0.7)
        right.position = SCNVector3(1.7, 0, 0)

        [left, right].forEach(root.addChildNode)
        return root
    }

    private static func brainNode() -> SCNNode {
        let root = SCNNode()
        let color = UIColor(white: 0.92, alpha: 1)
        let left = SCNNode(geometry: SCNSphere(radius: 1.65))
        left.geometry?.materials = [material(color)]
        left.position = SCNVector3(-1.1, 0, 0)
        left.scale = SCNVector3(1.0, 0.88, 0.95)

        let right = SCNNode(geometry: SCNSphere(radius: 1.65))
        right.geometry?.materials = [material(color)]
        right.position = SCNVector3(1.1, 0, 0)
        right.scale = SCNVector3(1.0, 0.88, 0.95)

        let stem = SCNNode(geometry: SCNCylinder(radius: 0.38, height: 1.5))
        stem.geometry?.materials = [material(UIColor(white: 0.85, alpha: 1))]
        stem.position = SCNVector3(0, -1.7, 0)

        [left, right, stem].forEach(root.addChildNode)
        return root
    }
}

private enum SkeletonNodeFactory {
    static func makeBody(highlightedOrgan: AnatomicalOrgan) -> SCNNode {
        let root = SCNNode()
        let boneMaterial = baseMaterial(.white)

        let skull = node(SCNSphere(radius: 1.25), material: boneMaterial, position: SCNVector3(0, 4.7, 0))
        let torso = node(SCNCapsule(capRadius: 1.0, height: 4.2), material: boneMaterial, position: SCNVector3(0, 1.8, 0))
        torso.scale = SCNVector3(1.1, 1.0, 0.65)

        let pelvis = node(SCNCapsule(capRadius: 0.9, height: 1.7), material: boneMaterial, position: SCNVector3(0, -1.1, 0))
        pelvis.scale = SCNVector3(1.4, 0.55, 0.6)

        let leftArm = limbNode(material: boneMaterial, position: SCNVector3(-2.1, 2.0, 0), rotation: 0.45)
        let rightArm = limbNode(material: boneMaterial, position: SCNVector3(2.1, 2.0, 0), rotation: -0.45)
        let leftLeg = legNode(material: boneMaterial, position: SCNVector3(-0.9, -4.0, 0))
        let rightLeg = legNode(material: boneMaterial, position: SCNVector3(0.9, -4.0, 0))

        let highlight = highlightNode(for: highlightedOrgan)

        [skull, torso, pelvis, leftArm, rightArm, leftLeg, rightLeg, highlight].forEach(root.addChildNode)
        return root
    }

    private static func highlightNode(for organ: AnatomicalOrgan) -> SCNNode {
        let color = UIColor(organ.tint)
        switch organ {
        case .heart:
            let heart = node(SCNSphere(radius: 0.55), material: baseMaterial(color), position: SCNVector3(0.2, 2.2, 1.1))
            heart.scale = SCNVector3(0.9, 1.15, 0.7)
            return heart
        case .liver:
            let liver = node(SCNBox(width: 2.2, height: 0.8, length: 1.1, chamferRadius: 0.3), material: baseMaterial(color), position: SCNVector3(0.6, 1.3, 0.9))
            liver.eulerAngles = SCNVector3(0.15, 0.12, -0.12)
            return liver
        case .kidneys:
            let pair = SCNNode()
            let left = node(SCNSphere(radius: 0.46), material: baseMaterial(color), position: SCNVector3(-0.7, 0.8, 0.95))
            left.scale = SCNVector3(0.8, 1.2, 0.6)
            let right = node(SCNSphere(radius: 0.46), material: baseMaterial(color), position: SCNVector3(0.7, 0.8, 0.95))
            right.scale = SCNVector3(0.8, 1.2, 0.6)
            [left, right].forEach(pair.addChildNode)
            return pair
        case .brain:
            let brain = node(SCNSphere(radius: 0.95), material: baseMaterial(color), position: SCNVector3(0, 4.8, 0.9))
            brain.scale = SCNVector3(1.4, 0.9, 0.7)
            return brain
        }
    }

    private static func limbNode(material: SCNMaterial, position: SCNVector3, rotation: Float) -> SCNNode {
        let arm = SCNNode()
        let upper = node(SCNCapsule(capRadius: 0.23, height: 2.5), material: material, position: SCNVector3(0, 0.8, 0))
        upper.eulerAngles.z = rotation
        let lower = node(SCNCapsule(capRadius: 0.19, height: 2.3), material: material, position: SCNVector3(0.8 * (rotation > 0 ? -1 : 1), -0.9, 0))
        lower.eulerAngles.z = rotation * 1.2
        arm.position = position
        [upper, lower].forEach(arm.addChildNode)
        return arm
    }

    private static func legNode(material: SCNMaterial, position: SCNVector3) -> SCNNode {
        let leg = SCNNode()
        let upper = node(SCNCapsule(capRadius: 0.26, height: 3.0), material: material, position: SCNVector3(0, 1.3, 0))
        let lower = node(SCNCapsule(capRadius: 0.22, height: 2.8), material: material, position: SCNVector3(0, -1.3, 0))
        [upper, lower].forEach(leg.addChildNode)
        leg.position = position
        return leg
    }

    private static func node(_ geometry: SCNGeometry, material: SCNMaterial, position: SCNVector3) -> SCNNode {
        let node = SCNNode(geometry: geometry)
        node.geometry?.materials = [material]
        node.position = position
        return node
    }

    private static func baseMaterial(_ color: UIColor) -> SCNMaterial {
        let material = SCNMaterial()
        material.diffuse.contents = color
        material.specular.contents = UIColor.white
        material.roughness.contents = 0.35
        return material
    }
}

