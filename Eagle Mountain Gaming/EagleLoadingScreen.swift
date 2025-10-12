import SwiftUI

// MARK: - Протоколы для улучшения расширяемости

protocol ProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol BackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Расширенная структура загрузки

struct EagleLoadingOverlay: View, ProgressDisplayable {
    let progress: Double
    @State private var pulse = false
    @State private var spin = false
    var progressPercentage: Int { Int(progress * 100) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Dynamic gradient background
                EagleBackground()

                VStack {
                    Spacer()
                    // Rotating neon ring accent
                    ZStack {
                        let minSide = min(geo.size.width, geo.size.height)
                        let isLandscape = geo.size.width > geo.size.height
                        Circle()
                            .fill(Color.white.opacity(0.03))
                            .frame(width: minSide * 0.52, height: minSide * 0.52)
                        Circle()
                            .stroke(
                                AngularGradient(
                                    gradient: Gradient(colors: [
                                        Color(hex: "#00D4FF"),
                                        Color(hex: "#5B73FF"),
                                        Color(hex: "#9D50BB"),
                                        Color(hex: "#FF006E"),
                                        Color(hex: "#00D4FF"),
                                    ]),
                                    center: .center
                                ), lineWidth: 8
                            )
                            .frame(width: minSide * 0.44, height: minSide * 0.44)
                            .rotationEffect(.degrees(spin ? 360 : 0))
                            .animation(.linear(duration: 6).repeatForever(autoreverses: false), value: spin)
                            .shadow(color: Color(hex: "#00D4FF").opacity(0.35), radius: 20)
                        Circle()
                            .fill(
                                RadialGradient(
                                    gradient: Gradient(colors: [
                                        Color.white.opacity(0.18),
                                        Color.white.opacity(0.03),
                                        .clear,
                                    ]),
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: minSide * 0.25
                                )
                            )
                            .frame(width: minSide * 0.32, height: minSide * 0.32)
                            .scaleEffect(pulse ? 1.06 : 0.9)
                            .animation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true), value: pulse)
                    }
                    .onAppear {
                        pulse = true
                        spin = true
                    }
                    .padding(.bottom, (geo.size.width > geo.size.height) ? 8 : 28)

                    // Copy + Progress
                    VStack(spacing: 16) {
                        // Gradient title
                        Text("Preparing the Eagle...")
                            .font(.system(size: (geo.size.width > geo.size.height) ? 22 : 28, weight: .semibold))
                            .foregroundStyle(LinearGradient(
                                colors: [Color(hex: "#EAF6FF"), Color(hex: "#A5B4FC")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                            .shadow(color: .black.opacity(0.35), radius: 6, y: 2)

                        Text("Sharpening claws • Fueling thrusters • Calibrating sensors")
                            .font(.system(size: (geo.size.width > geo.size.height) ? 13 : 14, weight: .regular))
                            .foregroundColor(.white.opacity(0.85))
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.8)
                            .padding(.horizontal, 16)

                        VStack(spacing: 10) {
                            EagleProgressBar(value: progress)
                                .frame(
                                    width: min(
                                        geo.size.width * ((geo.size.width > geo.size.height) ? 0.5 : 0.7),
                                        min(geo.size.width, geo.size.height) * 0.8
                                    ),
                                    height: (geo.size.width > geo.size.height) ? 10 : 12
                                )
                            Text("Loading \(progressPercentage)%")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white.opacity(0.9))
                        }
                    }
                    .padding((geo.size.width > geo.size.height) ? 14 : 18)
                    .background(.ultraThinMaterial)
                    .cornerRadius(16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(LinearGradient(
                                colors: [
                                    Color.white.opacity(0.25),
                                    Color.white.opacity(0.05),
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ), lineWidth: 1)
                    )
                    .padding(.bottom, (geo.size.width > geo.size.height) ? 12 : geo.size.height * 0.12)
                    Spacer()
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
        }
    }
}

// MARK: - Фоновые представления

struct EagleBackground: View, BackgroundProviding {
    @State private var animate = false

    func makeBackground() -> some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#050509"), Color(hex: "#0E1025"), Color(hex: "#141738")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Moving light beams
            GeometryReader { proxy in
                let w = proxy.size.width
                let h = proxy.size.height
                ForEach(0..<3, id: \.self) { idx in
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.0),
                                    Color(hex: "#6EE7F9").opacity(0.18),
                                    Color.white.opacity(0.0),
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(160, w * 0.18), height: h * 1.4)
                        .rotationEffect(.degrees(Double(idx) * 18))
                        .offset(x: animate ? w : -w)
                        .blendMode(.screen)
                        .animation(
                            .linear(duration: 6 + Double(idx) * 1.2)
                                .repeatForever(autoreverses: false)
                                .delay(Double(idx) * 0.6),
                            value: animate
                        )
                }
            }

            // Subtle star field
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                Canvas { context, size in
                    for i in 0..<60 {
                        let x = CGFloat.random(in: 0...w)
                        let y = CGFloat.random(in: 0...h)
                        let radius = CGFloat.random(in: 0.3...1.4)
                        var star = Path()
                        star.addEllipse(in: CGRect(x: x, y: y, width: radius, height: radius))
                        context.fill(star, with: .color(Color.white.opacity(0.25)))
                    }
                }
                .allowsHitTesting(false)
            }
        }
    }

    var body: some View {
        makeBackground()
            .onAppear { animate = true }
    }
}

