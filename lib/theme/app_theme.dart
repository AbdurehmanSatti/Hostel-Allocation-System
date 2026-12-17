import 'package:flutter/material.dart';

/// Every colour used in the app. Screens and widgets must use these names;
/// no colour values anywhere else.
class AppColors {
  // Brand
  static const Color primary = Color(0xFF0E4D45); // deep pine green
  static const Color primaryPressed = Color(0xFF0A3A34);
  static const Color primaryTint = Color(0xFFE3EFEC); // selected rows, avatars
  static const Color accent = Color(0xFFB4532A); // terracotta: destructive/important only

  // Surfaces and lines
  static const Color background = Color(0xFFF3F4F1);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFDFE2DC);
  static const Color progressTrack = Color(0xFFE7E9E4);

  // Text
  static const Color textPrimary = Color(0xFF1A1D1F);
  static const Color textSecondary = Color(0xFF5D656C);
  static const Color textMuted = Color(0xFF8A9197);

  // Text on the primary colour (login header)
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryMuted = Color(0xB3FFFFFF); // white, 70% opacity

  // Shadow-free overlays
  static const Color scrim = Color(0x14000000); // ripple / pressed overlay
  static const Color transparent = Color(0x00000000);

  // Status badges: soft background / text colour
  static const Color pendingBg = Color(0xFFFBF1DC);
  static const Color pendingFg = Color(0xFF8A5A00);
  static const Color approvedBg = Color(0xFFE2ECF8);
  static const Color approvedFg = Color(0xFF1F4E8C);
  static const Color allocatedBg = Color(0xFFE1F0E6);
  static const Color allocatedFg = Color(0xFF1E6B3A);
  static const Color rejectedBg = Color(0xFFF8E3E0);
  static const Color rejectedFg = Color(0xFFA33A2C);
  static const Color cancelReqBg = Color(0xFFFBE8DA);
  static const Color cancelReqFg = Color(0xFF9A4A12);
  static const Color cancelledBg = Color(0xFFECEDEE);
  static const Color cancelledFg = Color(0xFF5D656C);

  /// Form errors use the Rejected text colour.
  static const Color error = rejectedFg;
}

/// 8px spacing grid.
class AppSpacing {
  static const double page = 16; // page padding
  static const double section = 24; // between sections
  static const double row = 12; // inside rows
  static const double radius = 8; // max corner radius
}

/// Text styles. Typography carries the design, so every screen uses these.
class AppText {
  static const String family = 'IBMPlexSans';
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  /// Page title: 22 SemiBold.
  static const TextStyle pageTitle = TextStyle(
    fontFamily: family,
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: 1.25,
    color: AppColors.textPrimary,
  );

  /// Section label: 12 Medium, uppercase (done by SectionHeader), tracked.
  static const TextStyle sectionLabel = TextStyle(
    fontFamily: family,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.9,
    color: AppColors.textSecondary,
  );

  /// Body: 15 Regular.
  static const TextStyle body = TextStyle(
    fontFamily: family,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.35,
    color: AppColors.textPrimary,
  );

