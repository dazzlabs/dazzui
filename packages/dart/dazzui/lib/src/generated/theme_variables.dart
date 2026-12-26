import 'package:flutter/widgets.dart';

import '../foundation/color_descriptor.dart';
import '../foundation/font_face.dart';
import 'colors.dart';

/// Orthogonal theme variant carried alongside every theme family and
/// appearance (`data-theme-variant`).
enum ThemeVariant {
  /// Each family's authored surfaces, ink and borders.
  tinted,

  /// Neutral paper and crisp borders while preserving accents and geometry.
  minimal,
}

/// Design tokens generated from Terrazzo
/// DO NOT EDIT - This file is auto-generated
class ThemeVariables {
  const ThemeVariables({
    this.colorPrimary = Colors.ink,
    this.colorNeutral = Colors.neutral,
    this.colorInfo = Colors.sky,
    this.colorSuccess = Colors.green,
    this.colorWarning = Colors.amber,
    this.colorDanger = Colors.red,
    this.colorStatusSuccess = const Color(0xFF1F9D5E),
    this.colorStatusWarning = const Color(0xFFB96F12),
    this.colorCanvas = const Color(0xFFE9ECE5),
    this.colorSurface = const Color(0xFFFBFAF8),
    this.colorSurfaceMuted = const Color(0xFFFFFFFF),
    this.colorSurfaceSunken = const Color(0xFFE6E5E0),
    this.colorSurfaceSubtle = const Color(0x0F111C2E),
    this.colorSurfaceInset = const Color(0xFFF0F0EC),
    this.colorSurfaceRaised = const Color(0xFFFFFFFF),
    this.colorSurfaceOverlay = const Color(0xFFFBFAF8),
    this.colorSurfaceChrome = const Color(0xFFFFFFFF),
    this.colorSurfaceColumn = const Color(0xFFF6F6F3),
    this.colorContent = const Color(0xFF111C2E),
    this.colorContentSecondary = const Color(0xC7111C2E),
    this.colorContentNav = const Color(0xB3111C2E),
    this.colorContentMuted = const Color(0xA8111C2E),
    this.colorContentSubtle = const Color(0x9E111C2E),
    this.colorContentFaint = const Color(0x78111C2E),
    this.colorBorder = const Color(0x19111C2E),
    this.colorBorderStrong = const Color(0x20111C2E),
    this.colorBorderMuted = const Color(0x80111C2E),
    this.colorOnAccent = const Color(0xFFD6FF3F),
    this.colorSurfaceGrouped = const Color(0xFFFFFFFF),
    this.shadow2xs = const [
      BoxShadow(
        offset: Offset(0, 1),
        blurRadius: 2,
        spreadRadius: 0,
        color: Color(0x0A111C2E),
      ),
    ],
    this.shadowXs = const [
      BoxShadow(
        offset: Offset(0, 1),
        blurRadius: 2,
        spreadRadius: 0,
        color: Color(0x0F111C2E),
      ),
    ],
    this.shadowSm = const [
      BoxShadow(
        offset: Offset(0, 1),
        blurRadius: 3,
        spreadRadius: 0,
        color: Color(0x12111C2E),
      ),
    ],
    this.shadowMd = const [
      BoxShadow(
        offset: Offset(0, 4),
        blurRadius: 8,
        spreadRadius: 0,
        color: Color(0x12111C2E),
      ),
    ],
    this.shadowLg = const [
      BoxShadow(
        offset: Offset(0, 8),
        blurRadius: 16,
        spreadRadius: 0,
        color: Color(0x14111C2E),
      ),
    ],
    this.shadowXl = const [
      BoxShadow(
        offset: Offset(0, 14),
        blurRadius: 24,
        spreadRadius: 0,
        color: Color(0x17111C2E),
      ),
    ],
    this.shadow2xl = const [
      BoxShadow(
        offset: Offset(0, 20),
        blurRadius: 40,
        spreadRadius: 0,
        color: Color(0x21111C2E),
      ),
    ],
    this.focusWidth = 3,
    this.focusOffset = 0,
    this.focusGlowShade = 600,
    this.focusGlowAlpha = 0.14,
    this.focusRingShade = 700,
    this.focusRingAlpha = 0.55,
    this.frameWindowRadius = 16,
    this.frameWindowWidth = 840,
    this.framePopoverRadius = 14,
    this.frameTitlebarSize = 52,
    this.frameSidebarWidth = 172,
    this.frameSidebarIconWidth = 48,
    this.frameRailWidth = 150,
    this.frameAsideWidth = 214,
    this.frameNavGap = 3,
    this.motionReducedDuration = const Duration(microseconds: 10),
    this.motionDuration = const Duration(microseconds: 150000),
    this.motionEasing = const Cubic(0.4, 0, 0.2, 1),
    this.motionLoopEasing = const Cubic(0.42, 0, 0.58, 1),
    this.radiusNone = 0,
    this.radiusTiny = 7,
    this.radiusSmall = 9999,
    this.radiusMedium = 9999,
    this.radiusLarge = 12,
    this.radiusBig = 14,
    this.radiusFull = 9999,
    this.spacingPx = 1,
    this.spacing0 = 0,
    this.spacing05 = 2,
    this.spacing1 = 4,
    this.spacing15 = 6,
    this.spacing2 = 8,
    this.spacing25 = 10,
    this.spacing3 = 12,
    this.spacing35 = 14,
    this.spacing4 = 16,
    this.spacing5 = 20,
    this.spacing6 = 24,
    this.spacing7 = 28,
    this.spacing8 = 32,
    this.spacing9 = 36,
    this.spacing10 = 40,
    this.spacing11 = 44,
    this.spacing12 = 48,
    this.spacing14 = 56,
    this.spacing16 = 64,
    this.spacing20 = 80,
    this.strokeHairline = 1,
    this.strokeControl = 1.5,
    this.headlineSmallFontSize = 20,
    this.headlineSmallLineHeight = 26,
    this.headlineMediumFontSize = 24,
    this.headlineMediumLineHeight = 30,
    this.headlineLargeFontSize = 28,
    this.headlineLargeLineHeight = 34,
    this.titleSmallFontSize = 13,
    this.titleSmallLineHeight = 20,
    this.titleMediumFontSize = 15,
    this.titleMediumLineHeight = 22,
    this.titleLargeFontSize = 17,
    this.titleLargeLineHeight = 22,
    this.bodySmallFontSize = 12,
    this.bodySmallLineHeight = 18,
    this.bodyMediumFontSize = 13,
    this.bodyMediumLineHeight = 20,
    this.bodyLargeFontSize = 15,
    this.bodyLargeLineHeight = 22,
    this.labelTinyFontSize = 11,
    this.labelTinyLineHeight = 11,
    this.labelSmallFontSize = 12,
    this.labelSmallLineHeight = 12,
    this.labelMediumFontSize = 13,
    this.labelMediumLineHeight = 13,
    this.labelLargeFontSize = 15,
    this.labelLargeLineHeight = 15,
    this.captionSmallFontSize = 11,
    this.captionSmallLineHeight = 14,
    this.captionMediumFontSize = 12,
    this.captionMediumLineHeight = 18,
    this.captionLargeFontSize = 13,
    this.captionLargeLineHeight = 20,
    this.washSurface = 0.06,
    this.washEdge = 0.2,
    this.controlColorRecessedBorder = const ColorDescriptor(
      normalColor: Colors.transparent,
      hoveredColor: Colors.transparent,
      pressedColor: Colors.transparent,
      disabledColor: Colors.transparent,
    ),
    this.controlColorFilledSurfaceNormalShade = 600,
    this.controlColorFilledSurfaceHoveredShade = 700,
    this.controlColorFilledSurfacePressedShade = 700,
    this.controlColorFilledBorder = const ColorDescriptor(
      normalColor: Colors.transparent,
      hoveredColor: Colors.transparent,
      pressedColor: Colors.transparent,
      disabledColor: Colors.transparent,
    ),
    this.controlColorTintedContentNormalShade = 700,
    this.controlColorTintedContentHoveredShade = 800,
    this.controlColorTintedContentPressedShade = 800,
    this.controlColorTintedBorder = const ColorDescriptor(
      normalColor: Colors.transparent,
      hoveredColor: Colors.transparent,
      pressedColor: Colors.transparent,
      disabledColor: Colors.transparent,
    ),
    this.controlColorOutlinedContentNormalShade = 700,
    this.controlColorOutlinedContentHoveredShade = 800,
    this.controlColorOutlinedContentPressedShade = 800,
    this.controlColorOutlinedBorder = const ColorDescriptor(
      normalShade: 600,
      normalOpacity: 1.0,
      hoveredShade: 700,
      hoveredOpacity: 1.0,
      pressedShade: 700,
      pressedOpacity: 0.9,
      disabledColor: Colors.transparent,
    ),
    this.controlColorPlainSurface = const ColorDescriptor(
      normalColor: Colors.transparent,
      hoveredShade: 600,
      hoveredOpacity: 0.08,
      pressedShade: 600,
      pressedOpacity: 0.12,
      disabledColor: Colors.transparent,
    ),
    this.controlColorPlainContentNormalShade = 700,
    this.controlColorPlainContentHoveredShade = 800,
    this.controlColorPlainContentPressedShade = 800,
    this.controlColorPlainBorder = const ColorDescriptor(
      normalColor: Colors.transparent,
      hoveredColor: Colors.transparent,
      pressedColor: Colors.transparent,
      disabledColor: Colors.transparent,
    ),
    this.controlPressedAlpha = 0.9,
    this.controlContainerRadius = 14,
    this.controlSmallSize = 24,
    this.controlMediumPaddingInline = 10,
    this.controlMediumSize = 28,
    this.controlLargeSize = 32,
    this.avatarRadius = 7,
    this.calendarCellGap = 2,
    this.checkboxRadius = 5,
    this.codeBlockCopyFeedbackDuration = const Duration(microseconds: 1600000),
    this.dateRangePickerSideWidth = 192,
    this.dateRangePickerTriggerMinWidth = 256,
    this.dateRangePickerTimeMinWidth = 80,
    this.dateRangePickerKeyTracking = 0.06,
    this.dialogTransitionScale = 0.97,
    this.dialogWidth = 440,
    this.dialogScrimAlpha = 0.25,
    this.dialogDangerBorderAlpha = 0.34,
    this.drawerSize = 352,
    this.spinnerDuration = const Duration(microseconds: 1000000),
    this.spinnerReducedDuration = const Duration(microseconds: 2400000),
    this.spinnerTrackAlpha = 0.25,
    this.spinnerOnAccentTrackAlpha = 0.35,
    this.menuTypeaheadResetDuration = const Duration(microseconds: 500000),
    this.menuMinWidth = 176,
    this.menuItemPadding = 7,
    this.preferencesWidth = 480,
    this.previewCardOpenDelay = const Duration(microseconds: 600000),
    this.previewCardCloseDelay = const Duration(microseconds: 300000),
    this.previewCardWidth = 320,
    this.progressSweepDuration = const Duration(microseconds: 1200000),
    this.progressReducedSweepDuration = const Duration(microseconds: 3000000),
    this.progressSweepWidth = 0.4,
    this.progressGradientFrom = const Color(0xFF111C2E),
    this.progressGradientTo = const Color(0xFFD6FF3F),
    this.searchFieldInputWidth = 136,
    this.segmentedControlInset = 3,
    this.shortcutRecorderWidth = 132,
    this.shortcutRecorderRejectDuration = const Duration(microseconds: 360000),
    this.skeletonSweepDuration = const Duration(microseconds: 1600000),
    this.skeletonLastLineWidth = 0.6,
    this.sliderMediumTrack = 6,
    this.sliderMediumThumb = 16,
    this.sliderThumbInk = 0,
    this.sliderThumbLift = 1,
    this.sliderThumbEdgeWidth = 1,
    this.sliderThumbHotScale = 1,
    this.splitterKeyStep = 1,
    this.splitterKeyCoarseStep = 10,
    this.stepListDoneAlpha = 0.14,
    this.stepListIdleOpacity = 0.8,
    this.switchMediumWidth = 32,
    this.switchMediumHeight = 18,
    this.switchMediumThumb = 14,
    this.tabsPulseDuration = const Duration(microseconds: 1400000),
    this.tabsPulseOpacity = 0.35,
    this.badgeLineHeight = 1.4,
    this.calloutTitleLeading = 1.4,
    this.calloutDescriptionLeading = 1.5,
    this.textFieldMultilineLeading = 1.6,
    this.optionCardDescriptionLeading = 1.5,
    this.formFieldHintLeading = 1.6,
    this.preferencesDescriptionLeading = 1.7,
    this.readingLeading = 1.6,
    this.readingIdeographs = 40,
    this.readingZeros = 65,
    this.toastMessageLineHeight = 1.4,
    this.toastNoticeDuration = const Duration(microseconds: 5000000),
    this.toastActionDuration = const Duration(microseconds: 8000000),
    this.toastTransitionDuration = const Duration(microseconds: 260000),
    this.toastTransitionX1 = 0.21,
    this.toastTransitionY1 = 0.9,
    this.toastTransitionX2 = 0.35,
    this.toastTransitionY2 = 1.05,
    this.toastTransitionScale = 0.98,
    this.toastMaxWidth = 420,
    this.tooltipOpenDelay = const Duration(microseconds: 600000),
    this.tooltipCloseDelay = const Duration(microseconds: 0),
    this.treeTypeaheadWindow = const Duration(microseconds: 600000),
    this.tintProfile = 1,
    this.fontCode = const FontFace(family: 'SF Mono', fallback: ['Menlo']),
    this.fontDisplay = const FontFace(
      fallback: ['SF Pro Display', 'PingFang SC', 'Noto Sans CJK SC'],
    ),
    this.fontUi = const FontFace(
      fallback: ['SF Pro Text', 'PingFang SC', 'Noto Sans CJK SC'],
    ),
  });

  // #region Global

  // Color
  final ColorSwatch<int> colorPrimary;
  final ColorSwatch<int> colorNeutral;
  final ColorSwatch<int> colorInfo;
  final ColorSwatch<int> colorSuccess;
  final ColorSwatch<int> colorWarning;
  final ColorSwatch<int> colorDanger;
  final Color colorStatusSuccess;
  final Color colorStatusWarning;
  final Color colorCanvas;
  final Color colorSurface;
  final Color colorSurfaceMuted;
  final Color colorSurfaceSunken;
  final Color colorSurfaceSubtle;
  final Color colorSurfaceInset;
  final Color colorSurfaceRaised;
  final Color colorSurfaceOverlay;
  final Color colorSurfaceChrome;
  final Color colorSurfaceColumn;
  final Color colorContent;
  final Color colorContentSecondary;
  final Color colorContentNav;
  final Color colorContentMuted;
  final Color colorContentSubtle;
  final Color colorContentFaint;
  final Color colorBorder;
  final Color colorBorderStrong;
  final Color colorBorderMuted;
  final Color colorOnAccent;
  final Color colorSurfaceGrouped;

  // Control

  // Effect
  final List<BoxShadow> shadow2xs;
  final List<BoxShadow> shadowXs;
  final List<BoxShadow> shadowSm;
  final List<BoxShadow> shadowMd;
  final List<BoxShadow> shadowLg;
  final List<BoxShadow> shadowXl;
  final List<BoxShadow> shadow2xl;

  // Focus
  final double focusWidth;
  final double focusOffset;
  final int focusGlowShade;
  final double focusGlowAlpha;
  final int focusRingShade;
  final double focusRingAlpha;

  // Frame
  final double frameWindowRadius;
  final double frameWindowWidth;
  final double framePopoverRadius;
  final double frameTitlebarSize;
  final double frameSidebarWidth;
  final double frameSidebarIconWidth;
  final double frameRailWidth;
  final double frameAsideWidth;
  final double frameNavGap;

  // Icon
  double get iconSmall => spacing3;
  double get iconMedium => spacing4;
  double get iconLarge => spacing5;

  // Motion
  /// Finish decorative motion once under the reduced-motion clamp.
  final Duration motionReducedDuration;
  final Duration motionDuration;
  final Cubic motionEasing;

  /// CSS ease-in-out for the loading sweeps.
  final Cubic motionLoopEasing;

  // Radius
  final double radiusNone;
  final double radiusTiny;
  final double radiusSmall;
  final double radiusMedium;
  final double radiusLarge;
  final double radiusBig;
  final double radiusFull;

  // Spacing
  final double spacingPx;
  final double spacing0;
  final double spacing05;
  final double spacing1;
  final double spacing15;
  final double spacing2;
  final double spacing25;
  final double spacing3;
  final double spacing35;
  final double spacing4;
  final double spacing5;
  final double spacing6;
  final double spacing7;
  final double spacing8;
  final double spacing9;
  final double spacing10;
  final double spacing11;
  final double spacing12;
  final double spacing14;
  final double spacing16;
  final double spacing20;

  // Stroke
  final double strokeHairline;
  final double strokeControl;

  // Typography
  /// The size `headlineSmall` is set at; a theme re-points it.
  final double headlineSmallFontSize;

