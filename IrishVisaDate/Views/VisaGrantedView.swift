import SwiftUI

struct VisaGrantedView: View {
    var onBack: () -> Void
    var onVisaValidity: () -> Void

    @State private var phase: Double = 0

    var body: some View {
        ZStack {
            Color(red: 0.106, green: 0.369, blue: 0.125).ignoresSafeArea()
            ConfettiView(phase: phase)
            VStack(spacing: 20) {
                Text("🇮🇪").font(.system(size: 72))
                Text("Congratulations!").font(.largeTitle).fontWeight(.black).foregroundColor(.white)
                Text("Safe travels to Ireland").font(.title3).foregroundColor(Color(red: 0.65, green: 0.86, blue: 0.66))
                Text("Tip: Check your visa sticker carefully before travelling — verify name, passport number, validity dates, and number of entries.")
                    .font(.subheadline).foregroundColor(Color(red: 0.78, green: 0.93, blue: 0.78))
                    .multilineTextAlignment(.center).padding(.horizontal, 24)
                Spacer().frame(height: 12)
                Button(action: onVisaValidity) {
                    Label("Calculate visa validity", systemImage: "calendar.badge.checkmark")
                        .fontWeight(.bold).foregroundColor(.white).frame(maxWidth: 260).padding()
                        .background(Color(red: 0.086, green: 0.396, blue: 0.753)).clipShape(RoundedRectangle(cornerRadius: 14))
                }
                Button(action: onBack) {
                    Text("Back").fontWeight(.semibold).foregroundColor(.white).frame(maxWidth: 260).padding()
                        .background(Color.irishGreen).clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
            .padding(32)
        }
        .onAppear { withAnimation(.linear(duration: 3).repeatForever(autoreverses: false)) { phase = 1 } }
    }
}

struct ConfettiView: View {
    let phase: Double
    private let particles: [(x: CGFloat, speed: CGFloat, size: CGFloat, color: Color, offset: CGFloat)] = (0..<80).map { _ in
        let colors: [Color] = [.irishGreenLight, Color(red:0.086,green:0.396,blue:0.753), .irishOrange, Color(red:0.678,green:0.106,blue:0.341)]
        return (CGFloat.random(in: 0...1), CGFloat.random(in: 0.15...0.5),
                CGFloat.random(in: 5...14), colors.randomElement()!, CGFloat.random(in: 0...1))
    }

    var body: some View {
        GeometryReader { geo in
            ForEach(0..<particles.count, id: \.self) { i in
                let p = particles[i]
                let y = ((phase * Double(p.speed) * 3 + Double(p.offset)) .truncatingRemainder(dividingBy: 1)) * Double(geo.size.height)
                let x = Double(p.x) * Double(geo.size.width) + sin(phase * 6 + Double(p.offset) * .pi * 2) * 40
                Circle()
                    .fill(p.color)
                    .frame(width: p.size, height: p.size)
                    .position(x: x, y: y)
            }
        }
        .allowsHitTesting(false)
    }
}
