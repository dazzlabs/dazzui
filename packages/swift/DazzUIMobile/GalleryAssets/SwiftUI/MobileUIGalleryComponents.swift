import SwiftUI

struct GalleryIconBadge<Icon: View>: View {
    let icon: Icon
    let tint: Color
    var size: CGFloat = 30

    var body: some View {
        icon
            .font(.system(size: size * 0.48, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(
                tint.gradient,
                in: RoundedRectangle(cornerRadius: size * 0.27, style: .continuous)
            )
    }
}

extension GalleryIconBadge where Icon == Image {
    init(systemName: String, tint: Color, size: CGFloat = 30) {
        self.init(icon: Image(systemName: systemName), tint: tint, size: size)
    }
}

struct GalleryPillBadge: View {
    let title: String
    var systemImage: String?
    let tint: Color

    var body: some View {
        HStack(spacing: 4) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.caption2.weight(.semibold))
            }
            Text(title)
                .font(.caption.weight(.semibold))
        }
        .foregroundStyle(tint)
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        #if os(Android)
        .glassEffect(.regular.tint(tint.opacity(0.14)), in: Capsule())
        #else
        .background(tint.opacity(0.14), in: Capsule())
        #endif
    }
}

struct GallerySurfaceColors {
    let colorScheme: ColorScheme

    var groupedBackdrop: Color {
        colorScheme == .dark ? Color(white: 0.04) : Color(red: 0.949, green: 0.949, blue: 0.969)
    }

    var cardBackground: Color {
        colorScheme == .dark ? Color(white: 0.11) : Color.white
    }

    var elevatedBackground: Color {
        colorScheme == .dark ? Color(white: 0.16) : Color(red: 0.965, green: 0.967, blue: 0.98)
    }

    var hairlineBorder: Color {
        colorScheme == .dark ? Color.white.opacity(0.12) : Color.black.opacity(0.06)
    }

    var codeBackground: Color {
        colorScheme == .dark ? Color(red: 0.07, green: 0.08, blue: 0.10) : Color(red: 0.955, green: 0.96, blue: 0.975)
    }
}