  /// The line height `headlineSmall` is set at; a theme re-points it.
  final double headlineSmallLineHeight;
  TextStyle get headlineSmall => TextStyle(
    fontFamily: fontDisplay.resolvedFamily,
    fontFamilyFallback: fontDisplay.fallback,
    fontSize: headlineSmallFontSize,
    fontWeight: FontWeight.w600,
    height: headlineSmallLineHeight / headlineSmallFontSize,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The size `headlineMedium` is set at; a theme re-points it.
  final double headlineMediumFontSize;

  /// The line height `headlineMedium` is set at; a theme re-points it.
  final double headlineMediumLineHeight;
  TextStyle get headlineMedium => TextStyle(
    fontFamily: fontDisplay.resolvedFamily,
    fontFamilyFallback: fontDisplay.fallback,
    fontSize: headlineMediumFontSize,
    fontWeight: FontWeight.w600,
    height: headlineMediumLineHeight / headlineMediumFontSize,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The size `headlineLarge` is set at; a theme re-points it.
  final double headlineLargeFontSize;

  /// The line height `headlineLarge` is set at; a theme re-points it.
  final double headlineLargeLineHeight;
  TextStyle get headlineLarge => TextStyle(
    fontFamily: fontDisplay.resolvedFamily,
    fontFamilyFallback: fontDisplay.fallback,
    fontSize: headlineLargeFontSize,
    fontWeight: FontWeight.w600,
    height: headlineLargeLineHeight / headlineLargeFontSize,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The size `titleSmall` is set at; a theme re-points it.
  final double titleSmallFontSize;

  /// The line height `titleSmall` is set at; a theme re-points it.
  final double titleSmallLineHeight;
  TextStyle get titleSmall => TextStyle(
    fontFamily: fontUi.resolvedFamily,
    fontFamilyFallback: fontUi.fallback,
    fontSize: titleSmallFontSize,
    fontWeight: FontWeight.w600,
    height: titleSmallLineHeight / titleSmallFontSize,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The size `titleMedium` is set at; a theme re-points it.
  final double titleMediumFontSize;

  /// The line height `titleMedium` is set at; a theme re-points it.
  final double titleMediumLineHeight;
  TextStyle get titleMedium => TextStyle(
    fontFamily: fontUi.resolvedFamily,
    fontFamilyFallback: fontUi.fallback,
    fontSize: titleMediumFontSize,
    fontWeight: FontWeight.w600,
    height: titleMediumLineHeight / titleMediumFontSize,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The size `titleLarge` is set at; a theme re-points it.
  final double titleLargeFontSize;

  /// The line height `titleLarge` is set at; a theme re-points it.
  final double titleLargeLineHeight;
  TextStyle get titleLarge => TextStyle(
    fontFamily: fontUi.resolvedFamily,
    fontFamilyFallback: fontUi.fallback,
    fontSize: titleLargeFontSize,
    fontWeight: FontWeight.w600,
    height: titleLargeLineHeight / titleLargeFontSize,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The size `bodySmall` is set at; a theme re-points it.
  final double bodySmallFontSize;

  /// The line height `bodySmall` is set at; a theme re-points it.
  final double bodySmallLineHeight;
  TextStyle get bodySmall => TextStyle(
    fontFamily: fontUi.resolvedFamily,
    fontFamilyFallback: fontUi.fallback,
    fontSize: bodySmallFontSize,
    fontWeight: FontWeight.w400,
    height: bodySmallLineHeight / bodySmallFontSize,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The size `bodyMedium` is set at; a theme re-points it.
  final double bodyMediumFontSize;

  /// The line height `bodyMedium` is set at; a theme re-points it.
  final double bodyMediumLineHeight;
  TextStyle get bodyMedium => TextStyle(
    fontFamily: fontUi.resolvedFamily,
    fontFamilyFallback: fontUi.fallback,
    fontSize: bodyMediumFontSize,
    fontWeight: FontWeight.w400,
    height: bodyMediumLineHeight / bodyMediumFontSize,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The size `bodyLarge` is set at; a theme re-points it.
  final double bodyLargeFontSize;

  /// The line height `bodyLarge` is set at; a theme re-points it.
  final double bodyLargeLineHeight;
  TextStyle get bodyLarge => TextStyle(
    fontFamily: fontUi.resolvedFamily,
    fontFamilyFallback: fontUi.fallback,
    fontSize: bodyLargeFontSize,
    fontWeight: FontWeight.w400,
    height: bodyLargeLineHeight / bodyLargeFontSize,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The size `labelTiny` is set at; a theme re-points it.
  final double labelTinyFontSize;

  /// The line height `labelTiny` is set at; a theme re-points it.
  final double labelTinyLineHeight;
  TextStyle get labelTiny => TextStyle(
    fontFamily: fontUi.resolvedFamily,
    fontFamilyFallback: fontUi.fallback,
    fontSize: labelTinyFontSize,
    fontWeight: FontWeight.w600,
    height: labelTinyLineHeight / labelTinyFontSize,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The size `labelSmall` is set at; a theme re-points it.
  final double labelSmallFontSize;

  /// The line height `labelSmall` is set at; a theme re-points it.
  final double labelSmallLineHeight;
  TextStyle get labelSmall => TextStyle(
    fontFamily: fontUi.resolvedFamily,
    fontFamilyFallback: fontUi.fallback,
    fontSize: labelSmallFontSize,
    fontWeight: FontWeight.w600,
    height: labelSmallLineHeight / labelSmallFontSize,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The size `labelMedium` is set at; a theme re-points it.
  final double labelMediumFontSize;

  /// The line height `labelMedium` is set at; a theme re-points it.
  final double labelMediumLineHeight;
  TextStyle get labelMedium => TextStyle(
    fontFamily: fontUi.resolvedFamily,
    fontFamilyFallback: fontUi.fallback,
    fontSize: labelMediumFontSize,
    fontWeight: FontWeight.w600,
    height: labelMediumLineHeight / labelMediumFontSize,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The size `labelLarge` is set at; a theme re-points it.
  final double labelLargeFontSize;

  /// The line height `labelLarge` is set at; a theme re-points it.
  final double labelLargeLineHeight;
  TextStyle get labelLarge => TextStyle(
    fontFamily: fontUi.resolvedFamily,
    fontFamilyFallback: fontUi.fallback,
    fontSize: labelLargeFontSize,
    fontWeight: FontWeight.w600,
    height: labelLargeLineHeight / labelLargeFontSize,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The size `captionSmall` is set at; a theme re-points it.
  final double captionSmallFontSize;

  /// The line height `captionSmall` is set at; a theme re-points it.
  final double captionSmallLineHeight;
  TextStyle get captionSmall => TextStyle(
    fontFamily: fontUi.resolvedFamily,
    fontFamilyFallback: fontUi.fallback,
    fontSize: captionSmallFontSize,
    fontWeight: FontWeight.w400,
    height: captionSmallLineHeight / captionSmallFontSize,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The size `captionMedium` is set at; a theme re-points it.
  final double captionMediumFontSize;

  /// The line height `captionMedium` is set at; a theme re-points it.
  final double captionMediumLineHeight;
  TextStyle get captionMedium => TextStyle(
    fontFamily: fontUi.resolvedFamily,
    fontFamilyFallback: fontUi.fallback,
    fontSize: captionMediumFontSize,
    fontWeight: FontWeight.w400,
    height: captionMediumLineHeight / captionMediumFontSize,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The size `captionLarge` is set at; a theme re-points it.
  final double captionLargeFontSize;

  /// The line height `captionLarge` is set at; a theme re-points it.
  final double captionLargeLineHeight;
  TextStyle get captionLarge => TextStyle(
    fontFamily: fontUi.resolvedFamily,
    fontFamilyFallback: fontUi.fallback,
    fontSize: captionLargeFontSize,
    fontWeight: FontWeight.w400,
    height: captionLargeLineHeight / captionLargeFontSize,
    leadingDistribution: TextLeadingDistribution.even,
  );

  // Wash
  final double washSurface;
  final double washEdge;

  // Control
  ColorDescriptor get controlColorNormalSurface => ColorDescriptor(
    normalColor: colorSurface,
    hoveredColor: colorSurfaceSubtle,
    pressedColor: colorSurfaceSubtle,
    pressedOpacity: 0.9,
    disabledColor: colorSurfaceSunken,
  );
  ColorDescriptor get controlColorNormalContent => ColorDescriptor(
    normalColor: colorContent,
    hoveredColor: colorContent,
    pressedColor: colorContent,
    pressedOpacity: 0.9,
    disabledColor: colorContentFaint,
  );
  ColorDescriptor get controlColorNormalBorder => ColorDescriptor(
    normalColor: colorBorderStrong,
    hoveredColor: colorBorderStrong,
    pressedColor: colorBorderStrong,
    pressedOpacity: 0.9,
    disabledColor: Colors.transparent,
  );
  ColorDescriptor get controlColorRecessedSurface => ColorDescriptor(
    normalColor: colorSurfaceInset,
    hoveredColor: colorSurfaceSunken,
    pressedColor: colorSurfaceSunken,
    pressedOpacity: 0.9,
    disabledColor: colorSurfaceSunken,
  );
  ColorDescriptor get controlColorRecessedContent => ColorDescriptor(
    normalColor: colorContent,
    hoveredColor: colorContent,
    pressedColor: colorContent,
    pressedOpacity: 0.9,
    disabledColor: colorContentFaint,
  );
  final ColorDescriptor controlColorRecessedBorder;

  /// The ramp step `controlColorFilledSurface` picks when normal; a theme re-points it.
  final int controlColorFilledSurfaceNormalShade;

  /// The ramp step `controlColorFilledSurface` picks when hovered; a theme re-points it.
  final int controlColorFilledSurfaceHoveredShade;

  /// The ramp step `controlColorFilledSurface` picks when pressed; a theme re-points it.
  final int controlColorFilledSurfacePressedShade;
  ColorDescriptor get controlColorFilledSurface => ColorDescriptor(
    normalShade: controlColorFilledSurfaceNormalShade,
    normalOpacity: 1.0,
    hoveredShade: controlColorFilledSurfaceHoveredShade,
    hoveredOpacity: 1.0,
    pressedShade: controlColorFilledSurfacePressedShade,
    pressedOpacity: 0.9,
    disabledColor: colorSurfaceSunken,
  );
  ColorDescriptor get controlColorFilledContent => ColorDescriptor(
    normalColor: colorOnAccent,
    hoveredColor: colorOnAccent,
    pressedColor: colorOnAccent,
    pressedOpacity: 0.9,
    disabledColor: colorContentFaint,
  );
  final ColorDescriptor controlColorFilledBorder;
  ColorDescriptor get controlColorTintedSurface => ColorDescriptor(
    normalShade: 600,
    normalOpacity: 0.12,
    hoveredShade: 600,
    hoveredOpacity: 0.2,
    pressedShade: 600,
    pressedOpacity: 0.24,
    disabledColor: colorSurfaceSunken,
  );

  /// The ramp step `controlColorTintedContent` picks when normal; a theme re-points it.
  final int controlColorTintedContentNormalShade;

  /// The ramp step `controlColorTintedContent` picks when hovered; a theme re-points it.
  final int controlColorTintedContentHoveredShade;

  /// The ramp step `controlColorTintedContent` picks when pressed; a theme re-points it.
  final int controlColorTintedContentPressedShade;
  ColorDescriptor get controlColorTintedContent => ColorDescriptor(
    normalShade: controlColorTintedContentNormalShade,
    normalOpacity: 1.0,
    hoveredShade: controlColorTintedContentHoveredShade,
    hoveredOpacity: 1.0,
    pressedShade: controlColorTintedContentPressedShade,
    pressedOpacity: 0.9,
    disabledColor: colorContentFaint,
  );
  final ColorDescriptor controlColorTintedBorder;
  ColorDescriptor get controlColorOutlinedSurface => ColorDescriptor(
    normalColor: Colors.transparent,
    hoveredShade: 600,
    hoveredOpacity: 0.08,
    pressedShade: 600,
    pressedOpacity: 0.12,
    disabledColor: colorSurfaceSunken,
  );

  /// The ramp step `controlColorOutlinedContent` picks when normal; a theme re-points it.
  final int controlColorOutlinedContentNormalShade;

  /// The ramp step `controlColorOutlinedContent` picks when hovered; a theme re-points it.
  final int controlColorOutlinedContentHoveredShade;

  /// The ramp step `controlColorOutlinedContent` picks when pressed; a theme re-points it.
  final int controlColorOutlinedContentPressedShade;
  ColorDescriptor get controlColorOutlinedContent => ColorDescriptor(
    normalShade: controlColorOutlinedContentNormalShade,
    normalOpacity: 1.0,
    hoveredShade: controlColorOutlinedContentHoveredShade,
    hoveredOpacity: 1.0,
    pressedShade: controlColorOutlinedContentPressedShade,
    pressedOpacity: 0.9,
    disabledColor: colorContentFaint,
  );
  final ColorDescriptor controlColorOutlinedBorder;
  final ColorDescriptor controlColorPlainSurface;

  /// The ramp step `controlColorPlainContent` picks when normal; a theme re-points it.
  final int controlColorPlainContentNormalShade;

  /// The ramp step `controlColorPlainContent` picks when hovered; a theme re-points it.
  final int controlColorPlainContentHoveredShade;

  /// The ramp step `controlColorPlainContent` picks when pressed; a theme re-points it.
  final int controlColorPlainContentPressedShade;
  ColorDescriptor get controlColorPlainContent => ColorDescriptor(
    normalShade: controlColorPlainContentNormalShade,
    normalOpacity: 1.0,
    hoveredShade: controlColorPlainContentHoveredShade,
    hoveredOpacity: 1.0,
    pressedShade: controlColorPlainContentPressedShade,
    pressedOpacity: 0.9,
    disabledColor: colorContentFaint,
  );
  final ColorDescriptor controlColorPlainBorder;
  final double controlPressedAlpha;
  final double controlContainerRadius;
  double get controlLabelGlyphShrink => spacing05;
  double get controlLabelGlyphInset => spacing05;
  double get controlSmallIconSize => iconMedium;
  double get controlSmallGap => spacing1;
  double get controlSmallPaddingBlock => spacing1;
  double get controlSmallPaddingInline => spacing2;
  final double controlSmallSize;
  double get controlSmallRadius => radiusSmall;
  TextStyle get controlSmallContent => labelSmall;
  double get controlMediumIconSize => iconMedium;
  double get controlMediumGap => spacing15;
  double get controlMediumPaddingBlock => spacing15;
  final double controlMediumPaddingInline;
  final double controlMediumSize;
  double get controlMediumRadius => radiusSmall;
  TextStyle get controlMediumContent => labelMedium;
  double get controlLargeIconSize => iconMedium;
  double get controlLargeGap => spacing15;
  double get controlLargePaddingBlock => spacing15;
  double get controlLargePaddingInline => spacing3;
  final double controlLargeSize;
  double get controlLargeRadius => radiusMedium;
  TextStyle get controlLargeContent => labelMedium;

  // #endregion

  // #region Component

  // Avatar
  final double avatarRadius;

  // Calendar
  double get calendarMediumCellSize => controlMediumSize;
  double get calendarSmallCellSize => controlSmallSize;
  final double calendarCellGap;

  // Checkbox
  double get checkboxThickness => strokeControl;
  final double checkboxRadius;
  double get checkboxSmallBox => spacing35;
  double get checkboxMediumBox => spacing4;
  double get checkboxLargeBox => spacing5;

  // Code
  /// How long the copy action shows its successful state.
  final Duration codeBlockCopyFeedbackDuration;

  // Date Range Picker
  final double dateRangePickerSideWidth;
  final double dateRangePickerTriggerMinWidth;
  final double dateRangePickerTimeMinWidth;
  final double dateRangePickerKeyTracking;

  // Dialog
  final double dialogTransitionScale;
  final double dialogWidth;
  Color get dialogScrimColor => colorContent;
  final double dialogScrimAlpha;
  final double dialogDangerBorderAlpha;

  // Drawer
  final double drawerSize;

  // Loading
  final Duration spinnerDuration;
  final Duration spinnerReducedDuration;
  final double spinnerTrackAlpha;
  final double spinnerOnAccentTrackAlpha;

  // Menu
  final Duration menuTypeaheadResetDuration;
  final double menuMinWidth;
  final double menuItemPadding;

  // Preferences
  final double preferencesWidth;
  double get preferencesRowMinHeight => spacing8;
  double get preferencesRowControlPadding => spacing1;
  double get preferencesThemeSwatchesPadding => spacing05;
  double get preferencesThemeSwatchesGap => spacing15;
  double get preferencesRowPadding => spacing15;
  double get preferencesRowGap => spacing1;
  double get preferencesHeadingGap => spacing2;
  double get preferencesFooterGap => spacing1;
  double get preferencesTitleGap => spacing3;
  double get preferencesSectionGap => spacing4;
  double get preferencesGroupGap => spacing6;
  double get preferencesGroupedInset => spacing3;
  double get preferencesGroupedMinHeight => spacing10;
  double get preferencesGroupedPadding => spacing25;
  double get preferencesGroupedControlPadding => spacing2;

  // Preview Card
  final Duration previewCardOpenDelay;
  final Duration previewCardCloseDelay;
  final double previewCardWidth;

  // Progress
  final Duration progressSweepDuration;
  final Duration progressReducedSweepDuration;
  final double progressSweepWidth;
  final Color progressGradientFrom;
  final Color progressGradientTo;

  // Radio
  double get radioThickness => strokeControl;
  double get radioSmallBox => spacing35;
  double get radioSmallDot => spacing15;
  double get radioMediumBox => spacing4;
  double get radioMediumDot => spacing2;
  double get radioLargeBox => spacing5;
  double get radioLargeDot => spacing25;

  // Search Field
  final double searchFieldInputWidth;

  // Segmented Control
  final double segmentedControlInset;

  // Shortcut Recorder
  final double shortcutRecorderWidth;
  final Duration shortcutRecorderRejectDuration;

  // Sidebar
  double get sidebarPaddingInline => spacing2;
  double get sidebarItemPaddingInline => spacing2;
  double get sidebarGroupLabelHeight => spacing6;

  // Skeleton
  /// A slow sweep behind content that has not arrived.
  final Duration skeletonSweepDuration;

  /// The final paragraph bar occupies three fifths of its measure.
  final double skeletonLastLineWidth;

  // Slider
  double get sliderSmallTrack => spacing1;
  double get sliderSmallThumb => spacing35;
  final double sliderMediumTrack;
  final double sliderMediumThumb;
  double get sliderLargeTrack => spacing2;
  double get sliderLargeThumb => spacing5;
  final int sliderThumbInk;
  final int sliderThumbLift;
  final double sliderThumbEdgeWidth;
  final double sliderThumbHotScale;

  // Splitter
  final int splitterKeyStep;
  final int splitterKeyCoarseStep;

  // Step List
  /// The success wash behind a completed step's marker.
  final double stepListDoneAlpha;

  /// The opacity of a step that has not started.
  final double stepListIdleOpacity;

  // Switch
  double get switchSmallWidth => spacing7;
  double get switchSmallHeight => spacing4;
  double get switchSmallThumb => spacing3;
  final double switchMediumWidth;
  final double switchMediumHeight;
  final double switchMediumThumb;
  double get switchLargeWidth => spacing11;
  double get switchLargeHeight => spacing6;
  double get switchLargeThumb => spacing5;

  // Tabs
  double get tabsIconSize => spacing35;
  double get tabsCloseIconSize => spacing3;
  final Duration tabsPulseDuration;
  final double tabsPulseOpacity;

  // Text Leading
  final double badgeLineHeight;
  final double calloutTitleLeading;
  final double calloutDescriptionLeading;
  final double textFieldMultilineLeading;
  final double optionCardDescriptionLeading;
  final double formFieldHintLeading;
  final double preferencesDescriptionLeading;
  final double readingLeading;
  final int readingIdeographs;
  final int readingZeros;

  // Toast
  final double toastMessageLineHeight;
  final Duration toastNoticeDuration;
  final Duration toastActionDuration;
  final Duration toastTransitionDuration;
  final double toastTransitionX1;
  final double toastTransitionY1;
  final double toastTransitionX2;
  final double toastTransitionY2;
  double get toastTransitionOffset => spacing25;
  final double toastTransitionScale;
  final double toastMaxWidth;

  // Tooltip
  final Duration tooltipOpenDelay;
  final Duration tooltipCloseDelay;

  // Tree
  final Duration treeTypeaheadWindow;

  // #endregion

  final int tintProfile;
  Color? tintColor(String key) {
    switch (tintProfile) {
      case 1:
        switch (key) {
          case 'filled.surface.normal.neutral':
            return colorNeutral[600];
          case 'filled.surface.hovered.neutral':
            return colorNeutral[700];
          case 'filled.surface.pressed.neutral':
            return colorNeutral[700];
          case 'filled.content.normal.neutral':
            return Colors.white;
          case 'filled.content.hovered.neutral':
            return Colors.white;
          case 'filled.content.pressed.neutral':
            return Colors.white;
          case 'filled.surface.normal.info':
            return colorInfo[700];
          case 'filled.surface.hovered.info':
            return colorInfo[800];
          case 'filled.surface.pressed.info':
            return colorInfo[800];
          case 'tinted.content.normal.info':
            return colorInfo[800];
          case 'tinted.content.hovered.info':
            return colorInfo[900];
          case 'tinted.content.pressed.info':
            return colorInfo[900];
          case 'filled.content.normal.info':
            return Colors.white;
          case 'filled.content.hovered.info':
            return Colors.white;
          case 'filled.content.pressed.info':
            return Colors.white;
          case 'filled.surface.normal.success':
            return colorSuccess[700];
          case 'filled.surface.hovered.success':
            return colorSuccess[800];
          case 'filled.surface.pressed.success':
            return colorSuccess[800];
          case 'tinted.content.normal.success':
            return colorSuccess[800];
          case 'tinted.content.hovered.success':
            return colorSuccess[900];
          case 'tinted.content.pressed.success':
            return colorSuccess[900];
          case 'filled.content.normal.success':
            return Colors.white;
          case 'filled.content.hovered.success':
            return Colors.white;
          case 'filled.content.pressed.success':
            return Colors.white;
          case 'filled.surface.normal.warning':
            return colorWarning[600];
          case 'filled.surface.hovered.warning':
            return colorWarning[500];
          case 'filled.surface.pressed.warning':
            return colorWarning[500];
          case 'tinted.content.normal.warning':
            return colorWarning[800];
          case 'tinted.content.hovered.warning':
            return colorWarning[900];
          case 'tinted.content.pressed.warning':
            return colorWarning[900];
          case 'filled.content.normal.warning':
            return Colors.ink[600];
          case 'filled.content.hovered.warning':
            return Colors.ink[600];
          case 'filled.content.pressed.warning':
            return Colors.ink[600];
          case 'filled.surface.normal.danger':
            return colorDanger[700];
          case 'filled.surface.hovered.danger':
            return colorDanger[800];
          case 'filled.surface.pressed.danger':
            return colorDanger[800];
          case 'tinted.content.normal.danger':
            return colorDanger[800];
          case 'tinted.content.hovered.danger':
            return colorDanger[900];
          case 'tinted.content.pressed.danger':
            return colorDanger[900];
          case 'filled.content.normal.danger':
            return Colors.white;
          case 'filled.content.hovered.danger':
            return Colors.white;
          case 'filled.content.pressed.danger':
            return Colors.white;
          case 'plain.content.normal.warning':
            return colorWarning[800];
          case 'plain.content.hovered.warning':
            return colorWarning[900];
          case 'plain.content.pressed.warning':
            return colorWarning[900];
          case 'outlined.content.normal.warning':
            return colorWarning[800];
          case 'outlined.content.hovered.warning':
            return colorWarning[900];
          case 'outlined.content.pressed.warning':
            return colorWarning[900];
          default:
            return null;
        }
      case 2:
        switch (key) {
          case 'filled.surface.normal.neutral':
            return colorNeutral[600];
          case 'filled.surface.hovered.neutral':
            return colorNeutral[700];
          case 'filled.surface.pressed.neutral':
            return colorNeutral[700];
          case 'filled.content.normal.neutral':
            return Colors.white;
          case 'filled.content.hovered.neutral':
            return Colors.white;
          case 'filled.content.pressed.neutral':
            return Colors.white;
          case 'filled.surface.normal.info':
            return colorInfo[700];
          case 'filled.surface.hovered.info':
            return colorInfo[800];
          case 'filled.surface.pressed.info':
            return colorInfo[800];
          case 'tinted.content.normal.info':
            return colorInfo[800];
          case 'tinted.content.hovered.info':
            return colorInfo[900];
          case 'tinted.content.pressed.info':
            return colorInfo[900];
          case 'filled.content.normal.info':
            return Colors.white;
          case 'filled.content.hovered.info':
            return Colors.white;
          case 'filled.content.pressed.info':
            return Colors.white;
          case 'filled.surface.normal.success':
            return colorSuccess[700];
          case 'filled.surface.hovered.success':
            return colorSuccess[800];
          case 'filled.surface.pressed.success':
            return colorSuccess[800];
          case 'tinted.content.normal.success':
            return colorSuccess[800];
          case 'tinted.content.hovered.success':
            return colorSuccess[900];
          case 'tinted.content.pressed.success':
            return colorSuccess[900];
          case 'filled.content.normal.success':
            return Colors.white;
          case 'filled.content.hovered.success':
            return Colors.white;
          case 'filled.content.pressed.success':
            return Colors.white;
          case 'filled.surface.normal.warning':
            return colorWarning[600];
          case 'filled.surface.hovered.warning':
            return colorWarning[500];
          case 'filled.surface.pressed.warning':
            return colorWarning[500];
          case 'tinted.content.normal.warning':
            return colorWarning[800];
          case 'tinted.content.hovered.warning':
            return colorWarning[900];
          case 'tinted.content.pressed.warning':
            return colorWarning[900];
          case 'filled.content.normal.warning':
            return Colors.ink[600];
          case 'filled.content.hovered.warning':
            return Colors.ink[600];
          case 'filled.content.pressed.warning':
            return Colors.ink[600];
          case 'filled.surface.normal.danger':
            return colorDanger[700];
          case 'filled.surface.hovered.danger':
            return colorDanger[800];
          case 'filled.surface.pressed.danger':
            return colorDanger[800];
          case 'tinted.content.normal.danger':
            return colorDanger[800];
          case 'tinted.content.hovered.danger':
            return colorDanger[900];
          case 'tinted.content.pressed.danger':
            return colorDanger[900];
          case 'filled.content.normal.danger':
            return Colors.white;
          case 'filled.content.hovered.danger':
            return Colors.white;
          case 'filled.content.pressed.danger':
            return Colors.white;
          case 'tinted.content.normal.primary':
            return colorPrimary[800];
          case 'tinted.content.hovered.primary':
            return colorPrimary[900];
          case 'tinted.content.pressed.primary':
            return colorPrimary[900];
          case 'plain.content.normal.warning':
            return colorWarning[800];
          case 'plain.content.hovered.warning':
            return colorWarning[900];
          case 'plain.content.pressed.warning':
            return colorWarning[900];
          case 'outlined.content.normal.warning':
            return colorWarning[800];
          case 'outlined.content.hovered.warning':
            return colorWarning[900];
          case 'outlined.content.pressed.warning':
            return colorWarning[900];
          default:
            return null;
        }
      case 3:
        switch (key) {
          case 'filled.surface.normal.neutral':
            return colorNeutral[400];
          case 'filled.surface.hovered.neutral':
            return colorNeutral[300];
          case 'filled.surface.pressed.neutral':
            return colorNeutral[300];
          case 'filled.content.normal.neutral':
            return colorSurface;
          case 'filled.content.hovered.neutral':
            return colorSurface;
          case 'filled.content.pressed.neutral':
            return colorSurface;
          case 'filled.surface.normal.info':
            return colorInfo[500];
          case 'filled.surface.hovered.info':
            return colorInfo[300];
          case 'filled.surface.pressed.info':
            return colorInfo[300];
          case 'filled.content.normal.info':
            return colorSurface;
          case 'filled.content.hovered.info':
            return colorSurface;
          case 'filled.content.pressed.info':
            return colorSurface;
          case 'filled.surface.normal.success':
            return colorSuccess[500];
          case 'filled.surface.hovered.success':
            return colorSuccess[300];
          case 'filled.surface.pressed.success':
            return colorSuccess[300];
          case 'filled.content.normal.success':
            return colorSurface;
          case 'filled.content.hovered.success':
            return colorSurface;
          case 'filled.content.pressed.success':
            return colorSurface;
          case 'filled.surface.normal.warning':
            return colorWarning[500];
          case 'filled.surface.hovered.warning':
            return colorWarning[300];
          case 'filled.surface.pressed.warning':
            return colorWarning[300];
          case 'filled.content.normal.warning':
            return colorSurface;
          case 'filled.content.hovered.warning':
            return colorSurface;
          case 'filled.content.pressed.warning':
            return colorSurface;
          case 'filled.surface.normal.danger':
            return colorDanger[500];
          case 'filled.surface.hovered.danger':
            return colorDanger[300];
          case 'filled.surface.pressed.danger':
            return colorDanger[300];
          case 'filled.content.normal.danger':
            return colorSurface;
          case 'filled.content.hovered.danger':
            return colorSurface;
          case 'filled.content.pressed.danger':
            return colorSurface;
          default:
            return null;
        }
      case 4:
        switch (key) {
          case 'filled.surface.normal.neutral':
            return colorNeutral[600];
          case 'filled.surface.hovered.neutral':
            return colorNeutral[700];
          case 'filled.surface.pressed.neutral':
            return colorNeutral[700];
          case 'filled.content.normal.neutral':
            return Colors.white;
          case 'filled.content.hovered.neutral':
            return Colors.white;
          case 'filled.content.pressed.neutral':
            return Colors.white;
          case 'filled.surface.normal.info':
            return colorInfo[700];
          case 'filled.surface.hovered.info':
            return colorInfo[800];
          case 'filled.surface.pressed.info':
            return colorInfo[800];
          case 'tinted.content.normal.info':
            return colorInfo[800];
          case 'tinted.content.hovered.info':
            return colorInfo[900];
          case 'tinted.content.pressed.info':
            return colorInfo[900];
          case 'filled.content.normal.info':
            return Colors.white;
          case 'filled.content.hovered.info':
            return Colors.white;
          case 'filled.content.pressed.info':
            return Colors.white;
          case 'filled.surface.normal.success':
            return colorSuccess[700];
          case 'filled.surface.hovered.success':
            return colorSuccess[800];
          case 'filled.surface.pressed.success':
            return colorSuccess[800];
          case 'tinted.content.normal.success':
            return colorSuccess[800];
          case 'tinted.content.hovered.success':
            return colorSuccess[900];
          case 'tinted.content.pressed.success':
            return colorSuccess[900];
          case 'filled.content.normal.success':
            return Colors.white;
          case 'filled.content.hovered.success':
            return Colors.white;
          case 'filled.content.pressed.success':
            return Colors.white;
          case 'filled.surface.normal.warning':
            return colorWarning[600];
          case 'filled.surface.hovered.warning':
            return colorWarning[500];
          case 'filled.surface.pressed.warning':
            return colorWarning[500];
          case 'tinted.content.normal.warning':
            return colorWarning[800];
          case 'tinted.content.hovered.warning':
            return colorWarning[900];
          case 'tinted.content.pressed.warning':
            return colorWarning[900];
          case 'filled.content.normal.warning':
            return Colors.ink[600];
          case 'filled.content.hovered.warning':
            return Colors.ink[600];
          case 'filled.content.pressed.warning':
            return Colors.ink[600];
          case 'filled.surface.normal.danger':
            return colorDanger[700];
          case 'filled.surface.hovered.danger':
            return colorDanger[800];
          case 'filled.surface.pressed.danger':
            return colorDanger[800];
          case 'tinted.content.normal.danger':
            return colorDanger[800];
          case 'tinted.content.hovered.danger':
            return colorDanger[900];
          case 'tinted.content.pressed.danger':
            return colorDanger[900];
          case 'filled.content.normal.danger':
            return Colors.white;
          case 'filled.content.hovered.danger':
            return Colors.white;
          case 'filled.content.pressed.danger':
            return Colors.white;
          case 'tinted.content.normal.primary':
            return colorPrimary[800];
          case 'tinted.content.hovered.primary':
            return colorPrimary[900];
          case 'tinted.content.pressed.primary':
            return colorPrimary[900];
          case 'plain.content.normal.warning':
            return colorWarning[800];
          case 'plain.content.hovered.warning':
            return colorWarning[900];
          case 'plain.content.pressed.warning':
            return colorWarning[900];
          case 'plain.content.normal.primary':
            return colorPrimary[800];
          case 'plain.content.hovered.primary':
            return colorPrimary[900];
          case 'plain.content.pressed.primary':
            return colorPrimary[900];
          case 'outlined.content.normal.warning':
            return colorWarning[800];
          case 'outlined.content.hovered.warning':
            return colorWarning[900];
          case 'outlined.content.pressed.warning':
            return colorWarning[900];
          case 'outlined.content.normal.primary':
            return colorPrimary[800];
          case 'outlined.content.hovered.primary':
            return colorPrimary[900];
          case 'outlined.content.pressed.primary':
            return colorPrimary[900];
          default:
            return null;
        }
      default:
        return null;
    }
  }
  // Type faces

  /// The face `font.code` declares. Everything set in it reads this
  /// field — the type styles that name it, and the widgets that reach it
  /// directly — so a host re-points the face rather than each of them.
  final FontFace fontCode;

  /// The face `font.display` declares. Everything set in it reads this
  /// field — the type styles that name it, and the widgets that reach it
  /// directly — so a host re-points the face rather than each of them.
  final FontFace fontDisplay;

  /// The face `font.ui` declares. Everything set in it reads this
  /// field — the type styles that name it, and the widgets that reach it
  /// directly — so a host re-points the face rather than each of them.
  final FontFace fontUi;

  /// Scales stored layout and type metrics. Apply once to the original theme.
  ThemeVariables scaled(double factor) {
    if (factor == 1 || factor <= 0 || !factor.isFinite) return this;
    double corner(double value) => value == radiusFull ? value : value * factor;
    return copyWith(
      frameWindowRadius: corner(frameWindowRadius),
      frameWindowWidth: frameWindowWidth * factor,
      framePopoverRadius: corner(framePopoverRadius),
      frameTitlebarSize: frameTitlebarSize * factor,
      frameSidebarWidth: frameSidebarWidth * factor,
      frameSidebarIconWidth: frameSidebarIconWidth * factor,
      frameRailWidth: frameRailWidth * factor,
      frameAsideWidth: frameAsideWidth * factor,
      frameNavGap: frameNavGap * factor,
      radiusNone: corner(radiusNone),
      radiusTiny: corner(radiusTiny),
      radiusSmall: corner(radiusSmall),
      radiusMedium: corner(radiusMedium),
      radiusLarge: corner(radiusLarge),
      radiusBig: corner(radiusBig),
      spacing0: spacing0 * factor,
      spacing05: spacing05 * factor,
      spacing1: spacing1 * factor,
      spacing15: spacing15 * factor,
      spacing2: spacing2 * factor,
      spacing25: spacing25 * factor,
      spacing3: spacing3 * factor,
      spacing35: spacing35 * factor,
      spacing4: spacing4 * factor,
      spacing5: spacing5 * factor,
      spacing6: spacing6 * factor,
      spacing7: spacing7 * factor,
      spacing8: spacing8 * factor,
      spacing9: spacing9 * factor,
      spacing10: spacing10 * factor,
      spacing11: spacing11 * factor,
      spacing12: spacing12 * factor,
      spacing14: spacing14 * factor,
      spacing16: spacing16 * factor,
      spacing20: spacing20 * factor,
      headlineSmallFontSize: headlineSmallFontSize * factor,
      headlineSmallLineHeight: headlineSmallLineHeight * factor,
      headlineMediumFontSize: headlineMediumFontSize * factor,
      headlineMediumLineHeight: headlineMediumLineHeight * factor,
      headlineLargeFontSize: headlineLargeFontSize * factor,
      headlineLargeLineHeight: headlineLargeLineHeight * factor,
      titleSmallFontSize: titleSmallFontSize * factor,
      titleSmallLineHeight: titleSmallLineHeight * factor,
      titleMediumFontSize: titleMediumFontSize * factor,
      titleMediumLineHeight: titleMediumLineHeight * factor,
      titleLargeFontSize: titleLargeFontSize * factor,
      titleLargeLineHeight: titleLargeLineHeight * factor,
      bodySmallFontSize: bodySmallFontSize * factor,
      bodySmallLineHeight: bodySmallLineHeight * factor,
      bodyMediumFontSize: bodyMediumFontSize * factor,
      bodyMediumLineHeight: bodyMediumLineHeight * factor,
      bodyLargeFontSize: bodyLargeFontSize * factor,
      bodyLargeLineHeight: bodyLargeLineHeight * factor,
      labelTinyFontSize: labelTinyFontSize * factor,
      labelTinyLineHeight: labelTinyLineHeight * factor,
      labelSmallFontSize: labelSmallFontSize * factor,
      labelSmallLineHeight: labelSmallLineHeight * factor,
      labelMediumFontSize: labelMediumFontSize * factor,
      labelMediumLineHeight: labelMediumLineHeight * factor,
      labelLargeFontSize: labelLargeFontSize * factor,
      labelLargeLineHeight: labelLargeLineHeight * factor,
      captionSmallFontSize: captionSmallFontSize * factor,
      captionSmallLineHeight: captionSmallLineHeight * factor,
      captionMediumFontSize: captionMediumFontSize * factor,
      captionMediumLineHeight: captionMediumLineHeight * factor,
      captionLargeFontSize: captionLargeFontSize * factor,
      captionLargeLineHeight: captionLargeLineHeight * factor,
      controlContainerRadius: corner(controlContainerRadius),
      controlSmallSize: controlSmallSize * factor,
      controlMediumPaddingInline: controlMediumPaddingInline * factor,
      controlMediumSize: controlMediumSize * factor,
      controlLargeSize: controlLargeSize * factor,
      avatarRadius: corner(avatarRadius),
      calendarCellGap: calendarCellGap * factor,
      checkboxRadius: corner(checkboxRadius),
      dateRangePickerSideWidth: dateRangePickerSideWidth * factor,
      dateRangePickerTriggerMinWidth: dateRangePickerTriggerMinWidth * factor,
      dateRangePickerTimeMinWidth: dateRangePickerTimeMinWidth * factor,
      dialogWidth: dialogWidth * factor,
      drawerSize: drawerSize * factor,
      menuMinWidth: menuMinWidth * factor,
      menuItemPadding: menuItemPadding * factor,
      preferencesWidth: preferencesWidth * factor,
      previewCardWidth: previewCardWidth * factor,
      searchFieldInputWidth: searchFieldInputWidth * factor,
      segmentedControlInset: segmentedControlInset * factor,
      shortcutRecorderWidth: shortcutRecorderWidth * factor,
      sliderMediumTrack: sliderMediumTrack * factor,
      sliderMediumThumb: sliderMediumThumb * factor,
      switchMediumWidth: switchMediumWidth * factor,
      switchMediumHeight: switchMediumHeight * factor,
      switchMediumThumb: switchMediumThumb * factor,
      toastMaxWidth: toastMaxWidth * factor,
    );
  }

  /// This theme with the named values replaced.
  ///
  /// Everything derived — the type styles, the interactive recipes — reads
  /// the fields of the instance it is called on, so re-pointing one value
  /// moves everything drawn from it.
  ThemeVariables copyWith({
    ColorSwatch<int>? colorPrimary,
    ColorSwatch<int>? colorNeutral,
    ColorSwatch<int>? colorInfo,
    ColorSwatch<int>? colorSuccess,
    ColorSwatch<int>? colorWarning,
    ColorSwatch<int>? colorDanger,
    Color? colorStatusSuccess,
    Color? colorStatusWarning,
    Color? colorCanvas,
    Color? colorSurface,
    Color? colorSurfaceMuted,
    Color? colorSurfaceSunken,
    Color? colorSurfaceSubtle,
    Color? colorSurfaceInset,
    Color? colorSurfaceRaised,
    Color? colorSurfaceOverlay,
    Color? colorSurfaceChrome,
    Color? colorSurfaceColumn,
    Color? colorContent,
    Color? colorContentSecondary,
    Color? colorContentNav,
    Color? colorContentMuted,
    Color? colorContentSubtle,
    Color? colorContentFaint,
    Color? colorBorder,
    Color? colorBorderStrong,
    Color? colorBorderMuted,
    Color? colorOnAccent,
    Color? colorSurfaceGrouped,
    List<BoxShadow>? shadow2xs,
    List<BoxShadow>? shadowXs,
    List<BoxShadow>? shadowSm,
    List<BoxShadow>? shadowMd,
    List<BoxShadow>? shadowLg,
    List<BoxShadow>? shadowXl,
    List<BoxShadow>? shadow2xl,
    double? focusWidth,
    double? focusOffset,
    int? focusGlowShade,
    double? focusGlowAlpha,
    int? focusRingShade,
    double? focusRingAlpha,
    double? frameWindowRadius,
    double? frameWindowWidth,
    double? framePopoverRadius,
    double? frameTitlebarSize,
    double? frameSidebarWidth,
    double? frameSidebarIconWidth,
    double? frameRailWidth,
    double? frameAsideWidth,
    double? frameNavGap,
    Duration? motionReducedDuration,
    Duration? motionDuration,
    Cubic? motionEasing,
    Cubic? motionLoopEasing,
    double? radiusNone,
    double? radiusTiny,
    double? radiusSmall,
    double? radiusMedium,
    double? radiusLarge,
    double? radiusBig,
    double? radiusFull,
    double? spacingPx,
    double? spacing0,
    double? spacing05,
    double? spacing1,
    double? spacing15,
    double? spacing2,
    double? spacing25,
    double? spacing3,
    double? spacing35,
    double? spacing4,
    double? spacing5,
    double? spacing6,
    double? spacing7,
    double? spacing8,
    double? spacing9,
    double? spacing10,
    double? spacing11,
    double? spacing12,
    double? spacing14,
    double? spacing16,
    double? spacing20,
    double? strokeHairline,
    double? strokeControl,
    double? headlineSmallFontSize,
    double? headlineSmallLineHeight,
    double? headlineMediumFontSize,
    double? headlineMediumLineHeight,
    double? headlineLargeFontSize,
    double? headlineLargeLineHeight,
    double? titleSmallFontSize,
    double? titleSmallLineHeight,
    double? titleMediumFontSize,
    double? titleMediumLineHeight,
    double? titleLargeFontSize,
    double? titleLargeLineHeight,
    double? bodySmallFontSize,
    double? bodySmallLineHeight,
    double? bodyMediumFontSize,
    double? bodyMediumLineHeight,
    double? bodyLargeFontSize,
    double? bodyLargeLineHeight,
    double? labelTinyFontSize,
    double? labelTinyLineHeight,
    double? labelSmallFontSize,
    double? labelSmallLineHeight,
    double? labelMediumFontSize,
    double? labelMediumLineHeight,
    double? labelLargeFontSize,
    double? labelLargeLineHeight,
    double? captionSmallFontSize,
    double? captionSmallLineHeight,
    double? captionMediumFontSize,
    double? captionMediumLineHeight,
    double? captionLargeFontSize,
    double? captionLargeLineHeight,
    double? washSurface,
    double? washEdge,
    ColorDescriptor? controlColorRecessedBorder,
    int? controlColorFilledSurfaceNormalShade,
    int? controlColorFilledSurfaceHoveredShade,
    int? controlColorFilledSurfacePressedShade,
    ColorDescriptor? controlColorFilledBorder,
    int? controlColorTintedContentNormalShade,
    int? controlColorTintedContentHoveredShade,
    int? controlColorTintedContentPressedShade,
    ColorDescriptor? controlColorTintedBorder,
    int? controlColorOutlinedContentNormalShade,
    int? controlColorOutlinedContentHoveredShade,
    int? controlColorOutlinedContentPressedShade,
    ColorDescriptor? controlColorOutlinedBorder,
    ColorDescriptor? controlColorPlainSurface,
    int? controlColorPlainContentNormalShade,
    int? controlColorPlainContentHoveredShade,
    int? controlColorPlainContentPressedShade,
    ColorDescriptor? controlColorPlainBorder,
    double? controlPressedAlpha,
    double? controlContainerRadius,
    double? controlSmallSize,
    double? controlMediumPaddingInline,
    double? controlMediumSize,
    double? controlLargeSize,
    double? avatarRadius,
    double? calendarCellGap,
    double? checkboxRadius,
    Duration? codeBlockCopyFeedbackDuration,
    double? dateRangePickerSideWidth,
    double? dateRangePickerTriggerMinWidth,
    double? dateRangePickerTimeMinWidth,
    double? dateRangePickerKeyTracking,
    double? dialogTransitionScale,
    double? dialogWidth,
    double? dialogScrimAlpha,
    double? dialogDangerBorderAlpha,
    double? drawerSize,
    Duration? spinnerDuration,
    Duration? spinnerReducedDuration,
    double? spinnerTrackAlpha,
    double? spinnerOnAccentTrackAlpha,
    Duration? menuTypeaheadResetDuration,
    double? menuMinWidth,
    double? menuItemPadding,
    double? preferencesWidth,
    Duration? previewCardOpenDelay,
    Duration? previewCardCloseDelay,
    double? previewCardWidth,
    Duration? progressSweepDuration,
    Duration? progressReducedSweepDuration,
    double? progressSweepWidth,
    Color? progressGradientFrom,
    Color? progressGradientTo,
    double? searchFieldInputWidth,
    double? segmentedControlInset,
    double? shortcutRecorderWidth,
    Duration? shortcutRecorderRejectDuration,
    Duration? skeletonSweepDuration,
    double? skeletonLastLineWidth,
    double? sliderMediumTrack,
    double? sliderMediumThumb,
    int? sliderThumbInk,
    int? sliderThumbLift,
    double? sliderThumbEdgeWidth,
    double? sliderThumbHotScale,
    int? splitterKeyStep,
    int? splitterKeyCoarseStep,
    double? stepListDoneAlpha,
    double? stepListIdleOpacity,
    double? switchMediumWidth,
    double? switchMediumHeight,
    double? switchMediumThumb,
    Duration? tabsPulseDuration,
    double? tabsPulseOpacity,
    double? badgeLineHeight,
    double? calloutTitleLeading,
    double? calloutDescriptionLeading,
    double? textFieldMultilineLeading,
    double? optionCardDescriptionLeading,
    double? formFieldHintLeading,
    double? preferencesDescriptionLeading,
    double? readingLeading,
    int? readingIdeographs,
    int? readingZeros,
    double? toastMessageLineHeight,
    Duration? toastNoticeDuration,
    Duration? toastActionDuration,
    Duration? toastTransitionDuration,
    double? toastTransitionX1,
    double? toastTransitionY1,
    double? toastTransitionX2,
    double? toastTransitionY2,
    double? toastTransitionScale,
    double? toastMaxWidth,
    Duration? tooltipOpenDelay,
    Duration? tooltipCloseDelay,
    Duration? treeTypeaheadWindow,
    int? tintProfile,
    FontFace? fontCode,
    FontFace? fontDisplay,
    FontFace? fontUi,
  }) {
    return ThemeVariables(
      colorPrimary: colorPrimary ?? this.colorPrimary,
      colorNeutral: colorNeutral ?? this.colorNeutral,
      colorInfo: colorInfo ?? this.colorInfo,
      colorSuccess: colorSuccess ?? this.colorSuccess,
      colorWarning: colorWarning ?? this.colorWarning,
      colorDanger: colorDanger ?? this.colorDanger,
      colorStatusSuccess: colorStatusSuccess ?? this.colorStatusSuccess,
      colorStatusWarning: colorStatusWarning ?? this.colorStatusWarning,
      colorCanvas: colorCanvas ?? this.colorCanvas,
      colorSurface: colorSurface ?? this.colorSurface,
      colorSurfaceMuted: colorSurfaceMuted ?? this.colorSurfaceMuted,
      colorSurfaceSunken: colorSurfaceSunken ?? this.colorSurfaceSunken,
      colorSurfaceSubtle: colorSurfaceSubtle ?? this.colorSurfaceSubtle,
      colorSurfaceInset: colorSurfaceInset ?? this.colorSurfaceInset,
      colorSurfaceRaised: colorSurfaceRaised ?? this.colorSurfaceRaised,
      colorSurfaceOverlay: colorSurfaceOverlay ?? this.colorSurfaceOverlay,
      colorSurfaceChrome: colorSurfaceChrome ?? this.colorSurfaceChrome,
      colorSurfaceColumn: colorSurfaceColumn ?? this.colorSurfaceColumn,
      colorContent: colorContent ?? this.colorContent,
      colorContentSecondary:
          colorContentSecondary ?? this.colorContentSecondary,
      colorContentNav: colorContentNav ?? this.colorContentNav,
      colorContentMuted: colorContentMuted ?? this.colorContentMuted,
      colorContentSubtle: colorContentSubtle ?? this.colorContentSubtle,
      colorContentFaint: colorContentFaint ?? this.colorContentFaint,
      colorBorder: colorBorder ?? this.colorBorder,
      colorBorderStrong: colorBorderStrong ?? this.colorBorderStrong,
      colorBorderMuted: colorBorderMuted ?? this.colorBorderMuted,
      colorOnAccent: colorOnAccent ?? this.colorOnAccent,
      colorSurfaceGrouped: colorSurfaceGrouped ?? this.colorSurfaceGrouped,
      shadow2xs: shadow2xs ?? this.shadow2xs,
      shadowXs: shadowXs ?? this.shadowXs,
      shadowSm: shadowSm ?? this.shadowSm,
      shadowMd: shadowMd ?? this.shadowMd,
      shadowLg: shadowLg ?? this.shadowLg,
      shadowXl: shadowXl ?? this.shadowXl,
      shadow2xl: shadow2xl ?? this.shadow2xl,
      focusWidth: focusWidth ?? this.focusWidth,
      focusOffset: focusOffset ?? this.focusOffset,
      focusGlowShade: focusGlowShade ?? this.focusGlowShade,
      focusGlowAlpha: focusGlowAlpha ?? this.focusGlowAlpha,
      focusRingShade: focusRingShade ?? this.focusRingShade,
      focusRingAlpha: focusRingAlpha ?? this.focusRingAlpha,
      frameWindowRadius: frameWindowRadius ?? this.frameWindowRadius,
      frameWindowWidth: frameWindowWidth ?? this.frameWindowWidth,
      framePopoverRadius: framePopoverRadius ?? this.framePopoverRadius,
      frameTitlebarSize: frameTitlebarSize ?? this.frameTitlebarSize,
      frameSidebarWidth: frameSidebarWidth ?? this.frameSidebarWidth,
      frameSidebarIconWidth:
          frameSidebarIconWidth ?? this.frameSidebarIconWidth,
      frameRailWidth: frameRailWidth ?? this.frameRailWidth,
      frameAsideWidth: frameAsideWidth ?? this.frameAsideWidth,
      frameNavGap: frameNavGap ?? this.frameNavGap,
      motionReducedDuration:
          motionReducedDuration ?? this.motionReducedDuration,
      motionDuration: motionDuration ?? this.motionDuration,
      motionEasing: motionEasing ?? this.motionEasing,
      motionLoopEasing: motionLoopEasing ?? this.motionLoopEasing,
      radiusNone: radiusNone ?? this.radiusNone,
      radiusTiny: radiusTiny ?? this.radiusTiny,
      radiusSmall: radiusSmall ?? this.radiusSmall,
      radiusMedium: radiusMedium ?? this.radiusMedium,
      radiusLarge: radiusLarge ?? this.radiusLarge,
      radiusBig: radiusBig ?? this.radiusBig,
      radiusFull: radiusFull ?? this.radiusFull,
      spacingPx: spacingPx ?? this.spacingPx,
      spacing0: spacing0 ?? this.spacing0,
      spacing05: spacing05 ?? this.spacing05,
      spacing1: spacing1 ?? this.spacing1,
      spacing15: spacing15 ?? this.spacing15,
      spacing2: spacing2 ?? this.spacing2,
      spacing25: spacing25 ?? this.spacing25,
      spacing3: spacing3 ?? this.spacing3,
      spacing35: spacing35 ?? this.spacing35,
      spacing4: spacing4 ?? this.spacing4,
      spacing5: spacing5 ?? this.spacing5,
      spacing6: spacing6 ?? this.spacing6,
      spacing7: spacing7 ?? this.spacing7,
      spacing8: spacing8 ?? this.spacing8,
      spacing9: spacing9 ?? this.spacing9,
      spacing10: spacing10 ?? this.spacing10,
      spacing11: spacing11 ?? this.spacing11,
      spacing12: spacing12 ?? this.spacing12,
      spacing14: spacing14 ?? this.spacing14,
      spacing16: spacing16 ?? this.spacing16,
      spacing20: spacing20 ?? this.spacing20,
      strokeHairline: strokeHairline ?? this.strokeHairline,
      strokeControl: strokeControl ?? this.strokeControl,
      headlineSmallFontSize:
          headlineSmallFontSize ?? this.headlineSmallFontSize,
      headlineSmallLineHeight:
          headlineSmallLineHeight ?? this.headlineSmallLineHeight,
      headlineMediumFontSize:
          headlineMediumFontSize ?? this.headlineMediumFontSize,
      headlineMediumLineHeight:
          headlineMediumLineHeight ?? this.headlineMediumLineHeight,
      headlineLargeFontSize:
          headlineLargeFontSize ?? this.headlineLargeFontSize,
      headlineLargeLineHeight:
          headlineLargeLineHeight ?? this.headlineLargeLineHeight,
      titleSmallFontSize: titleSmallFontSize ?? this.titleSmallFontSize,
      titleSmallLineHeight: titleSmallLineHeight ?? this.titleSmallLineHeight,
      titleMediumFontSize: titleMediumFontSize ?? this.titleMediumFontSize,
      titleMediumLineHeight:
          titleMediumLineHeight ?? this.titleMediumLineHeight,
      titleLargeFontSize: titleLargeFontSize ?? this.titleLargeFontSize,
      titleLargeLineHeight: titleLargeLineHeight ?? this.titleLargeLineHeight,
      bodySmallFontSize: bodySmallFontSize ?? this.bodySmallFontSize,
      bodySmallLineHeight: bodySmallLineHeight ?? this.bodySmallLineHeight,
      bodyMediumFontSize: bodyMediumFontSize ?? this.bodyMediumFontSize,
      bodyMediumLineHeight: bodyMediumLineHeight ?? this.bodyMediumLineHeight,
      bodyLargeFontSize: bodyLargeFontSize ?? this.bodyLargeFontSize,
      bodyLargeLineHeight: bodyLargeLineHeight ?? this.bodyLargeLineHeight,
      labelTinyFontSize: labelTinyFontSize ?? this.labelTinyFontSize,
      labelTinyLineHeight: labelTinyLineHeight ?? this.labelTinyLineHeight,
      labelSmallFontSize: labelSmallFontSize ?? this.labelSmallFontSize,
      labelSmallLineHeight: labelSmallLineHeight ?? this.labelSmallLineHeight,
      labelMediumFontSize: labelMediumFontSize ?? this.labelMediumFontSize,
      labelMediumLineHeight:
          labelMediumLineHeight ?? this.labelMediumLineHeight,
      labelLargeFontSize: labelLargeFontSize ?? this.labelLargeFontSize,
      labelLargeLineHeight: labelLargeLineHeight ?? this.labelLargeLineHeight,
      captionSmallFontSize: captionSmallFontSize ?? this.captionSmallFontSize,
      captionSmallLineHeight:
          captionSmallLineHeight ?? this.captionSmallLineHeight,
      captionMediumFontSize:
          captionMediumFontSize ?? this.captionMediumFontSize,
      captionMediumLineHeight:
          captionMediumLineHeight ?? this.captionMediumLineHeight,
      captionLargeFontSize: captionLargeFontSize ?? this.captionLargeFontSize,
      captionLargeLineHeight:
          captionLargeLineHeight ?? this.captionLargeLineHeight,
      washSurface: washSurface ?? this.washSurface,
      washEdge: washEdge ?? this.washEdge,
      controlColorRecessedBorder:
          controlColorRecessedBorder ?? this.controlColorRecessedBorder,
      controlColorFilledSurfaceNormalShade:
          controlColorFilledSurfaceNormalShade ??
          this.controlColorFilledSurfaceNormalShade,
      controlColorFilledSurfaceHoveredShade:
          controlColorFilledSurfaceHoveredShade ??
          this.controlColorFilledSurfaceHoveredShade,
      controlColorFilledSurfacePressedShade:
          controlColorFilledSurfacePressedShade ??
          this.controlColorFilledSurfacePressedShade,
      controlColorFilledBorder:
          controlColorFilledBorder ?? this.controlColorFilledBorder,
      controlColorTintedContentNormalShade:
          controlColorTintedContentNormalShade ??
          this.controlColorTintedContentNormalShade,
      controlColorTintedContentHoveredShade:
          controlColorTintedContentHoveredShade ??
          this.controlColorTintedContentHoveredShade,
      controlColorTintedContentPressedShade:
          controlColorTintedContentPressedShade ??
          this.controlColorTintedContentPressedShade,
      controlColorTintedBorder:
          controlColorTintedBorder ?? this.controlColorTintedBorder,
      controlColorOutlinedContentNormalShade:
          controlColorOutlinedContentNormalShade ??
          this.controlColorOutlinedContentNormalShade,
      controlColorOutlinedContentHoveredShade:
          controlColorOutlinedContentHoveredShade ??
          this.controlColorOutlinedContentHoveredShade,
      controlColorOutlinedContentPressedShade:
          controlColorOutlinedContentPressedShade ??
          this.controlColorOutlinedContentPressedShade,
      controlColorOutlinedBorder:
          controlColorOutlinedBorder ?? this.controlColorOutlinedBorder,
      controlColorPlainSurface:
          controlColorPlainSurface ?? this.controlColorPlainSurface,
      controlColorPlainContentNormalShade:
          controlColorPlainContentNormalShade ??
          this.controlColorPlainContentNormalShade,
      controlColorPlainContentHoveredShade:
          controlColorPlainContentHoveredShade ??
          this.controlColorPlainContentHoveredShade,
      controlColorPlainContentPressedShade:
          controlColorPlainContentPressedShade ??
          this.controlColorPlainContentPressedShade,
      controlColorPlainBorder:
          controlColorPlainBorder ?? this.controlColorPlainBorder,
      controlPressedAlpha: controlPressedAlpha ?? this.controlPressedAlpha,
      controlContainerRadius:
          controlContainerRadius ?? this.controlContainerRadius,
      controlSmallSize: controlSmallSize ?? this.controlSmallSize,
      controlMediumPaddingInline:
          controlMediumPaddingInline ?? this.controlMediumPaddingInline,
      controlMediumSize: controlMediumSize ?? this.controlMediumSize,
      controlLargeSize: controlLargeSize ?? this.controlLargeSize,
      avatarRadius: avatarRadius ?? this.avatarRadius,
      calendarCellGap: calendarCellGap ?? this.calendarCellGap,
      checkboxRadius: checkboxRadius ?? this.checkboxRadius,
      codeBlockCopyFeedbackDuration:
          codeBlockCopyFeedbackDuration ?? this.codeBlockCopyFeedbackDuration,
      dateRangePickerSideWidth:
          dateRangePickerSideWidth ?? this.dateRangePickerSideWidth,
      dateRangePickerTriggerMinWidth:
          dateRangePickerTriggerMinWidth ?? this.dateRangePickerTriggerMinWidth,
      dateRangePickerTimeMinWidth:
          dateRangePickerTimeMinWidth ?? this.dateRangePickerTimeMinWidth,
      dateRangePickerKeyTracking:
          dateRangePickerKeyTracking ?? this.dateRangePickerKeyTracking,
      dialogTransitionScale:
          dialogTransitionScale ?? this.dialogTransitionScale,
      dialogWidth: dialogWidth ?? this.dialogWidth,
      dialogScrimAlpha: dialogScrimAlpha ?? this.dialogScrimAlpha,
      dialogDangerBorderAlpha:
          dialogDangerBorderAlpha ?? this.dialogDangerBorderAlpha,
      drawerSize: drawerSize ?? this.drawerSize,
      spinnerDuration: spinnerDuration ?? this.spinnerDuration,
      spinnerReducedDuration:
          spinnerReducedDuration ?? this.spinnerReducedDuration,
      spinnerTrackAlpha: spinnerTrackAlpha ?? this.spinnerTrackAlpha,
      spinnerOnAccentTrackAlpha:
          spinnerOnAccentTrackAlpha ?? this.spinnerOnAccentTrackAlpha,
      menuTypeaheadResetDuration:
          menuTypeaheadResetDuration ?? this.menuTypeaheadResetDuration,
      menuMinWidth: menuMinWidth ?? this.menuMinWidth,
      menuItemPadding: menuItemPadding ?? this.menuItemPadding,
      preferencesWidth: preferencesWidth ?? this.preferencesWidth,
      previewCardOpenDelay: previewCardOpenDelay ?? this.previewCardOpenDelay,
      previewCardCloseDelay:
          previewCardCloseDelay ?? this.previewCardCloseDelay,
      previewCardWidth: previewCardWidth ?? this.previewCardWidth,
      progressSweepDuration:
          progressSweepDuration ?? this.progressSweepDuration,
      progressReducedSweepDuration:
          progressReducedSweepDuration ?? this.progressReducedSweepDuration,
      progressSweepWidth: progressSweepWidth ?? this.progressSweepWidth,
      progressGradientFrom: progressGradientFrom ?? this.progressGradientFrom,
      progressGradientTo: progressGradientTo ?? this.progressGradientTo,
      searchFieldInputWidth:
          searchFieldInputWidth ?? this.searchFieldInputWidth,
      segmentedControlInset:
          segmentedControlInset ?? this.segmentedControlInset,
      shortcutRecorderWidth:
          shortcutRecorderWidth ?? this.shortcutRecorderWidth,
      shortcutRecorderRejectDuration:
          shortcutRecorderRejectDuration ?? this.shortcutRecorderRejectDuration,
      skeletonSweepDuration:
          skeletonSweepDuration ?? this.skeletonSweepDuration,
      skeletonLastLineWidth:
          skeletonLastLineWidth ?? this.skeletonLastLineWidth,
      sliderMediumTrack: sliderMediumTrack ?? this.sliderMediumTrack,
      sliderMediumThumb: sliderMediumThumb ?? this.sliderMediumThumb,
      sliderThumbInk: sliderThumbInk ?? this.sliderThumbInk,
      sliderThumbLift: sliderThumbLift ?? this.sliderThumbLift,
      sliderThumbEdgeWidth: sliderThumbEdgeWidth ?? this.sliderThumbEdgeWidth,
      sliderThumbHotScale: sliderThumbHotScale ?? this.sliderThumbHotScale,
      splitterKeyStep: splitterKeyStep ?? this.splitterKeyStep,
      splitterKeyCoarseStep:
          splitterKeyCoarseStep ?? this.splitterKeyCoarseStep,
      stepListDoneAlpha: stepListDoneAlpha ?? this.stepListDoneAlpha,
      stepListIdleOpacity: stepListIdleOpacity ?? this.stepListIdleOpacity,
      switchMediumWidth: switchMediumWidth ?? this.switchMediumWidth,
      switchMediumHeight: switchMediumHeight ?? this.switchMediumHeight,
      switchMediumThumb: switchMediumThumb ?? this.switchMediumThumb,
      tabsPulseDuration: tabsPulseDuration ?? this.tabsPulseDuration,
      tabsPulseOpacity: tabsPulseOpacity ?? this.tabsPulseOpacity,
      badgeLineHeight: badgeLineHeight ?? this.badgeLineHeight,
      calloutTitleLeading: calloutTitleLeading ?? this.calloutTitleLeading,
      calloutDescriptionLeading:
          calloutDescriptionLeading ?? this.calloutDescriptionLeading,
      textFieldMultilineLeading:
          textFieldMultilineLeading ?? this.textFieldMultilineLeading,
      optionCardDescriptionLeading:
          optionCardDescriptionLeading ?? this.optionCardDescriptionLeading,
      formFieldHintLeading: formFieldHintLeading ?? this.formFieldHintLeading,
      preferencesDescriptionLeading:
          preferencesDescriptionLeading ?? this.preferencesDescriptionLeading,
      readingLeading: readingLeading ?? this.readingLeading,
      readingIdeographs: readingIdeographs ?? this.readingIdeographs,
      readingZeros: readingZeros ?? this.readingZeros,
      toastMessageLineHeight:
          toastMessageLineHeight ?? this.toastMessageLineHeight,
      toastNoticeDuration: toastNoticeDuration ?? this.toastNoticeDuration,
      toastActionDuration: toastActionDuration ?? this.toastActionDuration,
      toastTransitionDuration:
          toastTransitionDuration ?? this.toastTransitionDuration,
      toastTransitionX1: toastTransitionX1 ?? this.toastTransitionX1,
      toastTransitionY1: toastTransitionY1 ?? this.toastTransitionY1,
      toastTransitionX2: toastTransitionX2 ?? this.toastTransitionX2,
      toastTransitionY2: toastTransitionY2 ?? this.toastTransitionY2,
      toastTransitionScale: toastTransitionScale ?? this.toastTransitionScale,
      toastMaxWidth: toastMaxWidth ?? this.toastMaxWidth,
      tooltipOpenDelay: tooltipOpenDelay ?? this.tooltipOpenDelay,
      tooltipCloseDelay: tooltipCloseDelay ?? this.tooltipCloseDelay,
      treeTypeaheadWindow: treeTypeaheadWindow ?? this.treeTypeaheadWindow,
      tintProfile: tintProfile ?? this.tintProfile,
      fontCode: fontCode ?? this.fontCode,
      fontDisplay: fontDisplay ?? this.fontDisplay,
      fontUi: fontUi ?? this.fontUi,
    );
  }

  /// Returns a copy with the requested [ThemeVariant] applied, keeping the
  /// family's accent ramp, status ramps, corners and metrics intact.
  ThemeVariables withVariant(ThemeVariant variant, {required bool isDark}) {
    if (variant == ThemeVariant.tinted) return this;
    return isDark
        ? copyWith(
            colorBorder: const Color(0x17FFFFFF),
            colorBorderMuted: const Color(0x66FAFAFA),
            colorBorderStrong: const Color(0x24FFFFFF),
            colorCanvas: const Color(0xFF050507),
            colorContent: const Color(0xFFFAFAFA),
            colorContentFaint: const Color(0xFF63636E),
            colorContentMuted: const Color(0xFFA1A1AA),
            colorContentNav: const Color(0xFFA1A1AA),
            colorContentSecondary: const Color(0xFFD4D4D8),
            colorContentSubtle: const Color(0xFF8B8B96),
            colorSurface: const Color(0xFF09090B),
            colorSurfaceChrome: const Color(0xFF09090B),
            colorSurfaceColumn: const Color(0xFF0C0C0F),
            colorSurfaceGrouped: const Color(0xFF111114),
            colorSurfaceInset: const Color(0xFF18181B),
            colorSurfaceMuted: const Color(0xFF0E0E11),
            colorSurfaceOverlay: const Color(0xFF121215),
            colorSurfaceRaised: const Color(0xFF3F3F46),
            colorSurfaceSubtle: const Color(0x12FFFFFF),
            colorSurfaceSunken: const Color(0xFF27272A),
          )
        : copyWith(
            colorBorder: const Color(0x1409090B),
            colorBorderMuted: const Color(0xFF71717A),
            colorBorderStrong: const Color(0x1F09090B),
            colorCanvas: const Color(0xFFF4F4F5),
            colorContent: const Color(0xFF09090B),
            colorContentFaint: const Color(0xFFA1A1AA),
            colorContentMuted: const Color(0xFF5C5C66),
            colorContentNav: const Color(0xFF52525B),
            colorContentSecondary: const Color(0xFF3F3F46),
            colorContentSubtle: const Color(0xFF6B6B76),
            colorSurface: const Color(0xFFFFFFFF),
            colorSurfaceChrome: const Color(0xFFFFFFFF),
            colorSurfaceColumn: const Color(0xFFFAFAFA),
            colorSurfaceGrouped: const Color(0xFFFAFAFA),
            colorSurfaceInset: const Color(0xFFF4F4F5),
            colorSurfaceMuted: const Color(0xFFFFFFFF),
            colorSurfaceOverlay: const Color(0xFFFFFFFF),
            colorSurfaceRaised: const Color(0xFFFFFFFF),
            colorSurfaceSubtle: const Color(0x0F09090B),
            colorSurfaceSunken: const Color(0xFFE4E4E7),
          );
  }
}

/// Global instance of ThemeVariables
const themeVariables = ThemeVariables();

/// The `cobalt-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesCobaltLight = ThemeVariables(
  tintProfile: 2,
  colorCanvas: Color(0xFFEAF0F7),
  colorSurface: Color(0xFFFFFFFF),
  colorSurfaceMuted: Color(0xFFF3F7FC),
  colorSurfaceSunken: Color(0xFFE2E8F0),
  colorSurfaceSubtle: Color(0x0F0A2547),
  colorSurfaceInset: Color(0xFFEDF2F8),
  colorSurfaceRaised: Color(0xFFFFFFFF),
  colorSurfaceOverlay: Color(0xFFFFFFFF),
  colorSurfaceChrome: Color(0xFFF8FAFD),
  colorSurfaceColumn: Color(0xFFF8FAFD),
  colorContent: Color(0xFF0D203B),
  colorContentSecondary: Color(0xFF2D4462),
  colorContentNav: Color(0xFF3C5576),
  colorContentMuted: Color(0xFF496282),
  colorContentSubtle: Color(0xFF607089),
  colorContentFaint: Color(0xFF99ADC3),
  colorBorder: Color(0x14092747),
  colorBorderStrong: Color(0x24092747),
  colorBorderMuted: Color(0xFF597390),
  colorOnAccent: Color(0xFFFFFFFF),
  colorSurfaceGrouped: Color(0xFFFCFDFE),
  controlContainerRadius: 10,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 700,
  focusRingAlpha: 0.7,
  frameWindowRadius: 18,
  framePopoverRadius: 16,
  radiusSmall: 8,
  radiusMedium: 10,
  radiusBig: 16,
  avatarRadius: 10,
  progressGradientFrom: Color(0xFF2563EB),
  progressGradientTo: Color(0xFF50A2FF),
  colorInfo: Colors.cyan,
  colorPrimary: Colors.cobalt,
);

/// The `cobalt-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesCobaltDark = ThemeVariables(
  tintProfile: 3,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF080D13),
  colorSurface: Color(0xFF0F151E),
  colorSurfaceMuted: Color(0xFF171F2A),
  colorSurfaceSunken: Color(0xFF293543),
  colorSurfaceSubtle: Color(0x12FFFFFF),
  colorSurfaceInset: Color(0xFF212B38),
  colorSurfaceRaised: Color(0xFF3A4858),
  colorSurfaceOverlay: Color(0xFF1C2632),
  colorSurfaceChrome: Color(0xFF0C1119),
  colorSurfaceColumn: Color(0xFF0C1119),
  colorContent: Color(0xFFF0F6FF),
  colorContentSecondary: Color(0xFFC2D4EB),
  colorContentNav: Color(0xFF9EB6D3),
  colorContentMuted: Color(0xFF9EB6D3),
  colorContentSubtle: Color(0xFF849EBC),
  colorContentFaint: Color(0xFF647E9D),
  colorBorder: Color(0x12FFFFFF),
  colorBorderStrong: Color(0x21FFFFFF),
  colorBorderMuted: Color(0x66F0F6FF),
  colorOnAccent: Color(0xFF061D3B),
  colorSurfaceGrouped: Color(0xFF191E27),
  controlContainerRadius: 10,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 400,
  focusRingAlpha: 0.65,
  frameWindowRadius: 18,
  framePopoverRadius: 16,
  radiusSmall: 8,
  radiusMedium: 10,
  radiusBig: 16,
  avatarRadius: 10,
  progressGradientFrom: Color(0xFF50A2FF),
  progressGradientTo: Color(0xFFB7DBFF),
  colorDanger: Colors.redDark,
  colorInfo: Colors.cyan,
  colorPrimary: Colors.cobalt,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 400,
  controlColorFilledSurfaceHoveredShade: 300,
  controlColorFilledSurfacePressedShade: 300,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `frost-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesFrostLight = ThemeVariables(
  tintProfile: 1,
  colorCanvas: Color(0xFFECF0F2),
  colorSurface: Color(0xFFFFFFFF),
  colorSurfaceMuted: Color(0xFFF9FBFB),
  colorSurfaceSunken: Color(0xFFE2E9EB),
  colorSurfaceSubtle: Color(0x0F0E1F26),
  colorSurfaceInset: Color(0xFFEEF2F3),
  colorSurfaceRaised: Color(0xFFFFFFFF),
  colorSurfaceOverlay: Color(0xFFFFFFFF),
  colorSurfaceChrome: Color(0xFFF5F8F9),
  colorSurfaceColumn: Color(0xFFF5F8F9),
  colorContent: Color(0xFF0E1F26),
  colorContentSecondary: Color(0xFF2F4C58),
  colorContentNav: Color(0xFF3A5B68),
  colorContentMuted: Color(0xFF456573),
  colorContentSubtle: Color(0xFF576F78),
  colorContentFaint: Color(0xFF9AB1BA),
  colorBorder: Color(0x210E1F26),
  colorBorderStrong: Color(0x2B0E1F26),
  colorBorderMuted: Color(0xFF456573),
  colorOnAccent: Color(0xFFFFFFFF),
  colorSurfaceGrouped: Color(0xFFFAFCFC),
  controlContainerRadius: 10,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 700,
  focusRingAlpha: 0.7,
  frameWindowRadius: 18,
  framePopoverRadius: 16,
  radiusSmall: 8,
  radiusMedium: 10,
  radiusBig: 16,
  avatarRadius: 10,
  progressGradientFrom: Color(0xFF087976),
  progressGradientTo: Color(0xFF6BCFC7),
  colorPrimary: Colors.frost,
);

/// The `frost-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesFrostDark = ThemeVariables(
  tintProfile: 3,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF090D0F),
  colorSurface: Color(0xFF101518),
  colorSurfaceMuted: Color(0xFF181E21),
  colorSurfaceSunken: Color(0xFF293238),
  colorSurfaceSubtle: Color(0x12FFFFFF),
  colorSurfaceInset: Color(0xFF1D252A),
  colorSurfaceRaised: Color(0xFF3E4A51),
  colorSurfaceOverlay: Color(0xFF141A1D),
  colorSurfaceChrome: Color(0xFF141A1D),
  colorSurfaceColumn: Color(0xFF141A1D),
  colorContent: Color(0xFFEAF3F7),
  colorContentSecondary: Color(0xFFBCD0D9),
  colorContentNav: Color(0xFF93AAB5),
  colorContentMuted: Color(0xFF93AAB5),
  colorContentSubtle: Color(0xFF7F99A4),
  colorContentFaint: Color(0xFF62808D),
  colorBorder: Color(0x29FFFFFF),
  colorBorderStrong: Color(0x33FFFFFF),
  colorBorderMuted: Color(0x66EAF3F7),
  colorOnAccent: Color(0xFF04171D),
  colorSurfaceGrouped: Color(0xFF1A1E21),
  controlContainerRadius: 10,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 400,
  focusRingAlpha: 0.6,
  frameWindowRadius: 18,
  framePopoverRadius: 16,
  radiusSmall: 8,
  radiusMedium: 10,
  radiusBig: 16,
  avatarRadius: 10,
  progressGradientFrom: Color(0xFF159891),
  progressGradientTo: Color(0xFF6BCFC7),
  colorDanger: Colors.redDark,
  colorPrimary: Colors.frost,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 400,
  controlColorFilledSurfacePressedShade: 400,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `graphite-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesGraphiteLight = ThemeVariables(
  tintProfile: 1,
  colorCanvas: Color(0xFFEFEFF2),
  colorSurface: Color(0xFFFFFFFF),
  colorSurfaceMuted: Color(0xFFFAFAFB),
  colorSurfaceSunken: Color(0xFFE7E7EA),
  colorSurfaceSubtle: Color(0x0F17171B),
  colorSurfaceInset: Color(0xFFF1F1F3),
  colorSurfaceRaised: Color(0xFFFFFFFF),
  colorSurfaceOverlay: Color(0xFFFFFFFF),
  colorSurfaceChrome: Color(0xFFF7F7F8),
  colorSurfaceColumn: Color(0xFFF7F7F8),
  colorContent: Color(0xFF17171B),
  colorContentSecondary: Color(0xFF3D3D45),
  colorContentNav: Color(0xFF4C4C56),
  colorContentMuted: Color(0xFF57575F),
  colorContentSubtle: Color(0xFF6B6B73),
  colorContentFaint: Color(0xFFA3A3AB),
  colorBorder: Color(0x2117171B),
  colorBorderStrong: Color(0x2B17171B),
  colorBorderMuted: Color(0xFF57575F),
  colorOnAccent: Color(0xFFFAFAFA),
  colorSurfaceGrouped: Color(0xFFFBFBFC),
  controlContainerRadius: 8,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 700,
  focusRingAlpha: 0.55,
  frameWindowRadius: 16,
  framePopoverRadius: 12,
  radiusSmall: 7,
  radiusMedium: 8,
  radiusLarge: 10,
  radiusBig: 12,
  avatarRadius: 8,
  progressGradientFrom: Color(0xFF3F3F46),
  progressGradientTo: Color(0xFF8F8F99),
  colorPrimary: Colors.graphite,
);

/// The `graphite-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesGraphiteDark = ThemeVariables(
  tintProfile: 3,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF080809),
  colorSurface: Color(0xFF0F0F11),
  colorSurfaceMuted: Color(0xFF18181A),
  colorSurfaceSunken: Color(0xFF27272A),
  colorSurfaceSubtle: Color(0x12FFFFFF),
  colorSurfaceInset: Color(0xFF1C1C1F),
  colorSurfaceRaised: Color(0xFF3B3B40),
  colorSurfaceOverlay: Color(0xFF141416),
  colorSurfaceChrome: Color(0xFF141416),
  colorSurfaceColumn: Color(0xFF141416),
  colorContent: Color(0xFFF4F4F6),
  colorContentSecondary: Color(0xFFC9C9D0),
  colorContentNav: Color(0xFF9D9DA6),
  colorContentMuted: Color(0xFF9D9DA6),
  colorContentSubtle: Color(0xFF8A8A93),
  colorContentFaint: Color(0xFF6A6A73),
  colorBorder: Color(0x29FFFFFF),
  colorBorderStrong: Color(0x33FFFFFF),
  colorBorderMuted: Color(0x66F4F4F6),
  colorOnAccent: Color(0xFF131316),
  colorSurfaceGrouped: Color(0xFF19191B),
  controlContainerRadius: 8,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.5,
  frameWindowRadius: 16,
  framePopoverRadius: 12,
  radiusSmall: 7,
  radiusMedium: 8,
  radiusLarge: 10,
  radiusBig: 12,
  avatarRadius: 8,
  progressGradientFrom: Color(0xFFEDEDF0),
  progressGradientTo: Color(0xFFA1A1AA),
  colorDanger: Colors.redDark,
  colorPrimary: Colors.graphiteDark,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 600,
  controlColorFilledSurfacePressedShade: 600,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `ember-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesEmberLight = ThemeVariables(
  tintProfile: 1,
  colorCanvas: Color(0xFFF2EDE5),
  colorSurface: Color(0xFFFFFEFB),
  colorSurfaceMuted: Color(0xFFFCF9F5),
  colorSurfaceSunken: Color(0xFFEBE6DD),
  colorSurfaceSubtle: Color(0x0F241A11),
  colorSurfaceInset: Color(0xFFF4F0E9),
  colorSurfaceRaised: Color(0xFFFFFEFB),
  colorSurfaceOverlay: Color(0xFFFFFEFB),
  colorSurfaceChrome: Color(0xFFF9F5EF),
  colorSurfaceColumn: Color(0xFFF9F5EF),
  colorContent: Color(0xFF241A11),
  colorContentSecondary: Color(0xFF4B3A2B),
  colorContentNav: Color(0xFF5B4839),
  colorContentMuted: Color(0xFF6A5747),
  colorContentSubtle: Color(0xFF78695F),
  colorContentFaint: Color(0xFFB0A294),
  colorBorder: Color(0x21241A11),
  colorBorderStrong: Color(0x2B241A11),
  colorBorderMuted: Color(0xFF6A5747),
  colorOnAccent: Color(0xFFFFFAF3),
  colorSurfaceGrouped: Color(0xFFFCFAF5),
  controlContainerRadius: 10,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 700,
  focusRingAlpha: 0.7,
  frameWindowRadius: 18,
  framePopoverRadius: 16,
  radiusSmall: 8,
  radiusMedium: 10,
  radiusBig: 16,
  avatarRadius: 10,
  progressGradientFrom: Color(0xFFB24D23),
  progressGradientTo: Color(0xFFEFA074),
  colorPrimary: Colors.ember,
);

/// The `ember-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesEmberDark = ThemeVariables(
  tintProfile: 3,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF0B0907),
  colorSurface: Color(0xFF13100D),
  colorSurfaceMuted: Color(0xFF1B1816),
  colorSurfaceSunken: Color(0xFF2C2822),
  colorSurfaceSubtle: Color(0x12FFFFFF),
  colorSurfaceInset: Color(0xFF211D19),
  colorSurfaceRaised: Color(0xFF413B33),
  colorSurfaceOverlay: Color(0xFF171412),
  colorSurfaceChrome: Color(0xFF171412),
  colorSurfaceColumn: Color(0xFF171412),
  colorContent: Color(0xFFF6EFE4),
  colorContentSecondary: Color(0xFFD5C6B4),
  colorContentNav: Color(0xFFAB9886),
  colorContentMuted: Color(0xFFAB9886),
  colorContentSubtle: Color(0xFF94806D),
  colorContentFaint: Color(0xFF71604F),
  colorBorder: Color(0x29FFFFFF),
  colorBorderStrong: Color(0x33FFFFFF),
  colorBorderMuted: Color(0x66F6EFE4),
  colorOnAccent: Color(0xFF241206),
  colorSurfaceGrouped: Color(0xFF1C1A17),
  controlContainerRadius: 10,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 400,
  focusRingAlpha: 0.55,
  frameWindowRadius: 18,
  framePopoverRadius: 16,
  radiusSmall: 8,
  radiusMedium: 10,
  radiusBig: 16,
  avatarRadius: 10,
  progressGradientFrom: Color(0xFFE57D4B),
  progressGradientTo: Color(0xFFF8B18D),
  colorDanger: Colors.redDark,
  colorPrimary: Colors.emberDark,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 600,
  controlColorFilledSurfacePressedShade: 600,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `nocturne-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesNocturneLight = ThemeVariables(
  tintProfile: 4,
  colorCanvas: Color(0xFFEFEFF4),
  colorSurface: Color(0xFFFFFFFF),
  colorSurfaceMuted: Color(0xFFFBFAFE),
  colorSurfaceSunken: Color(0xFFE7E7ED),
  colorSurfaceSubtle: Color(0x0F23242E),
  colorSurfaceInset: Color(0xFFF1F1F6),
  colorSurfaceRaised: Color(0xFFFFFFFF),
  colorSurfaceOverlay: Color(0xFFFFFFFF),
  colorSurfaceChrome: Color(0xFFF7F7FB),
  colorSurfaceColumn: Color(0xFFF7F7FB),
  colorContent: Color(0xFF23242E),
  colorContentSecondary: Color(0xFF383A49),
  colorContentNav: Color(0xFF4C4E61),
  colorContentMuted: Color(0xFF63667D),
  colorContentSubtle: Color(0xFF6A6B80),
  colorContentFaint: Color(0xFFADAFC1),
  colorBorder: Color(0x2123242E),
  colorBorderStrong: Color(0x2B23242E),
  colorBorderMuted: Color(0x8C23242E),
  colorOnAccent: Color(0xFFFFFFFF),
  colorSurfaceGrouped: Color(0xFFFBFBFD),
  controlContainerRadius: 8,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 700,
  focusRingAlpha: 0.8,
  frameWindowRadius: 16,
  framePopoverRadius: 12,
  radiusSmall: 7,
  radiusMedium: 8,
  radiusLarge: 10,
  radiusBig: 12,
  avatarRadius: 8,
  progressGradientFrom: Color(0xFF8375D1),
  progressGradientTo: Color(0xFFB5ABFC),
  colorPrimary: Colors.nocturne,
  controlColorFilledSurfaceNormalShade: 700,
  controlColorFilledSurfaceHoveredShade: 800,
  controlColorFilledSurfacePressedShade: 800,
);

/// The `nocturne-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesNocturneDark = ThemeVariables(
  tintProfile: 3,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF11121A),
  colorSurface: Color(0xFF171821),
  colorSurfaceMuted: Color(0xFF1E1F27),
  colorSurfaceSunken: Color(0xFF303138),
  colorSurfaceSubtle: Color(0x12E9E9ED),
  colorSurfaceInset: Color(0xFF2A2B2F),
  colorSurfaceRaised: Color(0xFF404249),
  colorSurfaceOverlay: Color(0xFF21222A),
  colorSurfaceChrome: Color(0xFF1D1E27),
  colorSurfaceColumn: Color(0xFF21222A),
  colorContent: Color(0xFFE9E9ED),
  colorContentSecondary: Color(0xFFCFD3E5),
  colorContentNav: Color(0xFFB2B6CA),
  colorContentMuted: Color(0xFF9397AB),
  colorContentSubtle: Color(0xFF888CA1),
  colorContentFaint: Color(0xFF595D6C),
  colorBorder: Color(0x29E9E9ED),
  colorBorderStrong: Color(0x33E9E9ED),
  colorBorderMuted: Color(0x66E9E9ED),
  colorOnAccent: Color(0xFF161826),
  colorSurfaceGrouped: Color(0xFF20212A),
  controlContainerRadius: 8,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 400,
  focusRingAlpha: 0.65,
  frameWindowRadius: 16,
  framePopoverRadius: 12,
  radiusSmall: 7,
  radiusMedium: 8,
  radiusLarge: 10,
  radiusBig: 12,
  avatarRadius: 8,
  progressGradientFrom: Color(0xFF9184D9),
  progressGradientTo: Color(0xFFB5ABFC),
  colorDanger: Colors.redDark,
  colorPrimary: Colors.nocturne,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 400,
  controlColorFilledSurfacePressedShade: 400,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `omarchy-tokyo-night-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyTokyoNightLight = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF44AD78),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFFDBDCE5),
  colorSurface: Color(0xFFECEEF6),
  colorSurfaceMuted: Color(0xFFE5E6EF),
  colorSurfaceSunken: Color(0xFFCFD0D9),
  colorSurfaceSubtle: Color(0x101A1B26),
  colorSurfaceInset: Color(0xFFDDDEE7),
  colorSurfaceRaised: Color(0xFFECEEF6),
  colorSurfaceOverlay: Color(0xFFECEEF6),
  colorSurfaceChrome: Color(0xFFE5E6EF),
  colorSurfaceColumn: Color(0xFFE8E9F2),
  colorContent: Color(0xFF1A1B26),
  colorContentSecondary: Color(0xFF40414B),
  colorContentNav: Color(0xFF555660),
  colorContentMuted: Color(0xFF666771),
  colorContentSubtle: Color(0xFF83848E),
  colorContentFaint: Color(0xFFA0A2AB),
  colorBorder: Color(0x211A1B26),
  colorBorderStrong: Color(0x2B1A1B26),
  colorBorderMuted: Color(0xFF9C9EA7),
  colorOnAccent: Color(0xFFECEEF6),
  colorSurfaceGrouped: Color(0xFFEAECF4),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.45,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF4C6499),
  progressGradientTo: Color(0xFFAABEE7),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorPrimary: Colors.omarchyTokyoNightLight,
);

/// The `omarchy-tokyo-night-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyTokyoNightDark = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF161721),
  colorSurface: Color(0xFF1A1B26),
  colorSurfaceMuted: Color(0xFF20212D),
  colorSurfaceSunken: Color(0xFF2E303E),
  colorSurfaceSubtle: Color(0x14A9B1D6),
  colorSurfaceInset: Color(0xFF262835),
  colorSurfaceRaised: Color(0xFF434659),
  colorSurfaceOverlay: Color(0xFF20212D),
  colorSurfaceChrome: Color(0xFF20212D),
  colorSurfaceColumn: Color(0xFF171822),
  colorContent: Color(0xFFA9B1D6),
  colorContentSecondary: Color(0xFF8F96B6),
  colorContentNav: Color(0xFF8187A5),
  colorContentMuted: Color(0xFF7E84A1),
  colorContentSubtle: Color(0xFF62667E),
  colorContentFaint: Color(0xFF4D5165),
  colorBorder: Color(0x29A9B1D6),
  colorBorderStrong: Color(0x33A9B1D6),
  colorBorderMuted: Color(0xFF505469),
  colorOnAccent: Color(0xFF1A1B26),
  colorSurfaceGrouped: Color(0xFF23242F),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.5,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF7AA2F7),
  progressGradientTo: Color(0xFFBAD0FD),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorDanger: Colors.redDark,
  colorPrimary: Colors.omarchyTokyoNightDark,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 600,
  controlColorFilledSurfacePressedShade: 600,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `omarchy-anduril-bluechip-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyAndurilBluechipLight = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF44AD78),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFFE4E5E3),
  colorSurface: Color(0xFFF6F6F4),
  colorSurfaceMuted: Color(0xFFEEEFED),
  colorSurfaceSunken: Color(0xFFD8D8D7),
  colorSurfaceSubtle: Color(0x0F0A0B0C),
  colorSurfaceInset: Color(0xFFE6E6E5),
  colorSurfaceRaised: Color(0xFFF6F6F4),
  colorSurfaceOverlay: Color(0xFFF6F6F4),
  colorSurfaceChrome: Color(0xFFEEEFED),
  colorSurfaceColumn: Color(0xFFF1F1F0),
  colorContent: Color(0xFF0A0B0C),
  colorContentSecondary: Color(0xFF343536),
  colorContentNav: Color(0xFF4C4D4D),
  colorContentMuted: Color(0xFF5F6060),
  colorContentSubtle: Color(0xFF808180),
  colorContentFaint: Color(0xFFA1A1A0),
  colorBorder: Color(0x210A0B0C),
  colorBorderStrong: Color(0x2B0A0B0C),
  colorBorderMuted: Color(0xFF9C9D9C),
  colorOnAccent: Color(0xFFF6F6F4),
  colorSurfaceGrouped: Color(0xFFF4F4F2),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.45,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF264C9E),
  progressGradientTo: Color(0xFF95B5F5),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorPrimary: Colors.omarchyAndurilBluechipLight,
);

/// The `omarchy-anduril-bluechip-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyAndurilBluechipDark = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF030304),
  colorSurface: Color(0xFF0A0B0C),
  colorSurfaceMuted: Color(0xFF131414),
  colorSurfaceSunken: Color(0xFF212222),
  colorSurfaceSubtle: Color(0x13D6D4CD),
  colorSurfaceInset: Color(0xFF191A1A),
  colorSurfaceRaised: Color(0xFF373736),
  colorSurfaceOverlay: Color(0xFF131414),
  colorSurfaceChrome: Color(0xFF131414),
  colorSurfaceColumn: Color(0xFF050506),
  colorContent: Color(0xFFD6D4CD),
  colorContentSecondary: Color(0xFFB1B0AA),
  colorContentNav: Color(0xFF9D9C97),
  colorContentMuted: Color(0xFF8D8C88),
  colorContentSubtle: Color(0xFF70706D),
  colorContentFaint: Color(0xFF535351),
  colorBorder: Color(0x29D6D4CD),
  colorBorderStrong: Color(0x33D6D4CD),
  colorBorderMuted: Color(0xFF585755),
  colorOnAccent: Color(0xFF0A0B0C),
  colorSurfaceGrouped: Color(0xFF141516),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.5,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF3D7BFF),
  progressGradientTo: Color(0xFFA0C1FF),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorDanger: Colors.redDark,
  colorPrimary: Colors.omarchyAndurilBluechipDark,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 600,
  controlColorFilledSurfacePressedShade: 600,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `omarchy-catppuccin-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyCatppuccinLight = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF44AD78),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFFE3E4EC),
  colorSurface: Color(0xFFF4F6FD),
  colorSurfaceMuted: Color(0xFFEDEEF6),
  colorSurfaceSunken: Color(0xFFD6D8E0),
  colorSurfaceSubtle: Color(0x0F1E1E2E),
  colorSurfaceInset: Color(0xFFE4E6EE),
  colorSurfaceRaised: Color(0xFFF4F6FD),
  colorSurfaceOverlay: Color(0xFFF4F6FD),
  colorSurfaceChrome: Color(0xFFEDEEF6),
  colorSurfaceColumn: Color(0xFFF0F1F9),
  colorContent: Color(0xFF1E1E2E),
  colorContentSecondary: Color(0xFF454553),
  colorContentNav: Color(0xFF5A5A68),
  colorContentMuted: Color(0xFF6B6C79),
  colorContentSubtle: Color(0xFF898A96),
  colorContentFaint: Color(0xFFA7A8B2),
  colorBorder: Color(0x211E1E2E),
  colorBorderStrong: Color(0x2B1E1E2E),
  colorBorderMuted: Color(0xFFA3A4AE),
  colorOnAccent: Color(0xFFF4F6FD),
  colorSurfaceGrouped: Color(0xFFF2F4FB),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.45,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF55709B),
  progressGradientTo: Color(0xFFAEC3E5),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorPrimary: Colors.omarchyCatppuccinLight,
);

/// The `omarchy-catppuccin-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyCatppuccinDark = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF1A1A29),
  colorSurface: Color(0xFF1E1E2E),
  colorSurfaceMuted: Color(0xFF242535),
  colorSurfaceSunken: Color(0xFF323445),
  colorSurfaceSubtle: Color(0x12CDD6F4),
  colorSurfaceInset: Color(0xFF2A2B3B),
  colorSurfaceRaised: Color(0xFF484A5E),
  colorSurfaceOverlay: Color(0xFF242535),
  colorSurfaceChrome: Color(0xFF242535),
  colorSurfaceColumn: Color(0xFF1B1B2A),
  colorContent: Color(0xFFCDD6F4),
  colorContentSecondary: Color(0xFFAEB5D0),
  colorContentNav: Color(0xFF9CA2BD),
  colorContentMuted: Color(0xFF8E94AD),
  colorContentSubtle: Color(0xFF767A91),
  colorContentFaint: Color(0xFF5D6075),
  colorBorder: Color(0x29CDD6F4),
  colorBorderStrong: Color(0x33CDD6F4),
  colorBorderMuted: Color(0xFF616479),
  colorOnAccent: Color(0xFF1E1E2E),
  colorSurfaceGrouped: Color(0xFF272736),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.5,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF89B4FA),
  progressGradientTo: Color(0xFFC1D8FD),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorDanger: Colors.redDark,
  colorPrimary: Colors.omarchyCatppuccinDark,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 600,
  controlColorFilledSurfacePressedShade: 600,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `omarchy-catppuccin-latte-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyCatppuccinLatteLight = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF44AD78),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFFDDDFE6),
  colorSurface: Color(0xFFEFF1F5),
  colorSurfaceMuted: Color(0xFFE7E9EF),
  colorSurfaceSunken: Color(0xFFD0D3DB),
  colorSurfaceSubtle: Color(0x144C4F69),
  colorSurfaceInset: Color(0xFFDFE1E8),
  colorSurfaceRaised: Color(0xFFEFF1F5),
  colorSurfaceOverlay: Color(0xFFEFF1F5),
  colorSurfaceChrome: Color(0xFFE7E9EF),
  colorSurfaceColumn: Color(0xFFEAECF1),
  colorContent: Color(0xFF4C4F69),
  colorContentSecondary: Color(0xFF686B81),
  colorContentNav: Color(0xFF686B81),
  colorContentMuted: Color(0xFF686B81),
  colorContentSubtle: Color(0xFF9EA0AF),
  colorContentFaint: Color(0xFFB4B7C3),
  colorBorder: Color(0x214C4F69),
  colorBorderStrong: Color(0x2B4C4F69),
  colorBorderMuted: Color(0xFFB1B3C0),
  colorOnAccent: Color(0xFFEFF1F5),
  colorSurfaceGrouped: Color(0xFFEDEFF3),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.45,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF1E66F5),
  progressGradientTo: Color(0xFFA7C5FB),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorPrimary: Colors.omarchyCatppuccinLatteLight,
);

/// The `omarchy-catppuccin-latte-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyCatppuccinLatteDark = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF1E2029),
  colorSurface: Color(0xFF22242F),
  colorSurfaceMuted: Color(0xFF292B35),
  colorSurfaceSunken: Color(0xFF383A44),
  colorSurfaceSubtle: Color(0x12EFF1F5),
  colorSurfaceInset: Color(0xFF2F313B),
  colorSurfaceRaised: Color(0xFF4F515A),
  colorSurfaceOverlay: Color(0xFF292B35),
  colorSurfaceChrome: Color(0xFF292B35),
  colorSurfaceColumn: Color(0xFF1F212A),
  colorContent: Color(0xFFEFF1F5),
  colorContentSecondary: Color(0xFFCACCD1),
  colorContentNav: Color(0xFFB6B8BE),
  colorContentMuted: Color(0xFFA5A7AE),
  colorContentSubtle: Color(0xFF898B92),
  colorContentFaint: Color(0xFF6C6E76),
  colorBorder: Color(0x29EFF1F5),
  colorBorderStrong: Color(0x33EFF1F5),
  colorBorderMuted: Color(0xFF70727A),
  colorOnAccent: Color(0xFF22242F),
  colorSurfaceGrouped: Color(0xFF2B2D37),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.5,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF74A0F9),
  progressGradientTo: Color(0xFFB7CFFE),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorDanger: Colors.redDark,
  colorPrimary: Colors.omarchyCatppuccinLatteDark,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 600,
  controlColorFilledSurfacePressedShade: 600,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `omarchy-ethereal-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyEtherealLight = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF44AD78),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFFECE3DE),
  colorSurface: Color(0xFFFFF4ED),
  colorSurfaceMuted: Color(0xFFF7EDE6),
  colorSurfaceSunken: Color(0xFFDFD6D3),
  colorSurfaceSubtle: Color(0x0F060B1E),
  colorSurfaceInset: Color(0xFFEEE4DF),
  colorSurfaceRaised: Color(0xFFFFF4ED),
  colorSurfaceOverlay: Color(0xFFFFF4ED),
  colorSurfaceChrome: Color(0xFFF7EDE6),
  colorSurfaceColumn: Color(0xFFFAEFE9),
  colorContent: Color(0xFF060B1E),
  colorContentSecondary: Color(0xFF333543),
  colorContentNav: Color(0xFF4C4C58),
  colorContentMuted: Color(0xFF605F69),
  colorContentSubtle: Color(0xFF838086),
  colorContentFaint: Color(0xFFA5A0A2),
  colorBorder: Color(0x21060B1E),
  colorBorderStrong: Color(0x2B060B1E),
  colorBorderMuted: Color(0xFFA09B9E),
  colorOnAccent: Color(0xFFFFF4ED),
  colorSurfaceGrouped: Color(0xFFFDF2EB),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.45,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF4E5187),
  progressGradientTo: Color(0xFFB0B4DF),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorPrimary: Colors.omarchyEtherealLight,
);

/// The `omarchy-ethereal-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyEtherealDark = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF02050C),
  colorSurface: Color(0xFF060B1E),
  colorSurfaceMuted: Color(0xFF111324),
  colorSurfaceSunken: Color(0xFF22212E),
  colorSurfaceSubtle: Color(0x12FFCEAD),
  colorSurfaceInset: Color(0xFF181929),
  colorSurfaceRaised: Color(0xFF3C363D),
  colorSurfaceOverlay: Color(0xFF111324),
  colorSurfaceChrome: Color(0xFF111324),
  colorSurfaceColumn: Color(0xFF040612),
  colorContent: Color(0xFFFFCEAD),
  colorContentSecondary: Color(0xFFD2AB93),
  colorContentNav: Color(0xFFB99785),
  colorContentMuted: Color(0xFFA5887A),
  colorContentSubtle: Color(0xFF836D66),
  colorContentFaint: Color(0xFF605151),
  colorBorder: Color(0x29FFCEAD),
  colorBorderStrong: Color(0x33FFCEAD),
  colorBorderMuted: Color(0xFF655554),
  colorOnAccent: Color(0xFF060B1E),
  colorSurfaceGrouped: Color(0xFF101527),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.5,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF7D82D9),
  progressGradientTo: Color(0xFFB8BEFF),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorDanger: Colors.redDark,
  colorPrimary: Colors.omarchyEtherealDark,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 600,
  controlColorFilledSurfacePressedShade: 600,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `omarchy-everforest-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyEverforestLight = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF44AD78),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFFE3E1DC),
  colorSurface: Color(0xFFF5F2EC),
  colorSurfaceMuted: Color(0xFFEDEBE5),
  colorSurfaceSunken: Color(0xFFD6D4D0),
  colorSurfaceSubtle: Color(0x112D353B),
  colorSurfaceInset: Color(0xFFE5E2DD),
  colorSurfaceRaised: Color(0xFFF5F2EC),
  colorSurfaceOverlay: Color(0xFFF5F2EC),
  colorSurfaceChrome: Color(0xFFEDEBE5),
  colorSurfaceColumn: Color(0xFFF0EDE8),
  colorContent: Color(0xFF2D353B),
  colorContentSecondary: Color(0xFF51575B),
  colorContentNav: Color(0xFF656A6D),
  colorContentMuted: Color(0xFF696E70),
  colorContentSubtle: Color(0xFF919394),
  colorContentFaint: Color(0xFFADAEAC),
  colorBorder: Color(0x212D353B),
  colorBorderStrong: Color(0x2B2D353B),
  colorBorderMuted: Color(0xFFA9AAA9),
  colorOnAccent: Color(0xFFF5F2EC),
  colorSurfaceGrouped: Color(0xFFF3F0EA),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.45,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF4F746F),
  progressGradientTo: Color(0xFFACC7C3),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorPrimary: Colors.omarchyEverforestLight,
);

/// The `omarchy-everforest-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyEverforestDark = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF293036),
  colorSurface: Color(0xFF2D353B),
  colorSurfaceMuted: Color(0xFF343C40),
  colorSurfaceSunken: Color(0xFF474C4C),
  colorSurfaceSubtle: Color(0x16D3C6AA),
  colorSurfaceInset: Color(0xFF3C4345),
  colorSurfaceRaised: Color(0xFF62635E),
  colorSurfaceOverlay: Color(0xFF343C40),
  colorSurfaceChrome: Color(0xFF343C40),
  colorSurfaceColumn: Color(0xFF2A3137),
  colorContent: Color(0xFFD3C6AA),
  colorContentSecondary: Color(0xFFB5AC96),
  colorContentNav: Color(0xFFA59D8B),
  colorContentMuted: Color(0xFFA59D8B),
  colorContentSubtle: Color(0xFF807E72),
  colorContentFaint: Color(0xFF696963),
  colorBorder: Color(0x29D3C6AA),
  colorBorderStrong: Color(0x33D3C6AA),
  colorBorderMuted: Color(0xFF6C6C65),
  colorOnAccent: Color(0xFF2D353B),
  colorSurfaceGrouped: Color(0xFF353D43),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.5,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF7FBBB3),
  progressGradientTo: Color(0xFFB5DED8),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorDanger: Colors.redDark,
  colorPrimary: Colors.omarchyEverforestDark,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 600,
  controlColorFilledSurfacePressedShade: 600,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `omarchy-flexoki-light-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyFlexokiLightLight = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF44AD78),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFFEDEADF),
  colorSurface: Color(0xFFFFFCF0),
  colorSurfaceMuted: Color(0xFFF7F5E9),
  colorSurfaceSunken: Color(0xFFE0DED3),
  colorSurfaceSubtle: Color(0x0F100F0F),
  colorSurfaceInset: Color(0xFFEFECE1),
  colorSurfaceRaised: Color(0xFFFFFCF0),
  colorSurfaceOverlay: Color(0xFFFFFCF0),
  colorSurfaceChrome: Color(0xFFF7F5E9),
  colorSurfaceColumn: Color(0xFFFAF7EC),
  colorContent: Color(0xFF100F0F),
  colorContentSecondary: Color(0xFF3B3A38),
  colorContentNav: Color(0xFF53514E),
  colorContentMuted: Color(0xFF666460),
  colorContentSubtle: Color(0xFF888680),
  colorContentFaint: Color(0xFFA9A79F),
  colorBorder: Color(0x21100F0F),
  colorBorderStrong: Color(0x2B100F0F),
  colorBorderMuted: Color(0xFFA4A29B),
  colorOnAccent: Color(0xFFFFFCF0),
  colorSurfaceGrouped: Color(0xFFFDFAEE),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.45,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF205EA6),
  progressGradientTo: Color(0xFF92BEF5),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorPrimary: Colors.omarchyFlexokiLightLight,
);

/// The `omarchy-flexoki-light-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyFlexokiLightDark = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF0E0E0D),
  colorSurface: Color(0xFF070707),
  colorSurfaceMuted: Color(0xFF111110),
  colorSurfaceSunken: Color(0xFF20201E),
  colorSurfaceSubtle: Color(0x12FFFCF0),
  colorSurfaceInset: Color(0xFF181817),
  colorSurfaceRaised: Color(0xFF353532),
  colorSurfaceOverlay: Color(0xFF111110),
  colorSurfaceChrome: Color(0xFF111110),
  colorSurfaceColumn: Color(0xFF010101),
  colorContent: Color(0xFFFFFCF0),
  colorContentSecondary: Color(0xFFD2D0C6),
  colorContentNav: Color(0xFFBAB7AF),
  colorContentMuted: Color(0xFFA6A49C),
  colorContentSubtle: Color(0xFF83827C),
  colorContentFaint: Color(0xFF605F5B),
  colorBorder: Color(0x29FFFCF0),
  colorBorderStrong: Color(0x33FFFCF0),
  colorBorderMuted: Color(0xFF656460),
  colorOnAccent: Color(0xFF070707),
  colorSurfaceGrouped: Color(0xFF111111),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.5,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF759BC8),
  progressGradientTo: Color(0xFFB1CDEE),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorDanger: Colors.redDark,
  colorPrimary: Colors.omarchyFlexokiLightDark,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 600,
  controlColorFilledSurfacePressedShade: 600,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `omarchy-gruvbox-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyGruvboxLight = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF44AD78),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFFE4E0D8),
  colorSurface: Color(0xFFF6F1E8),
  colorSurfaceMuted: Color(0xFFEEEAE1),
  colorSurfaceSunken: Color(0xFFD8D3CC),
  colorSurfaceSubtle: Color(0x10282828),
  colorSurfaceInset: Color(0xFFE6E1D9),
  colorSurfaceRaised: Color(0xFFF6F1E8),
  colorSurfaceOverlay: Color(0xFFF6F1E8),
  colorSurfaceChrome: Color(0xFFEEEAE1),
  colorSurfaceColumn: Color(0xFFF1ECE4),
  colorContent: Color(0xFF282828),
  colorContentSecondary: Color(0xFF4D4C4B),
  colorContentNav: Color(0xFF62605E),
  colorContentMuted: Color(0xFF6E6C69),
  colorContentSubtle: Color(0xFF8F8D88),
  colorContentFaint: Color(0xFFACA9A3),
  colorBorder: Color(0x21282828),
  colorBorderStrong: Color(0x2B282828),
  colorBorderMuted: Color(0xFFA8A59F),
  colorOnAccent: Color(0xFFF6F1E8),
  colorSurfaceGrouped: Color(0xFFF4EFE6),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.45,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF4E6C65),
  progressGradientTo: Color(0xFFADC3BE),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorPrimary: Colors.omarchyGruvboxLight,
);

/// The `omarchy-gruvbox-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyGruvboxDark = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF232323),
  colorSurface: Color(0xFF282828),
  colorSurfaceMuted: Color(0xFF2F2F2D),
  colorSurfaceSunken: Color(0xFF413E38),
  colorSurfaceSubtle: Color(0x14D4BE98),
  colorSurfaceInset: Color(0xFF363531),
  colorSurfaceRaised: Color(0xFF5B5549),
  colorSurfaceOverlay: Color(0xFF2F2F2D),
  colorSurfaceChrome: Color(0xFF2F2F2D),
  colorSurfaceColumn: Color(0xFF242424),
  colorContent: Color(0xFFD4BE98),
  colorContentSecondary: Color(0xFFB5A384),
  colorContentNav: Color(0xFFA49479),
  colorContentMuted: Color(0xFF9D8E74),
  colorContentSubtle: Color(0xFF7E7360),
  colorContentFaint: Color(0xFF665E50),
  colorBorder: Color(0x29D4BE98),
  colorBorderStrong: Color(0x33D4BE98),
  colorBorderMuted: Color(0xFF696153),
  colorOnAccent: Color(0xFF282828),
  colorSurfaceGrouped: Color(0xFF313131),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.5,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF7DAEA3),
  progressGradientTo: Color(0xFFB5D8CF),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorDanger: Colors.redDark,
  colorPrimary: Colors.omarchyGruvboxDark,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 600,
  controlColorFilledSurfacePressedShade: 600,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `omarchy-hackerman-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyHackermanLight = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF44AD78),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFFE7EBEE),
  colorSurface: Color(0xFFF8FDFF),
  colorSurfaceMuted: Color(0xFFF1F5F8),
  colorSurfaceSunken: Color(0xFFDADEE2),
  colorSurfaceSubtle: Color(0x0F0B0C16),
  colorSurfaceInset: Color(0xFFE8EDF0),
  colorSurfaceRaised: Color(0xFFF8FDFF),
  colorSurfaceOverlay: Color(0xFFF8FDFF),
  colorSurfaceChrome: Color(0xFFF1F5F8),
  colorSurfaceColumn: Color(0xFFF4F8FB),
  colorContent: Color(0xFF0B0C16),
  colorContentSecondary: Color(0xFF363740),
  colorContentNav: Color(0xFF4D4F57),
  colorContentMuted: Color(0xFF60636A),
  colorContentSubtle: Color(0xFF82858B),
  colorContentFaint: Color(0xFFA3A6AB),
  colorBorder: Color(0x210B0C16),
  colorBorderStrong: Color(0x2B0B0C16),
  colorBorderMuted: Color(0xFF9EA1A6),
  colorOnAccent: Color(0xFFF8FDFF),
  colorSurfaceGrouped: Color(0xFFF6FBFD),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.45,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF519C61),
  progressGradientTo: Color(0xFFA8DCB0),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorPrimary: Colors.omarchyHackermanLight,
);

/// The `omarchy-hackerman-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyHackermanDark = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF05050A),
  colorSurface: Color(0xFF0B0C16),
  colorSurfaceMuted: Color(0xFF13141E),
  colorSurfaceSunken: Color(0xFF1F232C),
  colorSurfaceSubtle: Color(0x12DDF7FF),
  colorSurfaceInset: Color(0xFF181B24),
  colorSurfaceRaised: Color(0xFF333942),
  colorSurfaceOverlay: Color(0xFF13141E),
  colorSurfaceChrome: Color(0xFF13141E),
  colorSurfaceColumn: Color(0xFF06070D),
  colorContent: Color(0xFFDDF7FF),
  colorContentSecondary: Color(0xFFB7CDD5),
  colorContentNav: Color(0xFFA2B5BE),
  colorContentMuted: Color(0xFF91A2AB),
  colorContentSubtle: Color(0xFF74828B),
  colorContentFaint: Color(0xFF57616A),
  colorBorder: Color(0x29DDF7FF),
  colorBorderStrong: Color(0x33DDF7FF),
  colorBorderMuted: Color(0xFF5B656F),
  colorOnAccent: Color(0xFF0B0C16),
  colorSurfaceGrouped: Color(0xFF15161F),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.5,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF82FB9C),
  progressGradientTo: Color(0xFFBDFDC7),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorDanger: Colors.redDark,
  colorPrimary: Colors.omarchyHackermanDark,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 600,
  controlColorFilledSurfacePressedShade: 600,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `omarchy-jade-horse-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyJadeHorseLight = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF44AD78),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFFE6EAE7),
  colorSurface: Color(0xFFF8FBF9),
  colorSurfaceMuted: Color(0xFFF0F4F2),
  colorSurfaceSunken: Color(0xFFD8DDDB),
  colorSurfaceSubtle: Color(0x0F142620),
  colorSurfaceInset: Color(0xFFE7EBE9),
  colorSurfaceRaised: Color(0xFFF8FBF9),
  colorSurfaceOverlay: Color(0xFFF8FBF9),
  colorSurfaceChrome: Color(0xFFF0F4F2),
  colorSurfaceColumn: Color(0xFFF3F6F4),
  colorContent: Color(0xFF142620),
  colorContentSecondary: Color(0xFF3D4C47),
  colorContentNav: Color(0xFF54625D),
  colorContentMuted: Color(0xFF66736E),
  colorContentSubtle: Color(0xFF86918D),
  colorContentFaint: Color(0xFFA6AEAB),
  colorBorder: Color(0x21142620),
  colorBorderStrong: Color(0x2B142620),
  colorBorderMuted: Color(0xFFA1AAA7),
  colorOnAccent: Color(0xFFF8FBF9),
  colorSurfaceGrouped: Color(0xFFF6F9F7),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.45,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF567E6E),
  progressGradientTo: Color(0xFFAFCCBF),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorPrimary: Colors.omarchyJadeHorseLight,
);

/// The `omarchy-jade-horse-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyJadeHorseDark = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF12211C),
  colorSurface: Color(0xFF142620),
  colorSurfaceMuted: Color(0xFF1B2D26),
  colorSurfaceSunken: Color(0xFF2A3C35),
  colorSurfaceSubtle: Color(0x12DFEDE5),
  colorSurfaceInset: Color(0xFF21332C),
  colorSurfaceRaised: Color(0xFF41534C),
  colorSurfaceOverlay: Color(0xFF1B2D26),
  colorSurfaceChrome: Color(0xFF1B2D26),
  colorSurfaceColumn: Color(0xFF12221D),
  colorContent: Color(0xFFDFEDE5),
  colorContentSecondary: Color(0xFFBAC9C2),
  colorContentNav: Color(0xFFA6B5AE),
  colorContentMuted: Color(0xFF96A59E),
  colorContentSubtle: Color(0xFF7A8A83),
  colorContentFaint: Color(0xFF5D6E67),
  colorBorder: Color(0x29DFEDE5),
  colorBorderStrong: Color(0x33DFEDE5),
  colorBorderMuted: Color(0xFF61726B),
  colorOnAccent: Color(0xFF142620),
  colorSurfaceGrouped: Color(0xFF1D2F29),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.5,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF8BCBB1),
  progressGradientTo: Color(0xFFBAE7D4),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorDanger: Colors.redDark,
  colorPrimary: Colors.omarchyJadeHorseDark,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 600,
  controlColorFilledSurfacePressedShade: 600,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `omarchy-kanagawa-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyKanagawaLight = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF44AD78),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFFE5E4E0),
  colorSurface: Color(0xFFF7F6F0),
  colorSurfaceMuted: Color(0xFFEFEFE9),
  colorSurfaceSunken: Color(0xFFD8D8D4),
  colorSurfaceSubtle: Color(0x0F1F1F28),
  colorSurfaceInset: Color(0xFFE7E6E2),
  colorSurfaceRaised: Color(0xFFF7F6F0),
  colorSurfaceOverlay: Color(0xFFF7F6F0),
  colorSurfaceChrome: Color(0xFFEFEFE9),
  colorSurfaceColumn: Color(0xFFF2F1EC),
  colorContent: Color(0xFF1F1F28),
  colorContentSecondary: Color(0xFF46464C),
  colorContentNav: Color(0xFF5B5B60),
  colorContentMuted: Color(0xFF6D6C70),
  colorContentSubtle: Color(0xFF8B8B8C),
  colorContentFaint: Color(0xFFA9A9A8),
  colorBorder: Color(0x211F1F28),
  colorBorderStrong: Color(0x2B1F1F28),
  colorBorderMuted: Color(0xFFA5A4A4),
  colorOnAccent: Color(0xFFF7F6F0),
  colorSurfaceGrouped: Color(0xFFF5F4EE),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.45,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF888573),
  progressGradientTo: Color(0xFFCDCBBE),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorPrimary: Colors.omarchyKanagawaLight,
);

/// The `omarchy-kanagawa-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyKanagawaDark = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF1B1B23),
  colorSurface: Color(0xFF1F1F28),
  colorSurfaceMuted: Color(0xFF26262D),
  colorSurfaceSunken: Color(0xFF353539),
  colorSurfaceSubtle: Color(0x12DCD7BA),
  colorSurfaceInset: Color(0xFF2C2C32),
  colorSurfaceRaised: Color(0xFF4D4C4B),
  colorSurfaceOverlay: Color(0xFF26262D),
  colorSurfaceChrome: Color(0xFF26262D),
  colorSurfaceColumn: Color(0xFF1C1C24),
  colorContent: Color(0xFFDCD7BA),
  colorContentSecondary: Color(0xFFBAB6A0),
  colorContentNav: Color(0xFFA7A391),
  colorContentMuted: Color(0xFF989585),
  colorContentSubtle: Color(0xFF7E7B71),
  colorContentFaint: Color(0xFF63615D),
  colorBorder: Color(0x29DCD7BA),
  colorBorderStrong: Color(0x33DCD7BA),
  colorBorderMuted: Color(0xFF67655F),
  colorOnAccent: Color(0xFF1F1F28),
  colorSurfaceGrouped: Color(0xFF282831),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.5,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFFDCD7BA),
  progressGradientTo: Color(0xFFECE8D4),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorDanger: Colors.redDark,
  colorPrimary: Colors.omarchyKanagawaDark,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 600,
  controlColorFilledSurfacePressedShade: 600,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `omarchy-last-horizon-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyLastHorizonLight = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF44AD78),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFFEDECED),
  colorSurface: Color(0xFFFEFEFE),
  colorSurfaceMuted: Color(0xFFF7F6F7),
  colorSurfaceSunken: Color(0xFFE0DFE0),
  colorSurfaceSubtle: Color(0x0F0C0B0C),
  colorSurfaceInset: Color(0xFFEEEEEE),
  colorSurfaceRaised: Color(0xFFFEFEFE),
  colorSurfaceOverlay: Color(0xFFFEFEFE),
  colorSurfaceChrome: Color(0xFFF7F6F7),
  colorSurfaceColumn: Color(0xFFFAF9FA),
  colorContent: Color(0xFF0C0B0C),
  colorContentSecondary: Color(0xFF383738),
  colorContentNav: Color(0xFF504F50),
  colorContentMuted: Color(0xFF636263),
  colorContentSubtle: Color(0xFF858485),
  colorContentFaint: Color(0xFFA7A7A7),
  colorBorder: Color(0x210C0B0C),
  colorBorderStrong: Color(0x2B0C0B0C),
  colorBorderMuted: Color(0xFFA2A2A2),
  colorOnAccent: Color(0xFFFEFEFE),
  colorSurfaceGrouped: Color(0xFFFCFCFC),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.45,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF705E59),
  progressGradientTo: Color(0xFFC7B9B5),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorPrimary: Colors.omarchyLastHorizonLight,
);

/// The `omarchy-last-horizon-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyLastHorizonDark = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF040404),
  colorSurface: Color(0xFF0C0B0C),
  colorSurfaceMuted: Color(0xFF141414),
  colorSurfaceSunken: Color(0xFF222222),
  colorSurfaceSubtle: Color(0x12FAFCFB),
  colorSurfaceInset: Color(0xFF1A1A1A),
  colorSurfaceRaised: Color(0xFF383738),
  colorSurfaceOverlay: Color(0xFF141414),
  colorSurfaceChrome: Color(0xFF141414),
  colorSurfaceColumn: Color(0xFF060506),
  colorContent: Color(0xFFFAFCFB),
  colorContentSecondary: Color(0xFFCFD1D0),
  colorContentNav: Color(0xFFB7B9B8),
  colorContentMuted: Color(0xFFA4A5A5),
  colorContentSubtle: Color(0xFF838484),
  colorContentFaint: Color(0xFF626262),
  colorBorder: Color(0x29FAFCFB),
  colorBorderStrong: Color(0x33FAFCFB),
  colorBorderMuted: Color(0xFF666767),
  colorOnAccent: Color(0xFF0C0B0C),
  colorSurfaceGrouped: Color(0xFF161516),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.5,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFFB59790),
  progressGradientTo: Color(0xFFDEC8C2),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorDanger: Colors.redDark,
  colorPrimary: Colors.omarchyLastHorizonDark,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 600,
  controlColorFilledSurfacePressedShade: 600,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `omarchy-lumon-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyLumonLight = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF44AD78),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFFE4E8EA),
  colorSurface: Color(0xFFF6F9FB),
  colorSurfaceMuted: Color(0xFFEEF2F4),
  colorSurfaceSunken: Color(0xFFD7DBDE),
  colorSurfaceSubtle: Color(0x0F16242D),
  colorSurfaceInset: Color(0xFFE6E9EC),
  colorSurfaceRaised: Color(0xFFF6F9FB),
  colorSurfaceOverlay: Color(0xFFF6F9FB),
  colorSurfaceChrome: Color(0xFFEEF2F4),
  colorSurfaceColumn: Color(0xFFF1F4F7),
  colorContent: Color(0xFF16242D),
  colorContentSecondary: Color(0xFF3E4A52),
  colorContentNav: Color(0xFF556067),
  colorContentMuted: Color(0xFF677177),
  colorContentSubtle: Color(0xFF868F94),
  colorContentFaint: Color(0xFFA5ACB1),
  colorBorder: Color(0x2116242D),
  colorBorderStrong: Color(0x2B16242D),
  colorBorderMuted: Color(0xFFA1A8AD),
  colorOnAccent: Color(0xFFF6F9FB),
  colorSurfaceGrouped: Color(0xFFF4F7F9),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.45,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF567D92),
  progressGradientTo: Color(0xFFAECADA),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorPrimary: Colors.omarchyLumonLight,
);

/// The `omarchy-lumon-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyLumonDark = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF131F27),
  colorSurface: Color(0xFF16242D),
  colorSurfaceMuted: Color(0xFF1D2B34),
  colorSurfaceSunken: Color(0xFF2C3A43),
  colorSurfaceSubtle: Color(0x12D6E2EE),
  colorSurfaceInset: Color(0xFF23313A),
  colorSurfaceRaised: Color(0xFF43515A),
  colorSurfaceOverlay: Color(0xFF1D2B34),
  colorSurfaceChrome: Color(0xFF1D2B34),
  colorSurfaceColumn: Color(0xFF142029),
  colorContent: Color(0xFFD6E2EE),
  colorContentSecondary: Color(0xFFB3C0CB),
  colorContentNav: Color(0xFFA0ADB8),
  colorContentMuted: Color(0xFF919EA9),
  colorContentSubtle: Color(0xFF76838E),
  colorContentFaint: Color(0xFF5B6872),
  colorBorder: Color(0x29D6E2EE),
  colorBorderStrong: Color(0x33D6E2EE),
  colorBorderMuted: Color(0xFF5F6C76),
  colorOnAccent: Color(0xFF16242D),
  colorSurfaceGrouped: Color(0xFF1F2D35),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.5,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF8BC9EB),
  progressGradientTo: Color(0xFFB9E4FC),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorDanger: Colors.redDark,
  colorPrimary: Colors.omarchyLumonDark,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 600,
  controlColorFilledSurfacePressedShade: 600,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `omarchy-lupine-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyLupineLight = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF44AD78),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFFE8E8E8),
  colorSurface: Color(0xFFFAFAFA),
  colorSurfaceMuted: Color(0xFFF2F2F2),
  colorSurfaceSunken: Color(0xFFDCDCDC),
  colorSurfaceSubtle: Color(0x0F212121),
  colorSurfaceInset: Color(0xFFEAEAEA),
  colorSurfaceRaised: Color(0xFFFAFAFA),
  colorSurfaceOverlay: Color(0xFFFAFAFA),
  colorSurfaceChrome: Color(0xFFF2F2F2),
  colorSurfaceColumn: Color(0xFFF5F5F5),
  colorContent: Color(0xFF212121),
  colorContentSecondary: Color(0xFF484848),
  colorContentNav: Color(0xFF5E5E5E),
  colorContentMuted: Color(0xFF6F6F6F),
  colorContentSubtle: Color(0xFF8E8E8E),
  colorContentFaint: Color(0xFFACACAC),
  colorBorder: Color(0x21212121),
  colorBorderStrong: Color(0x2B212121),
  colorBorderMuted: Color(0xFFA8A8A8),
  colorOnAccent: Color(0xFFFAFAFA),
  colorSurfaceGrouped: Color(0xFFF8F8F8),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.45,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF3264EB),
  progressGradientTo: Color(0xFFA7C3FD),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorPrimary: Colors.omarchyLupineLight,
);

/// The `omarchy-lupine-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyLupineDark = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF080808),
  colorSurface: Color(0xFF0F0F0F),
  colorSurfaceMuted: Color(0xFF171717),
  colorSurfaceSunken: Color(0xFF252525),
  colorSurfaceSubtle: Color(0x12FAFAFA),
  colorSurfaceInset: Color(0xFF1D1D1D),
  colorSurfaceRaised: Color(0xFF3A3A3A),
  colorSurfaceOverlay: Color(0xFF171717),
  colorSurfaceChrome: Color(0xFF171717),
  colorSurfaceColumn: Color(0xFF0A0A0A),
  colorContent: Color(0xFFFAFAFA),
  colorContentSecondary: Color(0xFFD0D0D0),
  colorContentNav: Color(0xFFB8B8B8),
  colorContentMuted: Color(0xFFA5A5A5),
  colorContentSubtle: Color(0xFF848484),
  colorContentFaint: Color(0xFF646464),
  colorBorder: Color(0x29FAFAFA),
  colorBorderStrong: Color(0x33FAFAFA),
  colorBorderMuted: Color(0xFF686868),
  colorOnAccent: Color(0xFF0F0F0F),
  colorSurfaceGrouped: Color(0xFF191919),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.5,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF809FF3),
  progressGradientTo: Color(0xFFBDCFFB),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorDanger: Colors.redDark,
  colorPrimary: Colors.omarchyLupineDark,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 600,
  controlColorFilledSurfacePressedShade: 600,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `omarchy-matte-black-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyMatteBlackLight = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF44AD78),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFFDFDFDF),
  colorSurface: Color(0xFFF1F1F1),
  colorSurfaceMuted: Color(0xFFE9E9E9),
  colorSurfaceSunken: Color(0xFFD3D3D3),
  colorSurfaceSubtle: Color(0x0F121212),
  colorSurfaceInset: Color(0xFFE1E1E1),
  colorSurfaceRaised: Color(0xFFF1F1F1),
  colorSurfaceOverlay: Color(0xFFF1F1F1),
  colorSurfaceChrome: Color(0xFFE9E9E9),
  colorSurfaceColumn: Color(0xFFECECEC),
  colorContent: Color(0xFF121212),
  colorContentSecondary: Color(0xFF3A3A3A),
  colorContentNav: Color(0xFF505050),
  colorContentMuted: Color(0xFF626262),
  colorContentSubtle: Color(0xFF828282),
  colorContentFaint: Color(0xFFA1A1A1),
  colorBorder: Color(0x21121212),
  colorBorderStrong: Color(0x2B121212),
  colorBorderMuted: Color(0xFF9C9C9C),
  colorOnAccent: Color(0xFFF1F1F1),
  colorSurfaceGrouped: Color(0xFFEFEFEF),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.45,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF8F5808),
  progressGradientTo: Color(0xFFE0B589),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorPrimary: Colors.omarchyMatteBlackLight,
);

/// The `omarchy-matte-black-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyMatteBlackDark = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF0C0C0C),
  colorSurface: Color(0xFF121212),
  colorSurfaceMuted: Color(0xFF191919),
  colorSurfaceSunken: Color(0xFF272727),
  colorSurfaceSubtle: Color(0x12BEBEBE),
  colorSurfaceInset: Color(0xFF1F1F1F),
  colorSurfaceRaised: Color(0xFF3D3D3D),
  colorSurfaceOverlay: Color(0xFF191919),
  colorSurfaceChrome: Color(0xFF191919),
  colorSurfaceColumn: Color(0xFF0D0D0D),
  colorContent: Color(0xFFBEBEBE),
  colorContentSecondary: Color(0xFF9F9F9F),
  colorContentNav: Color(0xFF8E8E8E),
  colorContentMuted: Color(0xFF808080),
  colorContentSubtle: Color(0xFF686868),
  colorContentFaint: Color(0xFF505050),
  colorBorder: Color(0x29BEBEBE),
  colorBorderStrong: Color(0x33BEBEBE),
  colorBorderMuted: Color(0xFF535353),
  colorOnAccent: Color(0xFF121212),
  colorSurfaceGrouped: Color(0xFF1B1B1B),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.5,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFFE68E0D),
  progressGradientTo: Color(0xFFFDC489),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorDanger: Colors.redDark,
  colorPrimary: Colors.omarchyMatteBlackDark,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 600,
  controlColorFilledSurfacePressedShade: 600,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `omarchy-miasma-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyMiasmaLight = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF44AD78),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFFE0E0DD),
  colorSurface: Color(0xFFF2F2EE),
  colorSurfaceMuted: Color(0xFFEAEAE7),
  colorSurfaceSunken: Color(0xFFD4D4D1),
  colorSurfaceSubtle: Color(0x10222222),
  colorSurfaceInset: Color(0xFFE2E2DF),
  colorSurfaceRaised: Color(0xFFF2F2EE),
  colorSurfaceOverlay: Color(0xFFF2F2EE),
  colorSurfaceChrome: Color(0xFFEAEAE7),
  colorSurfaceColumn: Color(0xFFEDEDEA),
  colorContent: Color(0xFF222222),
  colorContentSecondary: Color(0xFF474747),
  colorContentNav: Color(0xFF5C5C5B),
  colorContentMuted: Color(0xFF6D6D6B),
  colorContentSubtle: Color(0xFF8A8A88),
  colorContentFaint: Color(0xFFA7A7A5),
  colorBorder: Color(0x21222222),
  colorBorderStrong: Color(0x2B222222),
  colorBorderMuted: Color(0xFFA3A3A0),
  colorOnAccent: Color(0xFFF2F2EE),
  colorSurfaceGrouped: Color(0xFFF0F0EC),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.45,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF4A512F),
  progressGradientTo: Color(0xFFB1B79D),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorPrimary: Colors.omarchyMiasmaLight,
);

/// The `omarchy-miasma-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyMiasmaDark = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF1D1D1D),
  colorSurface: Color(0xFF222222),
  colorSurfaceMuted: Color(0xFF292928),
  colorSurfaceSunken: Color(0xFF383835),
  colorSurfaceSubtle: Color(0x13C2C2B0),
  colorSurfaceInset: Color(0xFF2F2F2D),
  colorSurfaceRaised: Color(0xFF4F4F49),
  colorSurfaceOverlay: Color(0xFF292928),
  colorSurfaceChrome: Color(0xFF292928),
  colorSurfaceColumn: Color(0xFF1E1E1E),
  colorContent: Color(0xFFC2C2B0),
  colorContentSecondary: Color(0xFFA5A596),
  colorContentNav: Color(0xFF959588),
  colorContentMuted: Color(0xFF8C8C80),
  colorContentSubtle: Color(0xFF727269),
  colorContentFaint: Color(0xFF5C5C55),
  colorBorder: Color(0x29C2C2B0),
  colorBorderStrong: Color(0x33C2C2B0),
  colorBorderMuted: Color(0xFF5F5F58),
  colorOnAccent: Color(0xFF222222),
  colorSurfaceGrouped: Color(0xFF2B2B2B),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.5,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF78824B),
  progressGradientTo: Color(0xFFB9C19A),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorDanger: Colors.redDark,
  colorPrimary: Colors.omarchyMiasmaDark,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 600,
  controlColorFilledSurfacePressedShade: 600,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `omarchy-nord-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyNordLight = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF44AD78),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFFE4E7E9),
  colorSurface: Color(0xFFF6F8FA),
  colorSurfaceMuted: Color(0xFFEEF1F3),
  colorSurfaceSunken: Color(0xFFD7DADE),
  colorSurfaceSubtle: Color(0x112E3440),
  colorSurfaceInset: Color(0xFFE6E8EB),
  colorSurfaceRaised: Color(0xFFF6F8FA),
  colorSurfaceOverlay: Color(0xFFF6F8FA),
  colorSurfaceChrome: Color(0xFFEEF1F3),
  colorSurfaceColumn: Color(0xFFF1F3F6),
  colorContent: Color(0xFF2E3440),
  colorContentSecondary: Color(0xFF525761),
  colorContentNav: Color(0xFF666B74),
  colorContentMuted: Color(0xFF6C717A),
  colorContentSubtle: Color(0xFF92969D),
  colorContentFaint: Color(0xFFAEB1B7),
  colorBorder: Color(0x212E3440),
  colorBorderStrong: Color(0x2B2E3440),
  colorBorderMuted: Color(0xFFAAAEB3),
  colorOnAccent: Color(0xFFF6F8FA),
  colorSurfaceGrouped: Color(0xFFF4F6F8),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.45,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF506478),
  progressGradientTo: Color(0xFFAFBECE),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorPrimary: Colors.omarchyNordLight,
);

/// The `omarchy-nord-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyNordDark = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF2A2F3A),
  colorSurface: Color(0xFF2E3440),
  colorSurfaceMuted: Color(0xFF353B46),
  colorSurfaceSunken: Color(0xFF454B56),
  colorSurfaceSubtle: Color(0x13D8DEE9),
  colorSurfaceInset: Color(0xFF3C424D),
  colorSurfaceRaised: Color(0xFF5D636E),
  colorSurfaceOverlay: Color(0xFF353B46),
  colorSurfaceChrome: Color(0xFF353B46),
  colorSurfaceColumn: Color(0xFF2B303C),
  colorContent: Color(0xFFD8DEE9),
  colorContentSecondary: Color(0xFFB9BFCB),
  colorContentNav: Color(0xFFA8AEBA),
  colorContentMuted: Color(0xFF9BA1AC),
  colorContentSubtle: Color(0xFF838994),
  colorContentFaint: Color(0xFF6B717D),
  colorBorder: Color(0x29D8DEE9),
  colorBorderStrong: Color(0x33D8DEE9),
  colorBorderMuted: Color(0xFF6F7580),
  colorOnAccent: Color(0xFF2E3440),
  colorSurfaceGrouped: Color(0xFF363C48),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.5,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF81A1C1),
  progressGradientTo: Color(0xFFB8CFE7),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorDanger: Colors.redDark,
  colorPrimary: Colors.omarchyNordDark,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 600,
  controlColorFilledSurfacePressedShade: 600,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `omarchy-retro-82-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyRetro82Light = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF44AD78),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFFEAE6DF),
  colorSurface: Color(0xFFFDF7ED),
  colorSurfaceMuted: Color(0xFFF5EFE7),
  colorSurfaceSunken: Color(0xFFDCD9D4),
  colorSurfaceSubtle: Color(0x0F05182E),
  colorSurfaceInset: Color(0xFFECE7E0),
  colorSurfaceRaised: Color(0xFFFDF7ED),
  colorSurfaceOverlay: Color(0xFFFDF7ED),
  colorSurfaceChrome: Color(0xFFF5EFE7),
  colorSurfaceColumn: Color(0xFFF8F2E9),
  colorContent: Color(0xFF05182E),
  colorContentSecondary: Color(0xFF324050),
  colorContentNav: Color(0xFF4A5663),
  colorContentMuted: Color(0xFF5E6873),
  colorContentSubtle: Color(0xFF81888E),
  colorContentFaint: Color(0xFFA4A7A8),
  colorBorder: Color(0x2105182E),
  colorBorderStrong: Color(0x2B05182E),
  colorBorderMuted: Color(0xFF9FA2A4),
  colorOnAccent: Color(0xFFFDF7ED),
  colorSurfaceGrouped: Color(0xFFFBF5EB),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.45,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF9B6940),
  progressGradientTo: Color(0xFFE3BC9E),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorPrimary: Colors.omarchyRetro82Light,
);

/// The `omarchy-retro-82-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyRetro82Dark = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF041425),
  colorSurface: Color(0xFF05182E),
  colorSurfaceMuted: Color(0xFF0D1F32),
  colorSurfaceSunken: Color(0xFF1F2E3C),
  colorSurfaceSubtle: Color(0x12F6DCAC),
  colorSurfaceInset: Color(0xFF142536),
  colorSurfaceRaised: Color(0xFF3A444A),
  colorSurfaceOverlay: Color(0xFF0D1F32),
  colorSurfaceChrome: Color(0xFF0D1F32),
  colorSurfaceColumn: Color(0xFF041528),
  colorContent: Color(0xFFF6DCAC),
  colorContentSecondary: Color(0xFFCBB995),
  colorContentNav: Color(0xFFB3A589),
  colorContentMuted: Color(0xFF9F957F),
  colorContentSubtle: Color(0xFF7E7A6D),
  colorContentFaint: Color(0xFF5C5F5B),
  colorBorder: Color(0x29F6DCAC),
  colorBorderStrong: Color(0x33F6DCAC),
  colorBorderMuted: Color(0xFF61625E),
  colorOnAccent: Color(0xFF05182E),
  colorSurfaceGrouped: Color(0xFF0F2136),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.5,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFFFAA968),
  progressGradientTo: Color(0xFFFDD3B3),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorDanger: Colors.redDark,
  colorPrimary: Colors.omarchyRetro82Dark,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 600,
  controlColorFilledSurfacePressedShade: 600,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `omarchy-ristretto-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyRistrettoLight = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF44AD78),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFFE9E5E5),
  colorSurface: Color(0xFFFAF7F7),
  colorSurfaceMuted: Color(0xFFF3EFEF),
  colorSurfaceSunken: Color(0xFFDCD9D9),
  colorSurfaceSubtle: Color(0x102C2525),
  colorSurfaceInset: Color(0xFFEBE7E7),
  colorSurfaceRaised: Color(0xFFFAF7F7),
  colorSurfaceOverlay: Color(0xFFFAF7F7),
  colorSurfaceChrome: Color(0xFFF3EFEF),
  colorSurfaceColumn: Color(0xFFF6F2F2),
  colorContent: Color(0xFF2C2525),
  colorContentSecondary: Color(0xFF514B4B),
  colorContentNav: Color(0xFF666060),
  colorContentMuted: Color(0xFF746F6F),
  colorContentSubtle: Color(0xFF938E8E),
  colorContentFaint: Color(0xFFB0ABAB),
  colorBorder: Color(0x212C2525),
  colorBorderStrong: Color(0x2B2C2525),
  colorBorderMuted: Color(0xFFACA7A7),
  colorOnAccent: Color(0xFFFAF7F7),
  colorSurfaceGrouped: Color(0xFFF8F5F5),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.45,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF975745),
  progressGradientTo: Color(0xFFE5B3A4),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorPrimary: Colors.omarchyRistrettoLight,
);

/// The `omarchy-ristretto-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyRistrettoDark = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF272121),
  colorSurface: Color(0xFF2C2525),
  colorSurfaceMuted: Color(0xFF332C2C),
  colorSurfaceSunken: Color(0xFF423B3B),
  colorSurfaceSubtle: Color(0x12E6D9DB),
  colorSurfaceInset: Color(0xFF393232),
  colorSurfaceRaised: Color(0xFF5A5252),
  colorSurfaceOverlay: Color(0xFF332C2C),
  colorSurfaceChrome: Color(0xFF332C2C),
  colorSurfaceColumn: Color(0xFF282222),
  colorContent: Color(0xFFE6D9DB),
  colorContentSecondary: Color(0xFFC5B9BA),
  colorContentNav: Color(0xFFB2A7A8),
  colorContentMuted: Color(0xFFA39899),
  colorContentSubtle: Color(0xFF897F80),
  colorContentFaint: Color(0xFF6F6667),
  colorBorder: Color(0x29E6D9DB),
  colorBorderStrong: Color(0x33E6D9DB),
  colorBorderMuted: Color(0xFF73696A),
  colorOnAccent: Color(0xFF2C2525),
  colorSurfaceGrouped: Color(0xFF342E2E),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.5,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFFF38D70),
  progressGradientTo: Color(0xFFFCC5B5),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorDanger: Colors.redDark,
  colorPrimary: Colors.omarchyRistrettoDark,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 600,
  controlColorFilledSurfacePressedShade: 600,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `omarchy-rose-pine-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyRosePineLight = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF44AD78),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFFE8E2E0),
  colorSurface: Color(0xFFFAF4ED),
  colorSurfaceMuted: Color(0xFFF2ECE8),
  colorSurfaceSunken: Color(0xFFDBD5D7),
  colorSurfaceSubtle: Color(0x16575279),
  colorSurfaceInset: Color(0xFFE9E4E1),
  colorSurfaceRaised: Color(0xFFFAF4ED),
  colorSurfaceOverlay: Color(0xFFFAF4ED),
  colorSurfaceChrome: Color(0xFFF2ECE8),
  colorSurfaceColumn: Color(0xFFF5EFEA),
  colorContent: Color(0xFF575279),
  colorContentSecondary: Color(0xFF6F6A8A),
  colorContentNav: Color(0xFF6F6A8A),
  colorContentMuted: Color(0xFF6F6A8A),
  colorContentSubtle: Color(0xFFA9A3B3),
  colorContentFaint: Color(0xFFBFBAC3),
  colorBorder: Color(0x21575279),
  colorBorderStrong: Color(0x2B575279),
  colorBorderMuted: Color(0xFFBCB6C1),
  colorOnAccent: Color(0xFFFAF4ED),
  colorSurfaceGrouped: Color(0xFFF8F2EC),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.45,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF56949F),
  progressGradientTo: Color(0xFFAAD5DD),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorPrimary: Colors.omarchyRosePineLight,
);

/// The `omarchy-rose-pine-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyRosePineDark = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF232130),
  colorSurface: Color(0xFF272536),
  colorSurfaceMuted: Color(0xFF2E2C3C),
  colorSurfaceSunken: Color(0xFF3D3B4A),
  colorSurfaceSubtle: Color(0x12FAF4ED),
  colorSurfaceInset: Color(0xFF343242),
  colorSurfaceRaised: Color(0xFF55535E),
  colorSurfaceOverlay: Color(0xFF2E2C3C),
  colorSurfaceChrome: Color(0xFF2E2C3C),
  colorSurfaceColumn: Color(0xFF242231),
  colorContent: Color(0xFFFAF4ED),
  colorContentSecondary: Color(0xFFD4CFCC),
  colorContentNav: Color(0xFFBFBABA),
  colorContentMuted: Color(0xFFAEA9AB),
  colorContentSubtle: Color(0xFF918D92),
  colorContentFaint: Color(0xFF737078),
  colorBorder: Color(0x29FAF4ED),
  colorBorderStrong: Color(0x33FAF4ED),
  colorBorderMuted: Color(0xFF77747C),
  colorOnAccent: Color(0xFF272536),
  colorSurfaceGrouped: Color(0xFF302E3E),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.5,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF96BDC3),
  progressGradientTo: Color(0xFFC2DEE2),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorDanger: Colors.redDark,
  colorPrimary: Colors.omarchyRosePineDark,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 600,
  controlColorFilledSurfacePressedShade: 600,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `omarchy-solitude-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchySolitudeLight = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF44AD78),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFFE1E3E3),
  colorSurface: Color(0xFFF3F4F4),
  colorSurfaceMuted: Color(0xFFEBEDED),
  colorSurfaceSunken: Color(0xFFD5D6D7),
  colorSurfaceSubtle: Color(0x0F101315),
  colorSurfaceInset: Color(0xFFE3E4E5),
  colorSurfaceRaised: Color(0xFFF3F4F4),
  colorSurfaceOverlay: Color(0xFFF3F4F4),
  colorSurfaceChrome: Color(0xFFEBEDED),
  colorSurfaceColumn: Color(0xFFEEEFF0),
  colorContent: Color(0xFF101315),
  colorContentSecondary: Color(0xFF393C3D),
  colorContentNav: Color(0xFF505253),
  colorContentMuted: Color(0xFF626465),
  colorContentSubtle: Color(0xFF828485),
  colorContentFaint: Color(0xFFA1A3A4),
  colorBorder: Color(0x21101315),
  colorBorderStrong: Color(0x2B101315),
  colorBorderMuted: Color(0xFF9D9F9F),
  colorOnAccent: Color(0xFFF3F4F4),
  colorSurfaceGrouped: Color(0xFFF1F2F2),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.45,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF4B5053),
  progressGradientTo: Color(0xFFB1B5B7),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorPrimary: Colors.omarchySolitudeLight,
);

/// The `omarchy-solitude-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchySolitudeDark = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF0B0D0F),
  colorSurface: Color(0xFF101315),
  colorSurfaceMuted: Color(0xFF171A1B),
  colorSurfaceSunken: Color(0xFF252829),
  colorSurfaceSubtle: Color(0x12CACCCC),
  colorSurfaceInset: Color(0xFF1D2021),
  colorSurfaceRaised: Color(0xFF3B3E3F),
  colorSurfaceOverlay: Color(0xFF171A1B),
  colorSurfaceChrome: Color(0xFF171A1B),
  colorSurfaceColumn: Color(0xFF0C0F10),
  colorContent: Color(0xFFCACCCC),
  colorContentSecondary: Color(0xFFA9ABAB),
  colorContentNav: Color(0xFF969899),
  colorContentMuted: Color(0xFF87898A),
  colorContentSubtle: Color(0xFF6D7071),
  colorContentFaint: Color(0xFF535657),
  colorBorder: Color(0x29CACCCC),
  colorBorderStrong: Color(0x33CACCCC),
  colorBorderMuted: Color(0xFF57595B),
  colorOnAccent: Color(0xFF101315),
  colorSurfaceGrouped: Color(0xFF1A1C1E),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.5,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF798186),
  progressGradientTo: Color(0xFFB9BFC3),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorDanger: Colors.redDark,
  colorPrimary: Colors.omarchySolitudeDark,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 600,
  controlColorFilledSurfacePressedShade: 600,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `omarchy-starship-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyStarshipLight = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF44AD78),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFFEBEBEC),
  colorSurface: Color(0xFFFDFDFD),
  colorSurfaceMuted: Color(0xFFF5F5F6),
  colorSurfaceSunken: Color(0xFFDEDEDF),
  colorSurfaceSubtle: Color(0x0F1C1C1E),
  colorSurfaceInset: Color(0xFFEDEDEE),
  colorSurfaceRaised: Color(0xFFFDFDFD),
  colorSurfaceOverlay: Color(0xFFFDFDFD),
  colorSurfaceChrome: Color(0xFFF5F5F6),
  colorSurfaceColumn: Color(0xFFF8F8F9),
  colorContent: Color(0xFF1C1C1E),
  colorContentSecondary: Color(0xFF454546),
  colorContentNav: Color(0xFF5B5B5C),
  colorContentMuted: Color(0xFF6D6D6E),
  colorContentSubtle: Color(0xFF8D8D8E),
  colorContentFaint: Color(0xFFACACAD),
  colorBorder: Color(0x211C1C1E),
  colorBorderStrong: Color(0x2B1C1C1E),
  colorBorderMuted: Color(0xFFA8A8A8),
  colorOnAccent: Color(0xFFFDFDFD),
  colorSurfaceGrouped: Color(0xFFFBFBFB),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.45,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF9E6306),
  progressGradientTo: Color(0xFFE7BA88),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorPrimary: Colors.omarchyStarshipLight,
);

/// The `omarchy-starship-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyStarshipDark = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF18181A),
  colorSurface: Color(0xFF1C1C1E),
  colorSurfaceMuted: Color(0xFF232325),
  colorSurfaceSunken: Color(0xFF313133),
  colorSurfaceSubtle: Color(0x12F5F5F7),
  colorSurfaceInset: Color(0xFF29292B),
  colorSurfaceRaised: Color(0xFF48484A),
  colorSurfaceOverlay: Color(0xFF232325),
  colorSurfaceChrome: Color(0xFF232325),
  colorSurfaceColumn: Color(0xFF19191B),
  colorContent: Color(0xFFF5F5F7),
  colorContentSecondary: Color(0xFFCECED0),
  colorContentNav: Color(0xFFB8B8BA),
  colorContentMuted: Color(0xFFA7A7A9),
  colorContentSubtle: Color(0xFF89898B),
  colorContentFaint: Color(0xFF6A6A6C),
  colorBorder: Color(0x29F5F5F7),
  colorBorderStrong: Color(0x33F5F5F7),
  colorBorderMuted: Color(0xFF6E6E70),
  colorOnAccent: Color(0xFF1C1C1E),
  colorSurfaceGrouped: Color(0xFF252527),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.5,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFFFF9F0A),
  progressGradientTo: Color(0xFFFDD0A2),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorDanger: Colors.redDark,
  colorPrimary: Colors.omarchyStarshipDark,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 600,
  controlColorFilledSurfacePressedShade: 600,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `omarchy-vantablack-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyVantablackLight = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF44AD78),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFFEDEDED),
  colorSurface: Color(0xFFFFFFFF),
  colorSurfaceMuted: Color(0xFFF7F7F7),
  colorSurfaceSunken: Color(0xFFE0E0E0),
  colorSurfaceSubtle: Color(0x0F000000),
  colorSurfaceInset: Color(0xFFEFEFEF),
  colorSurfaceRaised: Color(0xFFFFFFFF),
  colorSurfaceOverlay: Color(0xFFFFFFFF),
  colorSurfaceChrome: Color(0xFFF7F7F7),
  colorSurfaceColumn: Color(0xFFFAFAFA),
  colorContent: Color(0xFF000000),
  colorContentSecondary: Color(0xFF2E2E2E),
  colorContentNav: Color(0xFF474747),
  colorContentMuted: Color(0xFF5C5C5C),
  colorContentSubtle: Color(0xFF808080),
  colorContentFaint: Color(0xFFA3A3A3),
  colorBorder: Color(0x21000000),
  colorBorderStrong: Color(0x2B000000),
  colorBorderMuted: Color(0xFF9E9E9E),
  colorOnAccent: Color(0xFFFFFFFF),
  colorSurfaceGrouped: Color(0xFFFDFDFD),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.45,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF575757),
  progressGradientTo: Color(0xFFB8B8B8),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorPrimary: Colors.omarchyVantablackLight,
);

/// The `omarchy-vantablack-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyVantablackDark = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF080808),
  colorSurface: Color(0xFF000000),
  colorSurfaceMuted: Color(0xFF0B0B0B),
  colorSurfaceSunken: Color(0xFF1C1C1C),
  colorSurfaceSubtle: Color(0x13FFFFFF),
  colorSurfaceInset: Color(0xFF141414),
  colorSurfaceRaised: Color(0xFF313131),
  colorSurfaceOverlay: Color(0xFF0B0B0B),
  colorSurfaceChrome: Color(0xFF0B0B0B),
  colorSurfaceColumn: Color(0xFF060606),
  colorContent: Color(0xFFFFFFFF),
  colorContentSecondary: Color(0xFFD1D1D1),
  colorContentNav: Color(0xFFB8B8B8),
  colorContentMuted: Color(0xFFA3A3A3),
  colorContentSubtle: Color(0xFF808080),
  colorContentFaint: Color(0xFF5C5C5C),
  colorBorder: Color(0x29FFFFFF),
  colorBorderStrong: Color(0x33FFFFFF),
  colorBorderMuted: Color(0xFF616161),
  colorOnAccent: Color(0xFF000000),
  colorSurfaceGrouped: Color(0xFF0A0A0A),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.5,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF8D8D8D),
  progressGradientTo: Color(0xFFC4C4C4),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorDanger: Colors.redDark,
  colorPrimary: Colors.omarchyVantablackDark,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 600,
  controlColorFilledSurfacePressedShade: 600,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `omarchy-white-light` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyWhiteLight = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF44AD78),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFFEDEDED),
  colorSurface: Color(0xFFFFFFFF),
  colorSurfaceMuted: Color(0xFFF7F7F7),
  colorSurfaceSunken: Color(0xFFE0E0E0),
  colorSurfaceSubtle: Color(0x0F000000),
  colorSurfaceInset: Color(0xFFEFEFEF),
  colorSurfaceRaised: Color(0xFFFFFFFF),
  colorSurfaceOverlay: Color(0xFFFFFFFF),
  colorSurfaceChrome: Color(0xFFF7F7F7),
  colorSurfaceColumn: Color(0xFFFAFAFA),
  colorContent: Color(0xFF000000),
  colorContentSecondary: Color(0xFF2E2E2E),
  colorContentNav: Color(0xFF474747),
  colorContentMuted: Color(0xFF5C5C5C),
  colorContentSubtle: Color(0xFF808080),
  colorContentFaint: Color(0xFFA3A3A3),
  colorBorder: Color(0x21000000),
  colorBorderStrong: Color(0x2B000000),
  colorBorderMuted: Color(0xFF9E9E9E),
  colorOnAccent: Color(0xFFFFFFFF),
  colorSurfaceGrouped: Color(0xFFFDFDFD),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x08000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x0D000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x12000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x14000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x17000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x21000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.45,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFF6E6E6E),
  progressGradientTo: Color(0xFFC1C1C1),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorPrimary: Colors.omarchyWhiteLight,
);

