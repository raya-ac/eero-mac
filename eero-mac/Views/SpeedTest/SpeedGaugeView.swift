import SwiftUI

struct SpeedGaugeView: View {
    let value: Double
    let maxValue: Double
    let label: String
    let isRunning: Bool
    let color: Color

    @State private var animatedProgress: Double = 0
    @State private var pulseScale: CGFloat = 1.0
    @State private var pulseOpacity: Double = 0.6

    private let startAngle: Angle = .degrees(135)
    private let totalArc: Angle = .degrees(270)
    private let lineWidth: CGFloat = 14

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                // Background track.
                arcShape
                    .stroke(Color.gray.opacity(0.2), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))

                // Gradient-filled arc showing progress.
                arcShape
                    .trim(from: 0, to: animatedProgress)
                    .stroke(
                        AngularGradient(
                            gradient: Gradient(colors: [color, color.opacity(0.7), accentEnd]),
                            center: .center,
                            startAngle: startAngle,
                            endAngle: startAngle + totalArc
                        ),
                        style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                    )

                // Tick marks.
                ForEach(0..<6) { i in
                    tickMark(at: Double(i) / 5.0)
                }

                // Center content.
                VStack(spacing: 2) {
                    if isRunning {
                        Text("---")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundStyle(color)
                            .scaleEffect(pulseScale)
                            .opacity(pulseOpacity)
                    } else {
                        Text(formattedValue)
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundStyle(color)
                            .contentTransition(.numericText(value: value))
                    }

                    Text("Mbps")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 160, height: 160)
            .padding(.bottom, -16) // compensate for the open bottom of the arc

            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.primary)
        }
        .onChange(of: value) { _, newValue in
            withAnimation(.spring(duration: 1.0, bounce: 0.15)) {
                animatedProgress = clampedProgress(for: newValue)
            }
        }
        .onChange(of: isRunning) { _, running in
            if running {
                startPulse()
            } else {
                stopPulse()
            }
        }
        .onAppear {
            if isRunning {
                startPulse()
            } else {
                // Animate in on first appearance.
                withAnimation(.spring(duration: 1.0, bounce: 0.15).delay(0.15)) {
                    animatedProgress = clampedProgress(for: value)
                }
            }
        }
    }

    // MARK: - Subviews

    private var arcShape: some Shape {
        Arc(startAngle: startAngle, endAngle: startAngle + totalArc)
    }

    private func tickMark(at fraction: Double) -> some View {
        let angle = startAngle + totalArc * fraction
        return Rectangle()
            .fill(Color.primary.opacity(0.25))
            .frame(width: 1.5, height: 6)
            .offset(y: -68)
            .rotationEffect(angle)
    }

    // MARK: - Helpers

    private var accentEnd: Color {
        // Transition from the base color toward green at the end.
        color == .blue ? .cyan : color.opacity(0.9)
    }

    private var formattedValue: String {
        if value >= 100 {
            return String(format: "%.0f", value)
        } else if value >= 10 {
            return String(format: "%.1f", value)
        } else {
            return String(format: "%.2f", value)
        }
    }

    private func clampedProgress(for speed: Double) -> Double {
        guard maxValue > 0 else { return 0 }
        return min(max(speed / maxValue, 0), 1)
    }

    private func startPulse() {
        animatedProgress = 0.65
        withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
            pulseScale = 1.08
            pulseOpacity = 1.0
        }
        withAnimation(.easeInOut(duration: 1.3).repeatForever(autoreverses: true)) {
            animatedProgress = 0.85
        }
    }

    private func stopPulse() {
        withAnimation(.spring(duration: 0.4)) {
            pulseScale = 1.0
            pulseOpacity = 0.6
        }
        withAnimation(.spring(duration: 1.0, bounce: 0.15)) {
            animatedProgress = clampedProgress(for: value)
        }
    }
}

// MARK: - Arc Shape

private struct Arc: Shape {
    let startAngle: Angle
    let endAngle: Angle

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addArc(
            center: CGPoint(x: rect.midX, y: rect.midY),
            radius: min(rect.width, rect.height) / 2,
            startAngle: startAngle,
            endAngle: endAngle,
            clockwise: false
        )
        return path
    }
}

// MARK: - Preview

