// NemoLoop/Services/Toast/ToastView.swift
import SwiftUI

/// Paper-capsule toast: SF Symbol icon (semantic color by kind) + single-line
/// text. Styled in the app's floating-surface language (same recipe as the
/// menu-bar panel): RingPalette card stock, divider hairline, directional
/// cast — it replaced the earlier system-HUD black capsule, which matched
/// neither the ring's paper blades nor the settings window.
struct ToastView: View {
    let service: ToastService
    @Environment(\.colorScheme) private var scheme

    private var palette: RingPalette { RingPalette.palette(for: scheme) }

    var body: some View {
        ZStack {
            if service.visible, let toast = service.current {
                capsule(for: toast)
                    .transition(.opacity.combined(with: .offset(y: 6)))
            }
        }
        // The animation itself is driven by ToastService's withAnimation so
        // the fade duration stays a service-level (injectable) constant.
    }

    private func capsule(for toast: ToastService.Toast) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon(toast.kind))
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(iconColor(toast.kind))
                .symbolEffect(.bounce, value: toast)
            Text(toast.text)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.primary)
                .lineLimit(1)
        }
        .padding(.horizontal, 18)
        .frame(height: 44)
        .fixedSize()
        .background(Capsule().fill(palette.glassTint))
        .overlay(Capsule().strokeBorder(palette.dividerColor, lineWidth: 1))
        .shadow(color: palette.bladeCastColor, radius: 10, y: 5)
    }

    private func icon(_ kind: ToastKind) -> String {
        switch kind {
        case .success: "checkmark.circle.fill"
        case .error: "exclamationmark.triangle.fill"
        case .info: "info.circle.fill"
        }
    }

    private func iconColor(_ kind: ToastKind) -> Color {
        switch kind {
        case .success: .green
        // System red sits dark on the charcoal stock; lift it there only —
        // on the light paper stock system red reads fine.
        case .error: scheme == .dark ? Color(red: 1.0, green: 0.42, blue: 0.40) : .red
        case .info: .secondary
        }
    }
}