/// The `omarchy-white-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesOmarchyWhiteDark = ThemeVariables(
  tintProfile: 0,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF080808),
  colorSurface: Color(0xFF000000),
  colorSurfaceMuted: Color(0xFF0B0B0B),
  colorSurfaceSunken: Color(0xFF1C1C1C),
  colorSurfaceSubtle: Color(0x13FFFFFF),
  colorSurfaceInset: Color(0xFF141414),
  colorSurfaceRaised: Color(0xFF313131),
  colorSurfaceOverlay: Color(0xFF0B0B0B),
  colorSurfaceChrome: Color(0xFF0B0B0B),
  colorSurfaceColumn: Color(0xFF060606),
  colorContent: Color(0xFFFFFFFF),
  colorContentSecondary: Color(0xFFD1D1D1),
  colorContentNav: Color(0xFFB8B8B8),
  colorContentMuted: Color(0xFFA3A3A3),
  colorContentSubtle: Color(0xFF808080),
  colorContentFaint: Color(0xFF5C5C5C),
  colorBorder: Color(0x29FFFFFF),
  colorBorderStrong: Color(0x33FFFFFF),
  colorBorderMuted: Color(0xFF616161),
  colorOnAccent: Color(0xFF000000),
  colorSurfaceGrouped: Color(0xFF0A0A0A),
  controlContainerRadius: 0,
  controlMediumPaddingInline: 10,
  controlMediumSize: 28,
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.5,
  frameWindowRadius: 0,
  framePopoverRadius: 0,
  radiusTiny: 0,
  radiusSmall: 0,
  radiusMedium: 0,
  radiusLarge: 0,
  radiusBig: 0,
  titleSmallFontSize: 12,
  titleSmallLineHeight: 16,
  titleMediumFontSize: 13,
  titleMediumLineHeight: 17,
  titleLargeFontSize: 14,
  titleLargeLineHeight: 19,
  bodySmallFontSize: 11,
  bodySmallLineHeight: 15,
  bodyMediumFontSize: 12,
  bodyMediumLineHeight: 16,
  bodyLargeFontSize: 13,
  bodyLargeLineHeight: 17,
  labelTinyFontSize: 10,
  labelTinyLineHeight: 10,
  labelSmallFontSize: 12,
  labelSmallLineHeight: 12,
  labelMediumFontSize: 12,
  labelMediumLineHeight: 12,
  labelLargeFontSize: 12,
  labelLargeLineHeight: 12,
  captionSmallFontSize: 10,
  captionSmallLineHeight: 13,
  captionMediumFontSize: 11,
  captionMediumLineHeight: 15,
  captionLargeFontSize: 12,
  captionLargeLineHeight: 16,
  avatarRadius: 0,
  checkboxRadius: 0,
  progressGradientFrom: Color(0xFFA5A5A5),
  progressGradientTo: Color(0xFFD0D0D0),
  sliderMediumTrack: 4,
  sliderMediumThumb: 14,
  sliderThumbInk: 1,
  sliderThumbLift: 0,
  sliderThumbEdgeWidth: 2,
  sliderThumbHotScale: 1.15,
  colorDanger: Colors.redDark,
  colorPrimary: Colors.omarchyWhiteDark,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 600,
  controlColorFilledSurfacePressedShade: 600,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// The `lime-dark` counterpart of [themeVariables].