// MARK: - Индикатор прогресса с анимацией

struct EagleProgressBar: View {
    let value: Double
    @State private var shimmerOffset: CGFloat = -1.0
    @State private var pulseScale: CGFloat = 1.0
    @State private var particles: [ProgressParticle] = []

    var body: some View {
        GeometryReader { geometry in
            progressContainer(in: geometry)
                .onAppear {
                    startShimmerAnimation()
                    startPulseAnimation()
                    generateParticles(width: geometry.size.width)
                }
        }
    }

    private func progressContainer(in geometry: GeometryProxy) -> some View {
        ZStack(alignment: .leading) {
            backgroundTrack(height: geometry.size.height)
            progressTrack(in: geometry)
            particleOverlay(in: geometry)
        }
    }

    private func backgroundTrack(height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: height / 2)
            .fill(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(hex: "#0A0A0A"), Color(hex: "#1A1A2E"), Color(hex: "#16213E"),
                    ]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: height)
            .overlay(
                RoundedRectangle(cornerRadius: height / 2)
                    .stroke(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(hex: "#00D4FF").opacity(0.3),
                                Color(hex: "#7B68EE").opacity(0.2),
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: 1.5
                    )
            )
            .shadow(color: Color.black.opacity(0.4), radius: 8, y: 4)
    }

    private func progressTrack(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width
        let height = geometry.size.height

        return ZStack {
            // Основной неоновый градиент
            RoundedRectangle(cornerRadius: height / 2)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "#00D4FF"), Color(hex: "#5B73FF"), Color(hex: "#9D50BB"),
                            Color(hex: "#FF006E"),
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: width, height: height)
                .scaleEffect(pulseScale)
                .shadow(color: Color(hex: "#00D4FF").opacity(0.6), radius: 12, y: 0)
                .shadow(color: Color(hex: "#5B73FF").opacity(0.4), radius: 20, y: 0)

            // Анимированный блеск
            RoundedRectangle(cornerRadius: height / 2)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.clear,
                            Color.white.opacity(0.8),
                            Color.clear,
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: width * 0.3, height: height)
                .offset(x: shimmerOffset * width)
                .clipped()
                .frame(width: width, height: height)

            // Внутреннее свечение
            RoundedRectangle(cornerRadius: height / 2)
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.4),
                            Color.clear,
                        ]),
                        center: .center,
                        startRadius: 0,
                        endRadius: height / 2
                    )
                )
                .frame(width: width, height: height * 0.6)
        }
        .animation(.easeInOut(duration: 0.3), value: value)
    }

    private func particleOverlay(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width

        return ZStack {
            ForEach(particles.indices, id: \.self) { index in
                if particles[index].x <= width {
                    Circle()
                        .fill(
                            RadialGradient(
                                gradient: Gradient(colors: [
                                    Color(hex: "#00D4FF").opacity(0.8),
                                    Color.clear,
                                ]),
                                center: .center,
                                startRadius: 0,
                                endRadius: 2
                            )
                        )
                        .frame(width: 4, height: 4)
                        .position(x: particles[index].x, y: particles[index].y)
                        .opacity(particles[index].opacity)
                }
            }
        }
    }

    private func startShimmerAnimation() {
        withAnimation(Animation.linear(duration: 2.0).repeatForever(autoreverses: false)) {
            shimmerOffset = 1.2
        }
    }

    private func startPulseAnimation() {
        withAnimation(Animation.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
            pulseScale = 1.05
        }
    }

    private func generateParticles(width: CGFloat) {
        particles = (0..<15).map { _ in
            ProgressParticle(
                x: CGFloat.random(in: 0...width),
                y: CGFloat.random(in: 2...8),
                opacity: Double.random(in: 0.3...0.9)
            )
        }
    }
}

private struct ProgressParticle {
    let x: CGFloat
    let y: CGFloat
    let opacity: Double
}

// MARK: - Превью

#Preview("Vertical") {
    EagleLoadingOverlay(progress: 0.2)
}

#Preview("Horizontal") {
    EagleLoadingOverlay(progress: 0.2)
        .previewInterfaceOrientation(.landscapeRight)
}
