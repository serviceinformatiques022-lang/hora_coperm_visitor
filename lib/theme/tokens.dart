// Jetons du design system « PAC-CI Mobile ».
// À terme, ce fichier doit vivre dans le package partagé `pac_ci_ui`.
import 'package:flutter/material.dart';

abstract final class PacColors {
  static const primary = Color(0xFF3D6AB0);
  static const primaryDark = Color(0xFF3862A2);
  static const primarySoft = Color(0xFFE8EEF7);
  static const onPrimary = Color(0xFFFFFFFF);
  static const background = Color(0xFFF6F7F8);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFEBEDF0);
  static const borderInput = Color(0xFFDCE0E3);
  static const ink = Color(0xFF1C2126);
  static const inkBody = Color(0xFF2A2E33);
  static const inkMuted = Color(0xFF6D747F);
  static const inkDisabled = Color(0xFF7A818A);
  static const success = Color(0xFF4E8247);
  static const successStrong = Color(0xFF3E7A37);
  static const successSoft = Color(0xFFEBF5EA);
  static const warningStrong = Color(0xFF9A5A12);
  static const warningSoft = Color(0xFFFDF1E4);
  static const dangerStrong = Color(0xFFB8372B);
  static const dangerSoft = Color(0xFFFDECEA);
  static const logoBlue = Color(0xFF3D6AB0);
  static const logoRed = Color(0xFFD34335);
  static const logoOrange = Color(0xFFDB873A);
  static const logoGreen = Color(0xFF609954);
}

abstract final class PacSpace {
  static const s1 = 4.0, s2 = 8.0, s3 = 12.0, s4 = 16.0, s5 = 20.0, s6 = 24.0, s8 = 32.0;
}

abstract final class PacRadius {
  static const sm = 4.0, md = 6.0, lg = 8.0, xl = 16.0, full = 999.0;
}

abstract final class PacSize {
  static const controlHeight = 48.0;
  static const appBarHeight = 56.0;
  static const tileMinHeight = 64.0;
  static const icon = 24.0;
}

abstract final class PacShadow {
  static const card = [
    BoxShadow(color: Color(0x0F1C2126), blurRadius: 2, offset: Offset(0, 1)),
  ];
  static const raised = [
    BoxShadow(color: Color(0x1A1C2126), blurRadius: 12, offset: Offset(0, 4)),
  ];
}

abstract final class PacText {
  /// Police embarquée dans `assets/fonts/ibm_plex_sans` (400, 500, 600, 700).
  static const fontFamily = 'IBM Plex Sans';

  static TextStyle _s(double size, double height, FontWeight w) => TextStyle(
      fontFamily: fontFamily, fontSize: size, height: height / size, fontWeight: w);

  static final display = _s(24, 30, FontWeight.w700);
  static final title = _s(20, 26, FontWeight.w700);
  static final heading = _s(17, 24, FontWeight.w600);
  static final body = _s(15, 22, FontWeight.w400);
  static final bodyStrong = _s(15, 22, FontWeight.w600);
  static final label = _s(14, 20, FontWeight.w600);
  static final caption = _s(13, 18, FontWeight.w400);
  static final overline = _s(11, 16, FontWeight.w600).copyWith(letterSpacing: 0.66);
  static final numeric = _s(15, 22, FontWeight.w500)
      .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
