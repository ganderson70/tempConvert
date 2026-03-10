import SwiftUI

// MARK: - Conversion Direction
enum ConversionDirection: String, CaseIterable {
    case fahrenheitToCelsius = "°F  →  °C"
    case celsiusToFahrenheit = "°C  →  °F"

    var inputUnit: String {
        switch self {
        case .fahrenheitToCelsius: return "°F"
        case .celsiusToFahrenheit: return "°C"
        }
    }

    var outputUnit: String {
        switch self {
        case .fahrenheitToCelsius: return "°C"
        case .celsiusToFahrenheit: return "°F"
        }
    }

    func convert(_ value: Double) -> Double {
        switch self {
        case .fahrenheitToCelsius: return (value - 32) * 5 / 9
        case .celsiusToFahrenheit: return (value * 9 / 5) + 32
        }
    }
}

// MARK: - Content View
struct ContentView: View {
    @State private var inputText: String = ""
    @State private var direction: ConversionDirection = .fahrenheitToCelsius
    @State private var showAbout: Bool = false
    @State private var animateResult: Bool = false
    @FocusState private var isInputFocused: Bool

    private var inputValue: Double? {
        Double(inputText)
    }

    private var resultValue: Double? {
        guard let v = inputValue else { return nil }
        return direction.convert(v)
    }

    private var resultText: String {
        guard let r = resultValue else { return "—" }
        return String(format: "%.2f", r)
    }

    // Contextual label based on known reference points
    private var referenceLabel: String? {
        guard let f = inputValue else { return nil }
        let celsius = direction == .fahrenheitToCelsius
            ? direction.convert(f)
            : f * 9 / 5 + 32 // actually get celsius value
        let celsiusVal = direction == .fahrenheitToCelsius ? direction.convert(f) : f

        // Use celsius for comparisons
        let c = direction == .fahrenheitToCelsius ? direction.convert(f) : f

        switch c {
        case ..<(-40):   return "Extreme cold ❄️❄️"
        case -40 ..< -18: return "Dangerously cold ❄️"
        case -18 ..< 0:  return "Below freezing 🧊"
        case 0 ..< 10:   return "Freezing cold 🥶"
        case 10 ..< 20:  return "Cool weather 🧥"
        case 20 ..< 26:  return "Comfortable 😊"
        case 26 ..< 32:  return "Warm day ☀️"
        case 32 ..< 38:  return "Hot! 🌡️"
        case 38...:      return "Dangerously hot 🔥"
        default:         return nil
        }
    }

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color("BgTop"), Color("BgBottom")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // MARK: Header
                header

                Spacer(minLength: 20)

                // MARK: Thermometer Visual
                ThermometerView(
                    celsius: direction == .fahrenheitToCelsius
                        ? resultValue
                        : inputValue
                )
                .frame(width: 60, height: 220)
                .padding(.bottom, 24)

                // MARK: Direction Picker
                Picker("Direction", selection: $direction) {
                    ForEach(ConversionDirection.allCases, id: \.self) { d in
                        Text(d.rawValue).tag(d)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 32)
                .onChange(of: direction) { _ in
                    triggerResultAnimation()
                }

                Spacer(minLength: 28)

                // MARK: Input Card
                inputCard

                Spacer(minLength: 20)

                // MARK: Result Card
                resultCard

                Spacer()
            }