  /// Row titles and values: 15 Medium.
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: family,
    fontSize: 15,
    fontWeight: FontWeight.w500,
    height: 1.35,
    color: AppColors.textPrimary,
  );

  /// Labels in key-value rows: 15 Regular, secondary colour.
  static const TextStyle label = TextStyle(
    fontFamily: family,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.35,
    color: AppColors.textSecondary,
  );

  /// Secondary line: 13 Regular, muted.
  static const TextStyle secondary = TextStyle(
    fontFamily: family,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.35,
    color: AppColors.textMuted,
  );

  /// Small medium text (badges, tabs counts): 12 Medium.
  static const TextStyle small = TextStyle(
    fontFamily: family,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  /// Numbers in metrics: tabular figures so columns line up.
  static const TextStyle metric = TextStyle(
    fontFamily: family,
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: 1.2,
    color: AppColors.textPrimary,
    fontFeatures: _tabular,
  );

  /// Inline numbers (counts, percentages).
  static const TextStyle number = TextStyle(
    fontFamily: family,
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    fontFeatures: _tabular,
  );

  /// App bar title.
  static const TextStyle appBarTitle = TextStyle(
    fontFamily: family,
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  /// Buttons.
  static const TextStyle button = TextStyle(
    fontFamily: family,
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );
}

class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(seedColor: AppColors.primary).copyWith(
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      primaryContainer: AppColors.primaryTint,
      onPrimaryContainer: AppColors.primary,
      secondary: AppColors.primary,
      onSecondary: AppColors.onPrimary,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      surfaceTint: AppColors.transparent,
      surfaceContainerLowest: AppColors.surface,
      surfaceContainerLow: AppColors.surface,
      surfaceContainer: AppColors.surface,
      surfaceContainerHigh: AppColors.surface,
      surfaceContainerHighest: AppColors.background,
      outline: AppColors.border,
      outlineVariant: AppColors.border,
      error: AppColors.error,
      onError: AppColors.onPrimary,
      shadow: AppColors.transparent,
    );

    final radius = BorderRadius.circular(AppSpacing.radius);
    final shape = RoundedRectangleBorder(borderRadius: radius);
    OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: color, width: width),
        );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: AppText.family,
      scaffoldBackgroundColor: AppColors.background,
      splashFactory: InkRipple.splashFactory,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: AppText.family,
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: AppColors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: AppSpacing.page,
        titleTextStyle: AppText.appBarTitle,
        shape: Border(bottom: BorderSide(color: AppColors.border)),
        iconTheme: IconThemeData(color: AppColors.textPrimary, size: 22),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      iconTheme: const IconThemeData(color: AppColors.primary, size: 22),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        hintStyle: AppText.body.copyWith(color: AppColors.textMuted),
        errorStyle: AppText.secondary.copyWith(color: AppColors.error),
        errorMaxLines: 2,
        border: inputBorder(AppColors.border),
        enabledBorder: inputBorder(AppColors.border),
        disabledBorder: inputBorder(AppColors.border),
        focusedBorder: inputBorder(AppColors.primary, 1.5),
        errorBorder: inputBorder(AppColors.error),
        focusedErrorBorder: inputBorder(AppColors.error, 1.5),
        prefixIconColor: AppColors.textMuted,
        suffixIconColor: AppColors.textMuted,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(64, 48)),
          shape: WidgetStatePropertyAll(shape),
          textStyle: const WidgetStatePropertyAll(AppText.button),
          elevation: const WidgetStatePropertyAll(0),
          foregroundColor: const WidgetStatePropertyAll(AppColors.onPrimary),
          overlayColor: const WidgetStatePropertyAll(AppColors.transparent),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return AppColors.border;
            if (states.contains(WidgetState.pressed)) {
              return AppColors.primaryPressed;
            }
            return AppColors.primary;
          }),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: shape,
          textStyle: AppText.button,
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: shape,
          textStyle: AppText.button,
          foregroundColor: AppColors.primary,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(64, 44)),
          textStyle: const WidgetStatePropertyAll(AppText.button),
          shape: WidgetStatePropertyAll(shape),
          side: const WidgetStatePropertyAll(
              BorderSide(color: AppColors.border)),
          overlayColor: const WidgetStatePropertyAll(AppColors.transparent),
          backgroundColor: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.selected)
                  ? AppColors.primary
                  : AppColors.surface),
          foregroundColor: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.selected)
                  ? AppColors.onPrimary
                  : AppColors.textSecondary),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: AppColors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: const BorderSide(color: AppColors.border),
        ),
        titleTextStyle: AppText.appBarTitle,
        contentTextStyle: AppText.body.copyWith(color: AppColors.textSecondary),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.surface,
        surfaceTintColor: AppColors.transparent,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.textPrimary,
        contentTextStyle: AppText.body.copyWith(color: AppColors.onPrimary),
        elevation: 0,
        shape: shape,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
        linearTrackColor: AppColors.progressTrack,
      ),
    );
  }
}