///
/// Every token that moves under this theme is named here; the rest fall
/// through to the default, and the derived getters follow this instance.
/// DO NOT EDIT - This file is auto-generated
const themeVariablesLimeDark = ThemeVariables(
  tintProfile: 3,
  colorStatusSuccess: Color(0xFF34D399),
  colorStatusWarning: Color(0xFFF0BC78),
  colorCanvas: Color(0xFF080B0F),
  colorSurface: Color(0xFF0F141A),
  colorSurfaceMuted: Color(0xFF171D24),
  colorSurfaceSunken: Color(0xFF20272F),
  colorSurfaceSubtle: Color(0x12F2F4EF),
  colorSurfaceInset: Color(0xFF1A2027),
  colorSurfaceRaised: Color(0xFF2F363E),
  colorSurfaceOverlay: Color(0xFF151A21),
  colorSurfaceChrome: Color(0xFF151A21),
  colorSurfaceColumn: Color(0xFF0D1116),
  colorContent: Color(0xFFF2F4EF),
  colorContentSecondary: Color(0xC7F2F4EF),
  colorContentNav: Color(0xB3F2F4EF),
  colorContentMuted: Color(0xA8F2F4EF),
  colorContentSubtle: Color(0x80F2F4EF),
  colorContentFaint: Color(0x61F2F4EF),
  colorBorder: Color(0x14F2F4EF),
  colorBorderStrong: Color(0x17F2F4EF),
  colorBorderMuted: Color(0x66F2F4EF),
  colorOnAccent: Color(0xFF111C2E),
  colorSurfaceGrouped: Color(0xFF171D24),
  shadow2xs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1A000000),
    ),
  ],
  shadowXs: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
      color: Color(0x1F000000),
    ),
  ],
  shadowSm: [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
      color: Color(0x24000000),
    ),
  ],
  shadowMd: [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
      color: Color(0x29000000),
    ),
  ],
  shadowLg: [
    BoxShadow(
      offset: Offset(0, 8),
      blurRadius: 16,
      spreadRadius: 0,
      color: Color(0x2E000000),
    ),
  ],
  shadowXl: [
    BoxShadow(
      offset: Offset(0, 14),
      blurRadius: 24,
      spreadRadius: 0,
      color: Color(0x38000000),
    ),
  ],
  shadow2xl: [
    BoxShadow(
      offset: Offset(0, 20),
      blurRadius: 40,
      spreadRadius: 0,
      color: Color(0x47000000),
    ),
  ],
  focusRingShade: 600,
  focusRingAlpha: 0.55,
  progressGradientFrom: Color(0xFFD6FF3F),
  progressGradientTo: Color(0xFFD6FF3F),
  colorDanger: Colors.redDark,
  colorPrimary: Colors.acid,
  colorSuccess: Colors.greenDark,
  colorWarning: Colors.amberDark,
  controlColorFilledSurfaceNormalShade: 500,
  controlColorFilledSurfaceHoveredShade: 600,
  controlColorFilledSurfacePressedShade: 600,
  controlColorOutlinedBorder: ColorDescriptor(
    normalShade: 400,
    normalOpacity: 1.0,
    hoveredShade: 300,
    hoveredOpacity: 1.0,
    pressedShade: 300,
    pressedOpacity: 0.9,
  ),
  controlColorOutlinedContentNormalShade: 300,
  controlColorOutlinedContentHoveredShade: 200,
  controlColorOutlinedContentPressedShade: 200,
  controlColorPlainContentNormalShade: 300,
  controlColorPlainContentHoveredShade: 200,
  controlColorPlainContentPressedShade: 200,
  controlColorTintedContentNormalShade: 300,
  controlColorTintedContentHoveredShade: 200,
  controlColorTintedContentPressedShade: 200,
);