            // MARK: About Overlay
            if showAbout {
                AboutView(isPresented: $showAbout)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: showAbout)
        .onTapGesture {
            isInputFocused = false
        }
    }

    // MARK: – Header
    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("tempConvert")
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundColor(.primary)
                Text("Temperature Converter")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.secondary)
            }
            Spacer()
            Button {
                withAnimation { showAbout.toggle() }
            } label: {
                Image(systemName: "info.circle.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 28)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }

    // MARK: – Input Card
    private var inputCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Enter Temperature")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.secondary)
                .textCase(.uppercase)
                .tracking(1.2)

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                TextField("0", text: $inputText)
                    .keyboardType(.numbersAndPunctuation)
                    .font(.system(size: 52, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                    .focused($isInputFocused)
                    .onChange(of: inputText) { newVal in
                        // Allow only valid numeric input including negative
                        let filtered = newVal.filter { "0123456789.-".contains($0) }
                        // Allow at most one '-' at start and one '.'
                        var cleaned = filtered
                        if cleaned.filter({ $0 == "." }).count > 1 {
                            cleaned = String(cleaned.dropLast())
                        }
                        if cleaned.filter({ $0 == "-" }).count > 1 {
                            cleaned = String(cleaned.dropLast())
                        }
                        if cleaned.hasPrefix("-") == false && cleaned.contains("-") {
                            cleaned = cleaned.replacingOccurrences(of: "-", with: "")
                        }
                        if inputText != cleaned { inputText = cleaned }
                        triggerResultAnimation()
                    }
                    .submitLabel(.done)
                    .onSubmit { isInputFocused = false }

                Text(direction.inputUnit)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(Color.accentColor)
                    .padding(.bottom, 4)
            }

            // Negative button
            Button {
                if inputText.hasPrefix("-") {
                    inputText = String(inputText.dropFirst())
                } else if !inputText.isEmpty {
                    inputText = "-" + inputText
                }
                triggerResultAnimation()
            } label: {
                Label("Toggle Negative", systemImage: "plusminus")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(.regularMaterial)
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
        )
        .padding(.horizontal, 24)
    }

    // MARK: – Result Card
    private var resultCard: some View {
        VStack(spacing: 6) {
            Text("Result")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.secondary)
                .textCase(.uppercase)
                .tracking(1.2)

            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(resultText)
                    .font(.system(size: 64, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.accentColor, Color.accentColor.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .scaleEffect(animateResult ? 1.06 : 1.0)
                    .animation(.spring(response: 0.2, dampingFraction: 0.5), value: animateResult)

                if resultValue != nil {
                    Text(direction.outputUnit)
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundColor(.secondary)
                        .padding(.bottom, 6)
                }
            }

            if let label = referenceLabel {
                Text(label)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)
                    .transition(.opacity.combined(with: .scale))
                    .animation(.easeInOut(duration: 0.25), value: label)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(.regularMaterial)
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
        )
        .padding(.horizontal, 24)
    }

    private func triggerResultAnimation() {
        animateResult = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            animateResult = false
        }
    }
}

// MARK: - Thermometer View
struct ThermometerView: View {
    var celsius: Double?

    private var fillFraction: Double {
        guard let c = celsius else { return 0.3 }
        // Map -40°C to 100°C → 0...1
        return max(0, min(1, (c + 40) / 140))
    }

    private var bulbColor: Color {
        guard let c = celsius else { return .orange }
        switch c {
        case ..<0:   return Color(red: 0.3, green: 0.6, blue: 1.0)
        case 0..<25: return Color(red: 0.3, green: 0.85, blue: 0.5)
        case 25..<35: return .orange
        default:     return Color(red: 1.0, green: 0.3, blue: 0.2)
        }
    }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let tubeW: CGFloat = w * 0.28
            let bulbR: CGFloat = w * 0.45
            let tubeH = h - bulbR * 1.8
            let tubeX = (w - tubeW) / 2

            ZStack(alignment: .bottom) {
                // Tube background
                RoundedRectangle(cornerRadius: tubeW / 2)
                    .fill(Color.primary.opacity(0.08))
                    .frame(width: tubeW, height: tubeH)
                    .offset(y: -bulbR * 0.9)

                // Tube fill (animated)
                RoundedRectangle(cornerRadius: tubeW / 2)
                    .fill(bulbColor)
                    .frame(width: tubeW * 0.55, height: max(4, tubeH * fillFraction))
                    .offset(y: -bulbR * 0.9)
                    .animation(.spring(response: 0.5), value: fillFraction)

                // Bulb
                Circle()
                    .fill(bulbColor)
                    .frame(width: bulbR * 2, height: bulbR * 2)
                    .shadow(color: bulbColor.opacity(0.5), radius: 8)
                    .animation(.spring(response: 0.5), value: bulbColor)

                // Tube outline
                RoundedRectangle(cornerRadius: tubeW / 2)
                    .stroke(Color.primary.opacity(0.15), lineWidth: 1.5)
                    .frame(width: tubeW, height: tubeH)
                    .offset(y: -bulbR * 0.9)

                // Tick marks
                VStack(spacing: 0) {
                    ForEach(0..<6) { i in
                        Spacer()
                        Rectangle()
                            .fill(Color.primary.opacity(0.2))
                            .frame(width: i % 2 == 0 ? tubeW * 1.5 : tubeW * 1.1, height: 1)
                    }
                }
                .frame(width: tubeW * 1.5, height: tubeH * 0.85)
                .offset(y: -bulbR * 0.9)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        }
    }
}

// MARK: - Preview
#Preview {
    ContentView()
}
