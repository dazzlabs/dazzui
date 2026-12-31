#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension IconButton: View {
  public var body: some View {
    let context = ComposeRenderContext.current
    let enabled = context.isEnabled
    let resolved = resolveStyle(context: context, enabled: enabled)

    let button = SwiftCompose.IconButton(
      variant: resolved.variant,
      enabled: enabled,
      onClick: action,
      modifier: resolved.modifier
    ) {
      composeVectorIcon(
        resolvedGlyph(pack: context.iconPack),
        size: iconSize,
        tone: nil,
        description: accessibilityLabel,
        context: context,
        tint: resolved.iconTint
      )
    }

    if let badgeText = Self.formattedBadgeCount(badgeCount) {
      let badgeColors = context.solidToneColors(for: badgeTone)
      SwiftCompose.Box(contentAlignment: .topEnd) {
        button
        SwiftCompose.Badge(
          text: badgeText,
          containerColor: badgeColors.container,
          contentColor: badgeColors.content
        )
      }
    } else {
      button
    }
  }

  private func resolveStyle(
    context: ComposeRenderContext,
    enabled: Bool
  ) -> (variant: SwiftCompose.IconButtonVariant, modifier: ComposeModifier, iconTint: UInt32?) {
    let activeVariant = effectiveVariant
    let resolvedTone = effectiveTone
    let (composeVariant, backgroundColor, iconTint): (SwiftCompose.IconButtonVariant, UInt32?, UInt32?) = {
      switch activeVariant {
      case .circular:
        if resolvedTone == .neutral {
          return (.outlined, nil, enabled ? context.surfaces.onSurface : nil)
        }
        if resolvedTone == .accent {
          return (.filled, nil, enabled ? context.scheme.onPrimary : nil)
        }
        let solid = context.solidToneColors(for: resolvedTone)
        return (.filled, enabled ? solid.container : nil, enabled ? solid.content : nil)
      case .tinted:
        if resolvedTone == .accent {
          return (.tonal, nil, enabled ? context.surfaces.onSecondaryContainer : nil)
        }
        let tinted = context.tintedColors(for: resolvedTone)
        return (.tonal, enabled ? tinted.container : nil, enabled ? tinted.content : nil)
      case .borderless:
        let tint: UInt32? = enabled
          ? (resolvedTone == .neutral ? context.surfaces.onSurface : context.toneColor(resolvedTone))
          : nil
        return (.standard, nil, tint)
      }
    }()

    var modifier = ComposeModifier.empty.width(size).height(size)
    if let backgroundColor {
      modifier = modifier.clipRounded(size / 2).background(backgroundColor)
    }
    return (composeVariant, modifier, iconTint)
  }
}
#endif
