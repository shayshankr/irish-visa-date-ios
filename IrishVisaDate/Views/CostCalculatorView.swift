import SwiftUI

private let VAC_SERVICE_FEES: [String: Int] = [
    "india":35,"moscow":40,"london":35,"beijing":38,"ankara":36,
    "abudhabi":38,"islamabad":42,"germany":35,"france":35,
    "nigeria":45,"southafrica":40,"philippines":38,"bangladesh":38,
]

struct CostCalculatorView: View {
    @EnvironmentObject var appState: AppState
    var onBack: () -> Void

    @State private var embassyId: String = "india"
    @State private var visaTypeName: String = "SHORT_STAY"
    @State private var vacFee: String = "35"
    @State private var biometric: Bool = false
    @State private var biometricFee: String = "85"
    @State private var courierFee: String = "20"
    @State private var documentsFee: String = "50"
    @State private var insuranceFee: String = "40"
    @State private var otherFee: String = "0"

    private var embassy: Embassy { ALL_EMBASSIES.first { $0.id == embassyId } ?? ALL_EMBASSIES[0] }
    private var visaType: VisaType { VisaType(rawValue: visaTypeName) ?? .shortStay }

    private var total: Int {
        let vac  = Int(vacFee) ?? 0
        let bio  = biometric ? (Int(biometricFee) ?? 0) : 0
        let cur  = Int(courierFee) ?? 0
        let doc  = Int(documentsFee) ?? 0
        let ins  = Int(insuranceFee) ?? 0
        let oth  = Int(otherFee) ?? 0
        return visaType.feeEur + vac + bio + cur + doc + ins + oth
    }

    var body: some View {
        VStack(spacing: 0) {
            IrishNavBar(title: "Cost Calculator", onBack: onBack)
            ScrollView {
                VStack(spacing: 14) {
                    AccentCard(title: "🌍  EMBASSY & VISA TYPE", accentColor: .irishGreen) {
                        Picker("Embassy", selection: $embassyId) {
                            ForEach(ALL_EMBASSIES) { emb in Text("\(emb.flag) \(emb.label)").tag(emb.id) }
                        }
                        .pickerStyle(.menu).tint(.irishGreen)
                        .onChange(of: embassyId) { _ in vacFee = "\(VAC_SERVICE_FEES[embassyId] ?? 35)" }

                        Picker("Visa type", selection: $visaTypeName) {
                            ForEach(VisaType.allCases) { vt in Text(vt.label).tag(vt.rawValue) }
                        }
                        .pickerStyle(.menu).tint(.irishGreen)
                    }

                    AccentCard(title: "💶  COST BREAKDOWN", accentColor: .irishGreen) {
                        CostRow(label: "Visa application fee", value: "€\(visaType.feeEur)", isFixed: true)
                        Divider().background(Color.dividerGreen)
                        CostInputRow(label: "VAC service fee (€)", value: $vacFee)
                        Divider().background(Color.dividerGreen)
                        HStack {
                            Toggle("Biometric appointment", isOn: $biometric)
                                .tint(.irishGreen).font(.subheadline).foregroundColor(.irishGreenDark)
                        }
                        if biometric {
                            CostInputRow(label: "Biometric fee (€)", value: $biometricFee)
                        }
                        Divider().background(Color.dividerGreen)
                        CostInputRow(label: "Return courier (€)", value: $courierFee)
                        Divider().background(Color.dividerGreen)
                        CostInputRow(label: "Document preparation (€)", value: $documentsFee)
                        Divider().background(Color.dividerGreen)
                        CostInputRow(label: "Travel insurance (€)", value: $insuranceFee)
                        Divider().background(Color.dividerGreen)
                        CostInputRow(label: "Other (€)", value: $otherFee)
                    }

                    // Total
                    HStack {
                        Text("TOTAL ESTIMATED COST").font(.subheadline).fontWeight(.black).foregroundColor(.white)
                        Spacer()
                        Text("€\(total)").font(.title).fontWeight(.black).foregroundColor(.white)
                    }
                    .padding(18)
                    .background(Color.irishGreenDark)
                    .clipShape(RoundedRectangle(cornerRadius: 14))

                    Text("* Fees are estimates. Visa fee is non-refundable. Exchange rates may vary.")
                        .font(.caption2).foregroundColor(.textHint).padding(.horizontal, 4)
                }
                .padding(16)
            }
            .background(Color.irishGreenBg)
        }
        .onAppear { embassyId = appState.embassyId; visaTypeName = appState.visaTypeName; vacFee = "\(VAC_SERVICE_FEES[embassyId] ?? 35)" }
    }
}

struct CostRow: View {
    let label: String; let value: String; let isFixed: Bool
    var body: some View {
        HStack {
            Text(label).font(.subheadline).foregroundColor(.irishGreenDark)
            Spacer()
            Text(value).fontWeight(.bold).foregroundColor(isFixed ? .textSecondary : .irishGreenDark)
        }
        .padding(.vertical, 3)
    }
}

struct CostInputRow: View {
    let label: String; @Binding var value: String
    var body: some View {
        HStack {
            Text(label).font(.subheadline).foregroundColor(.irishGreenDark)
            Spacer()
            TextField("0", text: $value)
                .keyboardType(.numberPad).multilineTextAlignment(.trailing)
                .frame(width: 60).fontWeight(.bold).foregroundColor(.irishGreenDark)
        }
        .padding(.vertical, 3)
    }
}
