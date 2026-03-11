import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'zen_palette.dart';

class TypographyEngine {
  static ThemeData buildTheme({required ThemeData base}) {
    final textTheme = TextTheme(
      displayLarge: GoogleFonts.lora(fontWeight: FontWeight.w600, color: ZenPalette.slate),
      displayMedium: GoogleFonts.lora(fontWeight: FontWeight.w600, color: ZenPalette.slate),
      headlineSmall: GoogleFonts.lora(fontWeight: FontWeight.w600, color: ZenPalette.slate),
      bodyLarge: GoogleFonts.inter(color: ZenPalette.slate, height: 1.4),
      bodyMedium: GoogleFonts.inter(color: ZenPalette.mutedText, height: 1.35),
      labelLarge: GoogleFonts.inter(fontWeight: FontWeight.w600, color: ZenPalette.slate),
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        elevation: 0,
        backgroundColor: ZenPalette.cream,
        foregroundColor: ZenPalette.slate,
      ),
      cardTheme: CardTheme(
        elevation: 0,
        color: Colors.white.withOpacity(0.58),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withOpacity(0.75),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: ZenPalette.sage.withOpacity(0.35)),
        ),
      ),
    );
  }
}
