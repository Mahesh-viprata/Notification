import 'package:flutter/material.dart';

/// Enterprise Obsidian & Platinum color tokens plus iPhone Liquid Glass optical
/// tokens, supporting 4 persisted combinations:
/// - Normal Light (Platinum Frost)
/// - Normal Dark (Obsidian Executive)
/// - Liquid Glass Light (iPhone Daylight Crystal)
/// - Liquid Glass Dark (iPhone Midnight Smoked Crystal)
abstract final class AppColors {
  // Light Platinum Neutrals
  static const Color ink = Color(0xFF0B1120); // deep obsidian ink
  static const Color inkSecondary = Color(0xFF334155); // crisp slate ink
  static const Color slate = Color(0xFF64748B); // architectural steel
  static const Color slateMuted = Color(0xFF94A3B8); // refined caption

  static const Color porcelain = Color(0xFFF3F5F9); // platinum frost canvas
  static const Color paper = porcelain;
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFE9EEF6);
  static const Color surfaceInput = Color(0xFFF5F7FB);
  static const Color rule = Color(0xFFE2E8F2);
  static const Color ruleStrong = Color(0xFFCBD5E1);

  // Signature Enterprise Sapphire & Ocean Sky
  static const Color royalIndigo = Color(0xFF1D4ED8);
  static const Color royalIndigoDark = Color(0xFF1E3A8A);
  static const Color royalIndigoSoft = Color(0xFFEFF6FF);
  static const Color royalIndigoBorder = Color(0xFFBFDBFE);

  static const Color auroraViolet = Color(0xFF0284C7);
  static const Color auroraCyan = Color(0xFF38BDF8);
  static const Color auroraMagenta = Color(0xFF3B82F6);

  // Semantic Brand Aliases mapped to Enterprise Sapphire
  static const Color heritageEmerald = royalIndigo;
  static const Color emeraldDeep = royalIndigoDark;
  static const Color emeraldSoft = royalIndigoSoft;
  static const Color emeraldBorder = royalIndigoBorder;

  static const Color routeBlue = royalIndigo;
  static const Color routeBlueDark = royalIndigoDark;
  static const Color routeBlueSoft = royalIndigoSoft;
  static const Color routeBlueBorder = royalIndigoBorder;

  // Sovereign Champagne / Amber Accent
  static const Color champagne = Color(0xFFD97706);
  static const Color champagneDark = Color(0xFFB45309);
  static const Color champagneLight = Color(0xFFFBBF24);
  static const Color champagneSoft = Color(0xFFFFFBEB);
  static const Color champagneBorder = Color(0xFFFDE68A);

  // Signature Obsidian Black & Brushed Champagne Gold Vault Tokens (Amex Black / CRED Luxury)
  static const Color vaultDark = Color(0xFF0E1015);
  static const Color vaultMid = Color(0xFF1A1E26);
  static const Color vaultSurface = Color(0x14FFFFFF);
  static const Color vaultBorder = Color(0x36E8CA86);
  static const Color vaultTopSheen = Color(0x88F6E2B3);
  static const Color vaultMuted = Color(0xFFC2C8D4);
  static const Color vaultEmerald = Color(0xFF4ADE80);
  static const Color vaultSky = Color(0xFFEED296);

  // Brushed 18K Champagne Gold Foil Tokens
  static const Color goldHighlight = Color(0xFFF6E2B3);
  static const Color goldMid = Color(0xFFD6AE60);
  static const Color goldDeep = Color(0xFF966F2C);

  static const LinearGradient vaultGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.46, 1.0],
    colors: [Color(0xFF14161D), Color(0xFF1E222C), Color(0xFF0D0F14)],
  );

  /// Flagship Obsidian Carbon card face with warm dark bronze-graphite depth.
  static const LinearGradient profileCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.44, 0.78, 1.0],
    colors: [
      Color(0xFF15171F),
      Color(0xFF21242E),
      Color(0xFF17181E),
      Color(0xFF0E1015),
    ],
  );

  /// Translucent smoked-sapphire crystal hero gradient for Liquid Glass Dark.
  static const LinearGradient glassVaultGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.48, 1.0],
    colors: [Color(0x820D1E42), Color(0x66132959), Color(0x7D09142E)],
  );

  /// Translucent frosted royal crystal hero gradient for Liquid Glass Light.
  static const LinearGradient glassLightVaultGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.48, 1.0],
    colors: [Color(0xA610285C), Color(0x8A183A7A), Color(0x9E0D1F4A)],
  );

  /// Beveled brushed champagne-gold metallic border frame gradient.
  static const LinearGradient goldRimGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.28, 0.62, 1.0],
    colors: [
      Color(0xFFF6E2B3),
      Color(0xFFC89B4B),
      Color(0xFF524021),
      Color(0xFFE5C47E),
    ],
  );

  /// Luminous champagne-gold bar & crest accent gradient.
  static const LinearGradient goldBarGradient = LinearGradient(
    colors: [Color(0xFFC59643), Color(0xFFF6E2B3)],
  );

  static const LinearGradient primaryActionGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
  );

  // Money In / Paid / Synced (Treasury Emerald)
  static const Color paid = Color(0xFF059669);
  static const Color paidBright = Color(0xFF10B981);
  static const Color paidDark = Color(0xFF047857);
  static const Color paidSoft = Color(0xFFECFDF5);
  static const Color paidBorder = Color(0xFFA7F3D0);

  // Active / Pending Sync / Renewal (Sovereign Amber)
  static const Color waiting = Color(0xFFD97706);
  static const Color waitingDark = Color(0xFFB45309);
  static const Color waitingSoft = Color(0xFFFFFBEB);
  static const Color waitingBorder = Color(0xFFFDE68A);

  // Due / Error / Destructive (Institutional Crimson)
  static const Color danger = Color(0xFFE11D48);
  static const Color dangerDark = Color(0xFFBE123C);
  static const Color dangerSoft = Color(0xFFFFF1F2);
  static const Color dangerBorder = Color(0xFFFECDD3);

  // Village / Secondary Steel-Cyan Tint
  static const Color cycleIndigo = Color(0xFF0369A1);
  static const Color cycleIndigoDark = Color(0xFF0C4A6E);
  static const Color cycleIndigoSoft = Color(0xFFF0F9FF);
  static const Color cycleIndigoBorder = Color(0xFFBAE6FD);

  // Crisp Architectural Shadows
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x0A0B1120),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
    BoxShadow(
      color: Color(0x050B1120),
      blurRadius: 2,
      offset: Offset(0, 1),
    ),
  ];

  static const List<BoxShadow> glassLightShadow = [
    BoxShadow(
      color: Color(0x240F2B6B),
      blurRadius: 26,
      blurStyle: BlurStyle.outer,
    ),
  ];

  static const List<BoxShadow> glassDarkShadow = [
    BoxShadow(
      color: Color(0x52000000),
      blurRadius: 26,
      blurStyle: BlurStyle.outer,
    ),
    BoxShadow(
      color: Color(0x1A3B82F6),
      blurRadius: 14,
      blurStyle: BlurStyle.outer,
    ),
  ];

  static const List<BoxShadow> heroShadow = [
    BoxShadow(
      color: Color(0x36081022),
      blurRadius: 28,
      offset: Offset(0, 12),
    ),
    BoxShadow(
      color: Color(0x140F172A),
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> pillShadow = [
    BoxShadow(
      color: Color(0x120B1120),
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> primaryButtonShadow = [
    BoxShadow(
      color: Color(0x331D4ED8),
      blurRadius: 14,
      offset: Offset(0, 5),
    ),
  ];

  static const List<BoxShadow> navShadow = [
    BoxShadow(
      color: Color(0x160B1120),
      blurRadius: 20,
      offset: Offset(0, -4),
    ),
  ];
}

/// Adaptive 4-mode palette (`Normal Light`, `Normal Dark`, `Glass Light`,
/// `Glass Dark`) resolved cleanly via `context.palette`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.isDark,
    required this.isGlass,
    required this.canvas,
    required this.surface,
    required this.surfaceSubtle,
    required this.surfaceInput,
    required this.rule,
    required this.ruleStrong,
    required this.ink,
    required this.inkSecondary,
    required this.slate,
    required this.slateMuted,
    required this.accent,
    required this.accentDark,
    required this.accentSoft,
    required this.accentBorder,
    required this.violet,
    required this.paid,
    required this.paidDark,
    required this.paidSoft,
    required this.paidBorder,
    required this.paidRowTint,
    required this.waiting,
    required this.waitingDark,
    required this.waitingSoft,
    required this.waitingBorder,
    required this.danger,
    required this.dangerDark,
    required this.dangerSoft,
    required this.dangerBorder,
    required this.villageTint,
    required this.villageText,
    required this.dockBackground,
    required this.dockBorder,
    required this.shimmerBase,
    required this.shimmerHighlight,
    required this.cardShadow,
    required this.glassSurface,
    required this.glassBorder,
    required this.glassHighlight,
    required this.glassAppBar,
    required this.sheetSurface,
  });

  final bool isDark;
  final bool isGlass;
  final Color canvas;
  final Color surface;
  final Color surfaceSubtle;
  final Color surfaceInput;
  final Color rule;
  final Color ruleStrong;
  final Color ink;
  final Color inkSecondary;
  final Color slate;
  final Color slateMuted;
  final Color accent;
  final Color accentDark;
  final Color accentSoft;
  final Color accentBorder;
  final Color violet;
  final Color paid;
  final Color paidDark;
  final Color paidSoft;
  final Color paidBorder;
  final Color paidRowTint;
  final Color waiting;
  final Color waitingDark;
  final Color waitingSoft;
  final Color waitingBorder;
  final Color danger;
  final Color dangerDark;
  final Color dangerSoft;
  final Color dangerBorder;
  final Color villageTint;
  final Color villageText;
  final Color dockBackground;
  final Color dockBorder;
  final Color shimmerBase;
  final Color shimmerHighlight;
  final List<BoxShadow> cardShadow;
  final Color glassSurface;
  final Color glassBorder;
  final Color glassHighlight;
  final Color glassAppBar;
  final Color sheetSurface;

  static const AppPalette light = AppPalette(
    isDark: false,
    isGlass: false,
    canvas: Color(0xFFF3F5F9),
    surface: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFE9EEF6),
    surfaceInput: Color(0xFFF5F7FB),
    rule: Color(0xFFE2E8F2),
    ruleStrong: Color(0xFFCBD5E1),
    ink: Color(0xFF0B1120),
    inkSecondary: Color(0xFF334155),
    slate: Color(0xFF64748B),
    slateMuted: Color(0xFF94A3B8),
    accent: Color(0xFF1D4ED8),
    accentDark: Color(0xFF1E3A8A),
    accentSoft: Color(0xFFEFF6FF),
    accentBorder: Color(0xFFBFDBFE),
    violet: Color(0xFF0284C7),
    paid: Color(0xFF059669),
    paidDark: Color(0xFF047857),
    paidSoft: Color(0xFFECFDF5),
    paidBorder: Color(0xFFA7F3D0),
    paidRowTint: Color(0xFFF3FDF8),
    waiting: Color(0xFFD97706),
    waitingDark: Color(0xFFB45309),
    waitingSoft: Color(0xFFFFFBEB),
    waitingBorder: Color(0xFFFDE68A),
    danger: Color(0xFFE11D48),
    dangerDark: Color(0xFFBE123C),
    dangerSoft: Color(0xFFFFF1F2),
    dangerBorder: Color(0xFFFECDD3),
    villageTint: Color(0xFFF0F9FF),
    villageText: Color(0xFF0369A1),
    dockBackground: Color(0xF0FFFFFF),
    dockBorder: Color(0xFFD8E1EE),
    shimmerBase: Color(0xFFE6ECF5),
    shimmerHighlight: Color(0xFFF8FAFC),
    cardShadow: AppColors.cardShadow,
    glassSurface: Color(0xFFFFFFFF),
    glassBorder: Color(0xFFE2E8F2),
    glassHighlight: Color(0x00FFFFFF),
    glassAppBar: Color(0xFFFFFFFF),
    sheetSurface: Color(0xFFFFFFFF),
  );

  static const AppPalette dark = AppPalette(
    isDark: true,
    isGlass: false,
    canvas: Color(0xFF070A12),
    surface: Color(0xFF0F1523),
    surfaceSubtle: Color(0xFF161F33),
    surfaceInput: Color(0xFF0B101C),
    rule: Color(0xFF1E293E),
    ruleStrong: Color(0xFF2D3C59),
    ink: Color(0xFFF8FAFC),
    inkSecondary: Color(0xFFCBD5E1),
    slate: Color(0xFF94A3B8),
    slateMuted: Color(0xFF64748B),
    accent: Color(0xFF3B82F6),
    accentDark: Color(0xFF93C5FD),
    accentSoft: Color(0xFF132240),
    accentBorder: Color(0xFF24437E),
    violet: Color(0xFF38BDF8),
    paid: Color(0xFF10B981),
    paidDark: Color(0xFF6EE7B7),
    paidSoft: Color(0xFF09271F),
    paidBorder: Color(0xFF145340),
    paidRowTint: Color(0xFF0A1D1B),
    waiting: Color(0xFFF59E0B),
    waitingDark: Color(0xFFFCD34D),
    waitingSoft: Color(0xFF281E0B),
    waitingBorder: Color(0xFF574014),
    danger: Color(0xFFFB7185),
    dangerDark: Color(0xFFFDA4AF),
    dangerSoft: Color(0xFF2B121D),
    dangerBorder: Color(0xFF6B2038),
    villageTint: Color(0xFF0E2133),
    villageText: Color(0xFF7DD3FC),
    dockBackground: Color(0xEB0B101C),
    dockBorder: Color(0x28FFFFFF),
    shimmerBase: Color(0xFF161F33),
    shimmerHighlight: Color(0xFF24314F),
    cardShadow: [
      BoxShadow(
        color: Color(0x4A000000),
        blurRadius: 20,
        offset: Offset(0, 8),
      ),
    ],
    glassSurface: Color(0xFF0F1523),
    glassBorder: Color(0xFF1E293E),
    glassHighlight: Color(0x00FFFFFF),
    glassAppBar: Color(0xFF0F1523),
    sheetSurface: Color(0xFF0F1523),
  );

  /// iPhone iOS 26 Liquid Glass — Daylight Refractive Crystal
  static const AppPalette glassLight = AppPalette(
    isDark: false,
    isGlass: true,
    canvas: Color(0xFFCDE2FF),
    surface: Color(0x63FFFFFF),
    surfaceSubtle: Color(0x4DFFFFFF),
    surfaceInput: Color(0x5CFFFFFF),
    rule: Color(0xB8FFFFFF),
    ruleStrong: Color(0xD9FFFFFF),
    ink: Color(0xFF0A1020),
    inkSecondary: Color(0xFF1F2E47),
    slate: Color(0xFF425470),
    slateMuted: Color(0xFF647794),
    accent: Color(0xFF1D4ED8),
    accentDark: Color(0xFF1E3A8A),
    accentSoft: Color(0x75D6E8FF),
    accentBorder: Color(0xCC93C5FD),
    violet: Color(0xFF0284C7),
    paid: Color(0xFF059669),
    paidDark: Color(0xFF047857),
    paidSoft: Color(0x80CCFCE3),
    paidBorder: Color(0xCC6EE7B7),
    paidRowTint: Color(0x70DDFCEB),
    waiting: Color(0xFFD97706),
    waitingDark: Color(0xFFB45309),
    waitingSoft: Color(0x8AFEF0C7),
    waitingBorder: Color(0xCCFCD34D),
    danger: Color(0xFFE11D48),
    dangerDark: Color(0xFFBE123C),
    dangerSoft: Color(0x80FFE0E6),
    dangerBorder: Color(0xCCFDA4AF),
    villageTint: Color(0x7AD6F0FF),
    villageText: Color(0xFF0369A1),
    dockBackground: Color(0x54FFFFFF),
    dockBorder: Color(0xFAFFFFFF),
    shimmerBase: Color(0x7ADCE8FA),
    shimmerHighlight: Color(0xC7FFFFFF),
    cardShadow: AppColors.glassLightShadow,
    glassSurface: Color(0x5CFFFFFF),
    glassBorder: Color(0xF0FFFFFF),
    glassHighlight: Color(0xFFFFFFFF),
    glassAppBar: Color(0x5CFFFFFF),
    sheetSurface: Color(0xA8F2F8FF),
  );

  /// iPhone iOS 26 Liquid Glass — Midnight Smoked Crystal
  static const AppPalette glassDark = AppPalette(
    isDark: true,
    isGlass: true,
    canvas: Color(0xFF030714),
    surface: Color(0x36142342),
    surfaceSubtle: Color(0x3D1E325C),
    surfaceInput: Color(0x380B162E),
    rule: Color(0x40FFFFFF),
    ruleStrong: Color(0x5CFFFFFF),
    ink: Color(0xFFF8FAFC),
    inkSecondary: Color(0xFFDCE7F7),
    slate: Color(0xFFA9BBD6),
    slateMuted: Color(0xFF7D93B3),
    accent: Color(0xFF60A5FA),
    accentDark: Color(0xFFBFDBFE),
    accentSoft: Color(0x592563EB),
    accentBorder: Color(0x8060A5FA),
    violet: Color(0xFF38BDF8),
    paid: Color(0xFF10B981),
    paidDark: Color(0xFF6EE7B7),
    paidSoft: Color(0x59059669),
    paidBorder: Color(0x8034D399),
    paidRowTint: Color(0x470B3328),
    waiting: Color(0xFFF59E0B),
    waitingDark: Color(0xFFFDE68A),
    waitingSoft: Color(0x59D97706),
    waitingBorder: Color(0x80FBBF24),
    danger: Color(0xFFFB7185),
    dangerDark: Color(0xFFFECDD3),
    dangerSoft: Color(0x59E11D48),
    dangerBorder: Color(0x80FB7185),
    villageTint: Color(0x590284C7),
    villageText: Color(0xFF7DD3FC),
    dockBackground: Color(0x380E1B36),
    dockBorder: Color(0x66FFFFFF),
    shimmerBase: Color(0x4D1A2B4C),
    shimmerHighlight: Color(0x6630497A),
    cardShadow: AppColors.glassDarkShadow,
    glassSurface: Color(0x33142244),
    glassBorder: Color(0x5CFFFFFF),
    glassHighlight: Color(0x94FFFFFF),
    glassAppBar: Color(0x4D091228),
    sheetSurface: Color(0xA60B152C),
  );

  @override
  AppPalette copyWith({
    bool? isDark,
    bool? isGlass,
    Color? canvas,
    Color? surface,
    Color? surfaceSubtle,
    Color? surfaceInput,
    Color? rule,
    Color? ruleStrong,
    Color? ink,
    Color? inkSecondary,
    Color? slate,
    Color? slateMuted,
    Color? accent,
    Color? accentDark,
    Color? accentSoft,
    Color? accentBorder,
    Color? violet,
    Color? paid,
    Color? paidDark,
    Color? paidSoft,
    Color? paidBorder,
    Color? paidRowTint,
    Color? waiting,
    Color? waitingDark,
    Color? waitingSoft,
    Color? waitingBorder,
    Color? danger,
    Color? dangerDark,
    Color? dangerSoft,
    Color? dangerBorder,
    Color? villageTint,
    Color? villageText,
    Color? dockBackground,
    Color? dockBorder,
    Color? shimmerBase,
    Color? shimmerHighlight,
    List<BoxShadow>? cardShadow,
    Color? glassSurface,
    Color? glassBorder,
    Color? glassHighlight,
    Color? glassAppBar,
    Color? sheetSurface,
  }) {
    return AppPalette(
      isDark: isDark ?? this.isDark,
      isGlass: isGlass ?? this.isGlass,
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      surfaceInput: surfaceInput ?? this.surfaceInput,
      rule: rule ?? this.rule,
      ruleStrong: ruleStrong ?? this.ruleStrong,
      ink: ink ?? this.ink,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      slate: slate ?? this.slate,
      slateMuted: slateMuted ?? this.slateMuted,
      accent: accent ?? this.accent,
      accentDark: accentDark ?? this.accentDark,
      accentSoft: accentSoft ?? this.accentSoft,
      accentBorder: accentBorder ?? this.accentBorder,
      violet: violet ?? this.violet,
      paid: paid ?? this.paid,
      paidDark: paidDark ?? this.paidDark,
      paidSoft: paidSoft ?? this.paidSoft,
      paidBorder: paidBorder ?? this.paidBorder,
      paidRowTint: paidRowTint ?? this.paidRowTint,
      waiting: waiting ?? this.waiting,
      waitingDark: waitingDark ?? this.waitingDark,
      waitingSoft: waitingSoft ?? this.waitingSoft,
      waitingBorder: waitingBorder ?? this.waitingBorder,
      danger: danger ?? this.danger,
      dangerDark: dangerDark ?? this.dangerDark,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      dangerBorder: dangerBorder ?? this.dangerBorder,
      villageTint: villageTint ?? this.villageTint,
      villageText: villageText ?? this.villageText,
      dockBackground: dockBackground ?? this.dockBackground,
      dockBorder: dockBorder ?? this.dockBorder,
      shimmerBase: shimmerBase ?? this.shimmerBase,
      shimmerHighlight: shimmerHighlight ?? this.shimmerHighlight,
      cardShadow: cardShadow ?? this.cardShadow,
      glassSurface: glassSurface ?? this.glassSurface,
      glassBorder: glassBorder ?? this.glassBorder,
      glassHighlight: glassHighlight ?? this.glassHighlight,
      glassAppBar: glassAppBar ?? this.glassAppBar,
      sheetSurface: sheetSurface ?? this.sheetSurface,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      isDark: t < 0.5 ? isDark : other.isDark,
      isGlass: t < 0.5 ? isGlass : other.isGlass,
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      surfaceInput: Color.lerp(surfaceInput, other.surfaceInput, t)!,
      rule: Color.lerp(rule, other.rule, t)!,
      ruleStrong: Color.lerp(ruleStrong, other.ruleStrong, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      slate: Color.lerp(slate, other.slate, t)!,
      slateMuted: Color.lerp(slateMuted, other.slateMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentDark: Color.lerp(accentDark, other.accentDark, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      accentBorder: Color.lerp(accentBorder, other.accentBorder, t)!,
      violet: Color.lerp(violet, other.violet, t)!,
      paid: Color.lerp(paid, other.paid, t)!,
      paidDark: Color.lerp(paidDark, other.paidDark, t)!,
      paidSoft: Color.lerp(paidSoft, other.paidSoft, t)!,
      paidBorder: Color.lerp(paidBorder, other.paidBorder, t)!,
      paidRowTint: Color.lerp(paidRowTint, other.paidRowTint, t)!,
      waiting: Color.lerp(waiting, other.waiting, t)!,
      waitingDark: Color.lerp(waitingDark, other.waitingDark, t)!,
      waitingSoft: Color.lerp(waitingSoft, other.waitingSoft, t)!,
      waitingBorder: Color.lerp(waitingBorder, other.waitingBorder, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerDark: Color.lerp(dangerDark, other.dangerDark, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      dangerBorder: Color.lerp(dangerBorder, other.dangerBorder, t)!,
      villageTint: Color.lerp(villageTint, other.villageTint, t)!,
      villageText: Color.lerp(villageText, other.villageText, t)!,
      dockBackground: Color.lerp(dockBackground, other.dockBackground, t)!,
      dockBorder: Color.lerp(dockBorder, other.dockBorder, t)!,
      shimmerBase: Color.lerp(shimmerBase, other.shimmerBase, t)!,
      shimmerHighlight: Color.lerp(
        shimmerHighlight,
        other.shimmerHighlight,
        t,
      )!,
      cardShadow: t < 0.5 ? cardShadow : other.cardShadow,
      glassSurface: Color.lerp(glassSurface, other.glassSurface, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      glassHighlight: Color.lerp(glassHighlight, other.glassHighlight, t)!,
      glassAppBar: Color.lerp(glassAppBar, other.glassAppBar, t)!,
      sheetSurface: Color.lerp(sheetSurface, other.sheetSurface, t)!,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  bool get isGlassMode => palette.isGlass;
}
