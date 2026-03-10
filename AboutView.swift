import SwiftUI

struct AboutView: View {
    @Binding var isPresented: Bool

    private let references: [(label: String, fahrenheit: Double, celsius: Double)] = [
        ("Water Boils",     212, 100),
        ("Body Temperature", 98.6, 37),
        ("Room Temp",        72,  22.2),
        ("Water Freezes",    32,   0),
        ("Absolute Zero", -459.67, -273.15),
    ]

    var body: some View {
        ZStack(alignment: .topTrailing) {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {

                    // Title
                    VStack(alignment: .leading, spacing: 4) {
                        Text("tempConvert")
                            .font(.system(size: 32, weight: .black, design: .rounded))
                        Text("Version 2.0")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.secondary)
                    }

                    Divider()

                    // About text
                    VStack(alignment: .leading, spacing: 10) {
                        Text("About")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.secondary)
                            .textCase(.uppercase)
                            .tracking(1.2)

                        Text("A fast, simple temperature converter for everyday use. Convert between Fahrenheit and Celsius instantly — no internet required.")
                            .font(.system(size: 15))
                            .foregroundColor(.primary)
                            .lineSpacing(4)
                    }

                    Divider()

                    // Formulas
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Formulas")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.secondary)
                            .textCase(.uppercase)
                            .tracking(1.2)

                        FormulaRow(
                            label: "°F to °C",
                            formula: "(°F − 32) × 5⁄9"
                        )
                        FormulaRow(
                            label: "°C to °F",
                            formula: "(°C × 9⁄5) + 32"
                        )
                    }

                    Divider()

                    // Reference temperatures
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Reference Temperatures")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.secondary)
                            .textCase(.uppercase)
                            .tracking(1.2)

                        ForEach(references, id: \.label) { ref in
                            HStack {
                                Text(ref.label)
                                    .font(.system(size: 15))
                                    .foregroundColor(.primary)
                                Spacer()
                                Text("\(ref.fahrenheit, specifier: "%.1f")°F")
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                                    .foregroundColor(.secondary)
                                Text("·")
                                    .foregroundColor(.secondary.opacity(0.4))
                                Text("\(ref.celsius, specifier: "%.2f")°C")
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                                    .foregroundColor(Color.accentColor)
                            }
                            .padding(.vertical, 6)
                            .padding(.horizontal, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.primary.opacity(0.04))
                            )
                        }
                    }

                    Spacer(minLength: 40)
                }
                .padding(28)
            }
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .shadow(color: .black.opacity(0.2), radius: 30, x: 0, y: -8)
            .padding(.top, 60)

            // Close Button
            Button {
                withAnimation { isPresented = false }
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(.secondary)
                    .symbolRenderingMode(.hierarchical)
            }
            .padding(.top, 72)
            .padding(.trailing, 24)
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

// MARK: - Formula Row
struct FormulaRow: View {
    let label: String
    let formula: String

    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(Color.accentColor)
                .frame(width: 70, alignment: .leading)
            Text(formula)
                .font(.system(size: 15, design: .rounded))
                .foregroundColor(.primary)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 14)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.accentColor.opacity(0.06))
        )
    }
}

#Preview {
    AboutView(isPresented: .constant(true))
}
