import SwiftUI

@main struct CryptoWaveApp: App {
    var body: some Scene {
        WindowGroup {
            OfflineSignalResultsView()
                .preferredColorScheme(.dark)
                .tint(CWPalette.aqua)
        }
    }
}
enum CWPalette {
    static let ink = Color(red: 0.025, green: 0.043, blue: 0.075)
    static let aqua = Color(red: 0.34, green: 0.78, blue: 1)
}
struct WaveBrandIcon: View {
    let size: CGFloat
    var body: some View {
        Image("BrandMark").resizable().scaledToFit()
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: size * 0.22))
            .accessibilityHidden(true)
    }
}
