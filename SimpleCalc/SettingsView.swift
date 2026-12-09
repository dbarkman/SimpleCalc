import SwiftUI
import AppKit

/// The icons a user can pick. Amber π is the bundle icon, so choosing it clears the override.
enum AppIconChoice: String, CaseIterable, Identifiable {
    case amber, mint, graphite, ink, violet, lcd

    static let storageKey = "appIcon"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .amber: "Amber π"
        case .mint: "Mint Root"
        case .graphite: "Graphite Keys"
        case .ink: "Ink Sigma"
        case .violet: "Violet Infinity"
        case .lcd: "LCD Integral"
        }
    }

    var shortTitle: String {
        switch self {
        case .amber: "Amber"
        case .mint: "Mint"
        case .graphite: "Graphite"
        case .ink: "Ink"
        case .violet: "Violet"
        case .lcd: "LCD"
        }
    }

    var assetName: String {
        switch self {
        case .amber: "Icon-amber-pi"
        case .mint: "Icon-mint-root"
        case .graphite: "Icon-graphite-keys"
        case .ink: "Icon-ink-sigma"
        case .violet: "Icon-violet-infinity"
        case .lcd: "Icon-lcd-integral"
        }
    }

    static var saved: AppIconChoice {
        UserDefaults.standard.string(forKey: storageKey).flatMap(AppIconChoice.init) ?? .amber
    }

    /// Sets the Dock icon for this run. The Finder icon stays the bundle icon.
    @MainActor
    func apply() {
        NSApp.applicationIconImage = self == .amber ? nil : NSImage(named: assetName)
    }
}

struct SettingsView: View {
    @AppStorage("decimalPlaces") private var decimalPlaces: Int = -1
    @AppStorage(AppIconChoice.storageKey) private var appIcon: AppIconChoice = .amber

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 6)

    var body: some View {
        Form {
            Section("Calculation") {
                Picker("Decimal places", selection: $decimalPlaces) {
                    Text("Unlimited").tag(-1)
                    ForEach(0...10, id: \.self) { n in
                        Text("\(n)").tag(n)
                    }
                }
                Text("When a result is rounded, the display shows ≈ before the number.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("App Icon") {
                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(AppIconChoice.allCases) { choice in
                        iconButton(choice)
                    }
                }
                Text("Changes the Dock icon while SimpleCalc is open.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .frame(width: 520)
        .fixedSize(horizontal: false, vertical: true)
        .onChange(of: appIcon) { _, new in new.apply() }
    }

    private func iconButton(_ choice: AppIconChoice) -> some View {
        let selected = appIcon == choice
        return Button {
            appIcon = choice
        } label: {
            VStack(spacing: 4) {
                Image(choice.assetName)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 60, height: 60)
                Text(choice.shortTitle)
                    .font(.caption)
                    .lineLimit(1)
            }
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(selected ? Color.accentColor.opacity(0.15) : .clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(selected ? Color.accentColor : .clear, lineWidth: 2)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(choice.title)
        .accessibilityLabel(choice.title)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

#Preview {
    SettingsView()
}
