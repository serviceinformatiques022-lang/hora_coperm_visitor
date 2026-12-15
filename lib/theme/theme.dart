import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'tokens.dart';

export 'tokens.dart';

ThemeData pacTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: PacColors.primary,
    onPrimary: PacColors.onPrimary,
    primaryContainer: PacColors.primarySoft,
    onPrimaryContainer: PacColors.primary,
    secondary: PacColors.primaryDark,
    onSecondary: PacColors.onPrimary,
    error: PacColors.dangerStrong,
    onError: PacColors.onPrimary,
    errorContainer: PacColors.dangerSoft,
    onErrorContainer: PacColors.dangerStrong,
    surface: PacColors.surface,
    onSurface: PacColors.inkBody,
    onSurfaceVariant: PacColors.inkMuted,
    outline: PacColors.borderInput,
    outlineVariant: PacColors.border,
  );

  final text = TextTheme(
    headlineSmall: PacText.display,
    titleLarge: PacText.title,
    titleMedium: PacText.heading,
    bodyLarge: PacText.body,
    bodyMedium: PacText.body,
    labelLarge: PacText.label,
    bodySmall: PacText.caption,
    labelSmall: PacText.overline,
  ).apply(bodyColor: PacColors.inkBody, displayColor: PacColors.ink);

  final controlShape =
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(PacRadius.md));

  OutlineInputBorder inputBorder(Color color, [double width = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(PacRadius.md),
        borderSide: BorderSide(color: color, width: width),
      );

  return ThemeData(
    useMaterial3: true,
    fontFamily: PacText.fontFamily,
    colorScheme: scheme,
    textTheme: text,
    scaffoldBackgroundColor: PacColors.background,
    appBarTheme: AppBarTheme(
      backgroundColor: PacColors.primary,
      foregroundColor: PacColors.onPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      toolbarHeight: PacSize.appBarHeight,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      titleTextStyle: PacText.title.copyWith(color: PacColors.onPrimary),
    ),
    cardTheme: CardTheme(
      color: PacColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PacRadius.lg),
        side: const BorderSide(color: PacColors.border),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        foregroundColor: PacColors.onPrimary,
        disabledForegroundColor: PacColors.inkDisabled,
        minimumSize: const Size(64, PacSize.controlHeight),
        shape: controlShape,
        textStyle: PacText.label,
      ).copyWith(
        backgroundColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.disabled)) return PacColors.border;
          if (s.contains(WidgetState.pressed)) return PacColors.primaryDark;
          return PacColors.primary;
        }),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: PacColors.primary,
        backgroundColor: PacColors.surface,
        side: const BorderSide(color: PacColors.primary),
        minimumSize: const Size(64, PacSize.controlHeight),
        shape: controlShape,
        textStyle: PacText.label,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: PacColors.primary,
        minimumSize: const Size(48, PacSize.controlHeight),
        textStyle: PacText.label,
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: PacColors.primary,
      foregroundColor: PacColors.onPrimary,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: PacColors.primary),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: PacColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      hintStyle: PacText.body.copyWith(color: PacColors.inkMuted),
      prefixIconColor: PacColors.inkMuted,
      suffixIconColor: PacColors.inkMuted,
      errorStyle: PacText.caption.copyWith(color: PacColors.dangerStrong),
      border: inputBorder(PacColors.borderInput),
      enabledBorder: inputBorder(PacColors.borderInput),
      focusedBorder: inputBorder(PacColors.primary, 2),
      errorBorder: inputBorder(PacColors.dangerStrong),
      focusedErrorBorder: inputBorder(PacColors.dangerStrong, 2),
    ),
    dividerTheme:
        const DividerThemeData(color: PacColors.border, thickness: 1, space: 1),
    listTileTheme: ListTileThemeData(
      minVerticalPadding: PacSpace.s3,
      contentPadding: const EdgeInsets.symmetric(horizontal: PacSpace.s4),
      titleTextStyle: PacText.bodyStrong.copyWith(color: PacColors.inkBody),
      subtitleTextStyle: PacText.caption.copyWith(color: PacColors.inkMuted),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: PacColors.surface,
      indicatorColor: PacColors.primarySoft,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 64,
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? PacColors.primary
                : PacColors.inkMuted,
          )),
      labelTextStyle: WidgetStateProperty.resolveWith((s) => PacText.caption.copyWith(
            fontWeight:
                s.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w400,
            color: s.contains(WidgetState.selected)
                ? PacColors.primary
                : PacColors.inkMuted,
          )),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: PacColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(PacRadius.xl)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: PacColors.ink,
      contentTextStyle: PacText.body.copyWith(color: PacColors.onPrimary),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PacRadius.md)),
    ),
  );
}
