import SwiftUI

struct CardSelectionView: View {
    @EnvironmentObject var rewardsManager: RewardsManager
    @Environment(\.dismiss) var dismiss

    @State private var selectedCard: CardType?

    var body: some View {
        VStack(spacing: 24) {
            // Header
            HStack {
                Spacer()
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.tertiaryText)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)

            Text("Connect Your Card")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primaryText)

            Text("Choose your payment card type")
                .font(.subheadline)
                .foregroundColor(.secondaryText)

            // Card options
            VStack(spacing: 12) {
                ForEach(CardType.allCases) { cardType in
                    cardOptionRow(cardType)
                }
            }
            .padding(.horizontal, 20)

            Spacer()

            // Connect Button
            Button(action: connectCard) {
                Text("Connect Card")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(selectedCard != nil ? Color.brandPurple : Color.tertiaryText)
                    .cornerRadius(12)
                    .shadow(color: selectedCard != nil ? .brandPurple.opacity(0.25) : .clear,
                            radius: 8, x: 0, y: 4)
            }
            .disabled(selectedCard == nil)
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
        .background(Color.appBackground.ignoresSafeArea())
    }

    private func cardOptionRow(_ cardType: CardType) -> some View {
        Button(action: { selectedCard = cardType }) {
            HStack(spacing: 16) {
                Image(systemName: cardType.iconName)
                    .font(.title2)
                    .foregroundColor(cardType.brandColor)
                    .frame(width: 40)

                Text(cardType.displayName)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(.primaryText)

                Spacer()

                Image(systemName: selectedCard == cardType ? "circle.inset.filled" : "circle")
                    .foregroundColor(selectedCard == cardType ? .brandPurple : .tertiaryText)
                    .font(.title3)
            }
            .padding(20)
            .background(Color.cardBackground)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(selectedCard == cardType ? Color.brandPurple : Color.cardBorder, lineWidth: 1)
            )
        }
    }

    private func connectCard() {
        guard let card = selectedCard else { return }
        rewardsManager.connectCard(cardType: card)
        NotificationCenter.default.post(name: .syncOneSignalTags, object: nil)
        dismiss()
    }
}
