import 'package:flutter/material.dart';

/// The colours and spacing Material's ColorScheme has no slot for.
/// Read them with `context.tokens`.
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.accent,
    required this.onAccent,
    required this.tint,
    required this.muted,
    required this.skeleton,
    required this.dangerTint,
  });

  /// The brief's #0891B2 is only 3.7:1 on white, too weak for small text. This
  /// darker step of the same hue is used for text and filled controls.
  final Color accent;
  final Color onAccent;

  /// Background of unread cards and icon circles.
  final Color tint;

  /// Secondary text and read notices. Still passes 4.5:1.
  final Color muted;
  final Color skeleton;
  final Color dangerTint;

  static const light = AppTokens(
    accent: Color(0xFF0E7490),
    onAccent: Color(0xFFFFFFFF),
    tint: Color(0xFFE6F6FA),
    muted: Color(0xFF566B76),
    skeleton: Color(0xFFDFE8EC),
    dangerTint: Color(0xFFFDECEC),
  );

  static const dark = AppTokens(
    accent: Color(0xFF67D0E6),
    onAccent: Color(0xFF0A1A22),
    tint: Color(0xFF143644),
    muted: Color(0xFF9BB0BA),
    skeleton: Color(0xFF1D3946),
    dangerTint: Color(0xFF3B2329),
  );

  // Spacing is the same in both modes.
  double get xs => 4;
  double get sm => 8;
  double get md => 12;
  double get lg => 16;
  double get xl => 24;
  double get radius => 16;
  double get iconBox => 44;

  @override
  AppTokens copyWith({
    Color? accent,
    Color? onAccent,
    Color? tint,
    Color? muted,
    Color? skeleton,
    Color? dangerTint,
  }) => AppTokens(
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    tint: tint ?? this.tint,
    muted: muted ?? this.muted,
    skeleton: skeleton ?? this.skeleton,
    dangerTint: dangerTint ?? this.dangerTint,
  );

  @override
  AppTokens lerp(AppTokens? other, double t) => other == null
      ? this
      : AppTokens(
          accent: Color.lerp(accent, other.accent, t)!,
          onAccent: Color.lerp(onAccent, other.onAccent, t)!,
          tint: Color.lerp(tint, other.tint, t)!,
          muted: Color.lerp(muted, other.muted, t)!,
          skeleton: Color.lerp(skeleton, other.skeleton, t)!,
          dangerTint: Color.lerp(dangerTint, other.dangerTint, t)!,
        );
}

extension AppTokensContext on BuildContext {
  AppTokens get tokens => Theme.of(this).extension<AppTokens>()!;
}
