import SwiftUI

struct SourcePicker: View {
    @Binding var selection: MusicSource
    var onChange: ((MusicSource) -> Void)?

    var body: some View {
        HStack(spacing: 8) {
            ForEach(MusicSource.allCases) { source in
                Button {
                    selection = source
                    onChange?(source)
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: source.systemImage)
                            .font(.system(size: 13, weight: .semibold))
                        Text(source.displayName)
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundStyle(selection == source ? .white : AURALTheme.textSecondary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity)
                    .background(selection == source ? AURALTheme.accent : AURALTheme.elevatedSecondary)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Select \(source.displayName)")
                .accessibilityAddTraits(selection == source ? .isSelected : [])
            }
        }
        .padding(4)
        .background(AURALTheme.elevated)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