/// Every theme, by the name `data-theme` gives it on the web.
/// DO NOT EDIT - This file is auto-generated
const Map<String, ThemeVariables> themeVariablesByName = {
  'lime-light': themeVariables,
  'cobalt-light': themeVariablesCobaltLight,
  'cobalt-dark': themeVariablesCobaltDark,
  'frost-light': themeVariablesFrostLight,
  'frost-dark': themeVariablesFrostDark,
  'graphite-light': themeVariablesGraphiteLight,
  'graphite-dark': themeVariablesGraphiteDark,
  'ember-light': themeVariablesEmberLight,
  'ember-dark': themeVariablesEmberDark,
  'nocturne-light': themeVariablesNocturneLight,
  'nocturne-dark': themeVariablesNocturneDark,
  'omarchy-tokyo-night-light': themeVariablesOmarchyTokyoNightLight,
  'omarchy-tokyo-night-dark': themeVariablesOmarchyTokyoNightDark,
  'omarchy-anduril-bluechip-light': themeVariablesOmarchyAndurilBluechipLight,
  'omarchy-anduril-bluechip-dark': themeVariablesOmarchyAndurilBluechipDark,
  'omarchy-catppuccin-light': themeVariablesOmarchyCatppuccinLight,
  'omarchy-catppuccin-dark': themeVariablesOmarchyCatppuccinDark,
  'omarchy-catppuccin-latte-light': themeVariablesOmarchyCatppuccinLatteLight,
  'omarchy-catppuccin-latte-dark': themeVariablesOmarchyCatppuccinLatteDark,
  'omarchy-ethereal-light': themeVariablesOmarchyEtherealLight,
  'omarchy-ethereal-dark': themeVariablesOmarchyEtherealDark,
  'omarchy-everforest-light': themeVariablesOmarchyEverforestLight,
  'omarchy-everforest-dark': themeVariablesOmarchyEverforestDark,
  'omarchy-flexoki-light-light': themeVariablesOmarchyFlexokiLightLight,
  'omarchy-flexoki-light-dark': themeVariablesOmarchyFlexokiLightDark,
  'omarchy-gruvbox-light': themeVariablesOmarchyGruvboxLight,
  'omarchy-gruvbox-dark': themeVariablesOmarchyGruvboxDark,
  'omarchy-hackerman-light': themeVariablesOmarchyHackermanLight,
  'omarchy-hackerman-dark': themeVariablesOmarchyHackermanDark,
  'omarchy-jade-horse-light': themeVariablesOmarchyJadeHorseLight,
  'omarchy-jade-horse-dark': themeVariablesOmarchyJadeHorseDark,
  'omarchy-kanagawa-light': themeVariablesOmarchyKanagawaLight,
  'omarchy-kanagawa-dark': themeVariablesOmarchyKanagawaDark,
  'omarchy-last-horizon-light': themeVariablesOmarchyLastHorizonLight,
  'omarchy-last-horizon-dark': themeVariablesOmarchyLastHorizonDark,
  'omarchy-lumon-light': themeVariablesOmarchyLumonLight,
  'omarchy-lumon-dark': themeVariablesOmarchyLumonDark,
  'omarchy-lupine-light': themeVariablesOmarchyLupineLight,
  'omarchy-lupine-dark': themeVariablesOmarchyLupineDark,
  'omarchy-matte-black-light': themeVariablesOmarchyMatteBlackLight,
  'omarchy-matte-black-dark': themeVariablesOmarchyMatteBlackDark,
  'omarchy-miasma-light': themeVariablesOmarchyMiasmaLight,
  'omarchy-miasma-dark': themeVariablesOmarchyMiasmaDark,
  'omarchy-nord-light': themeVariablesOmarchyNordLight,
  'omarchy-nord-dark': themeVariablesOmarchyNordDark,
  'omarchy-retro-82-light': themeVariablesOmarchyRetro82Light,
  'omarchy-retro-82-dark': themeVariablesOmarchyRetro82Dark,
  'omarchy-ristretto-light': themeVariablesOmarchyRistrettoLight,
  'omarchy-ristretto-dark': themeVariablesOmarchyRistrettoDark,
  'omarchy-rose-pine-light': themeVariablesOmarchyRosePineLight,
  'omarchy-rose-pine-dark': themeVariablesOmarchyRosePineDark,
  'omarchy-solitude-light': themeVariablesOmarchySolitudeLight,
  'omarchy-solitude-dark': themeVariablesOmarchySolitudeDark,
  'omarchy-starship-light': themeVariablesOmarchyStarshipLight,
  'omarchy-starship-dark': themeVariablesOmarchyStarshipDark,
  'omarchy-vantablack-light': themeVariablesOmarchyVantablackLight,
  'omarchy-vantablack-dark': themeVariablesOmarchyVantablackDark,
  'omarchy-white-light': themeVariablesOmarchyWhiteLight,
  'omarchy-white-dark': themeVariablesOmarchyWhiteDark,
  'lime-dark': themeVariablesLimeDark,
};
