import SwiftUI

// MARK: - Barcode View

struct BarcodeView: View {
    let memberID: String

    var body: some View {
        HStack(spacing: 1) {
            ForEach(0..<60, id: \.self) { index in
                let seed = abs(memberID.hashValue &+ index)
                if seed % 3 != 0 {
                    Rectangle()
                        .fill(Color.black)
                        .frame(width: seed % 2 == 0 ? 2 : 1, height: 50)
                } else {
                    Rectangle()
                        .fill(Color.clear)
                        .frame(width: 1, height: 50)
                }
            }
        }
    }

    static func generateMemberID(from username: String) -> String {
        String(format: "%012d", abs(username.hashValue) % 1_000_000_000_000)
    }
}

// MARK: - Full Screen Barcode View

struct FullScreenBarcodeView: View {
    let memberID: String
    @Environment(\.dismiss) var dismiss

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            BarcodeView(memberID: memberID)
                .scaleEffect(x: 2.0, y: 2.5)

            Text(memberID)
                .font(.system(.title3, design: .monospaced))
                .foregroundColor(.primaryText)

            Text("Hold steady for scanner")
                .font(.subheadline)
                .foregroundColor(.secondaryText)

            Spacer()

            Button(action: { dismiss() }) {
                Text("Close")
                    .font(.headline)
                    .foregroundColor(.brandPurple)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.white)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.brandPurple, lineWidth: 1)
                    )
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white.ignoresSafeArea())
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }
}

// MARK: - RoundedCorner Shape

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}
