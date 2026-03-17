import SwiftUI

struct RewardToggleCard: View {
    let icon: String
    let title: String
    let subtitle: String
    @Binding var isEnabled: Bool

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(isEnabled ? .brandPurple : .secondaryText)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primaryText)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondaryText)
            }

            Spacer()

            Toggle("", isOn: $isEnabled)
                .toggleStyle(SwitchToggleStyle(tint: .brandPurple))
                .scaleEffect(0.8)
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 20)
        .background(Color.cardBackground)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isEnabled ? Color.brandPurple.opacity(0.3) : Color.cardBorder, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 2)
        .animation(.easeInOut(duration: 0.2), value: isEnabled)
    }
}
