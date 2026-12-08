import 'package:flutter/material.dart';
import 'package:jagaujian/inti/konstanta/palet_warna.dart';

/// Menyediakan ThemeData mode terang dan gelap sesuai arah desain Editorial Sekolah Modern.
class TemaAplikasi {
  TemaAplikasi._();

  static ThemeData buatTemaTerang() {
    const skema = ColorScheme(
      brightness: Brightness.light,
      primary: PaletWarna.warnaUtamaTerang,
      onPrimary: Colors.white,
      secondary: PaletWarna.warnaSekunderTerang,
      onSecondary: Colors.white,
      tertiary: PaletWarna.warnaAksenTerang,
      onTertiary: PaletWarna.warnaUtamaTerang,
      error: PaletWarna.warnaBahayaTerang,
      onError: Colors.white,
      surface: PaletWarna.permukaanKartuTerang,
      onSurface: PaletWarna.teksUtamaTerang,
      surfaceContainerHighest: PaletWarna.permukaanSekunderTerang,
      onSurfaceVariant: PaletWarna.teksSekunderTerang,
      outline: PaletWarna.garisFokusTerang,
      outlineVariant: PaletWarna.garisBatasTerang,
    );

    return _bangunTemaDariSkema(
      skema: skema,
      latar: PaletWarna.latarUtamaTerang,
      teksUtama: PaletWarna.teksUtamaTerang,
      teksSekunder: PaletWarna.teksSekunderTerang,
      batasKartu: PaletWarna.garisBatasTerang,
      batasInput: PaletWarna.garisFokusTerang,
    );
  }

  static ThemeData buatTemaGelap() {
    const skema = ColorScheme(
      brightness: Brightness.dark,
      primary: PaletWarna.warnaUtamaGelap,
      onPrimary: PaletWarna.latarUtamaGelap,
      secondary: PaletWarna.warnaSekunderGelap,
      onSecondary: PaletWarna.latarUtamaGelap,
      tertiary: PaletWarna.warnaAksenGelap,
      onTertiary: PaletWarna.latarUtamaGelap,
      error: PaletWarna.warnaBahayaGelap,
      onError: PaletWarna.latarUtamaGelap,
      surface: PaletWarna.permukaanKartuGelap,
      onSurface: PaletWarna.teksUtamaGelap,
      surfaceContainerHighest: PaletWarna.permukaanSekunderGelap,
      onSurfaceVariant: PaletWarna.teksSekunderGelap,
      outline: PaletWarna.garisFokusGelap,
      outlineVariant: PaletWarna.garisBatasGelap,
    );

    return _bangunTemaDariSkema(
      skema: skema,
      latar: PaletWarna.latarUtamaGelap,
      teksUtama: PaletWarna.teksUtamaGelap,
      teksSekunder: PaletWarna.teksSekunderGelap,
      batasKartu: PaletWarna.garisBatasGelap,
      batasInput: PaletWarna.garisFokusGelap,
    );
  }

  static ThemeData _bangunTemaDariSkema({
    required ColorScheme skema,
    required Color latar,
    required Color teksUtama,
    required Color teksSekunder,
    required Color batasKartu,
    required Color batasInput,
  }) {
    final tipografi = TextTheme(
      displaySmall: TextStyle(
        fontFamily: 'SourceSerif4',
        fontSize: 36,
        letterSpacing: -1.1,
        fontWeight: FontWeight.w700,
        color: teksUtama,
        height: 1.2,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'SourceSerif4',
        fontSize: 25,
        letterSpacing: -.65,
        fontWeight: FontWeight.w600,
        color: teksUtama,
        height: 1.25,
      ),
      titleLarge: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: teksUtama,
        height: 1.3,
      ),
      titleMedium: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: teksUtama,
        height: 1.35,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: teksUtama,
        height: 1.55,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: teksUtama,
        height: 1.5,
      ),
      bodySmall: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: teksSekunder,
        height: 1.4,
      ),
      labelLarge: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: teksUtama,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: skema,
      scaffoldBackgroundColor: latar,
      fontFamily: 'PlusJakartaSans',
      textTheme: tipografi,
      appBarTheme: AppBarTheme(
        backgroundColor: latar,
        foregroundColor: teksUtama,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: tipografi.titleLarge,
        shape: Border(bottom: BorderSide(color: batasKartu, width: 1)),
      ),
      cardTheme: CardThemeData(
        color: skema.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: batasKartu, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: skema.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        labelStyle: TextStyle(color: teksSekunder, fontWeight: FontWeight.w500),
        hintStyle: TextStyle(color: teksSekunder.withValues(alpha: 0.85)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: batasInput, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: batasInput, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: skema.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: skema.error, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: const TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          side: BorderSide(color: batasInput, width: 1.2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: const TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      dividerTheme: DividerThemeData(color: batasKartu, thickness: 1, space: 1),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: skema.surface,
        height: 68,
        indicatorColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final terpilih = states.contains(WidgetState.selected);
          return IconThemeData(
            color: terpilih ? skema.primary : teksSekunder,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final terpilih = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 12,
            fontWeight: terpilih ? FontWeight.w700 : FontWeight.w500,
            color: terpilih ? skema.primary : teksSekunder,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: skema.surface,
        indicatorColor: skema.primary.withValues(alpha: 0.14),
        selectedIconTheme: IconThemeData(color: skema.primary),
        unselectedIconTheme: IconThemeData(color: teksSekunder),
        selectedLabelTextStyle: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: skema.primary,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: teksSekunder,
        ),
      ),
    );
  }
}
