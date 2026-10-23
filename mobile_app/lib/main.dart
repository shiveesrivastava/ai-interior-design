import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const AiInteriorDesignApp());
}

class AiInteriorDesignApp extends StatelessWidget {
  const AiInteriorDesignApp({super.key});

  // Dark charcoal + sage palette inspired by the supplied smart-home reference.
  static const Color ink = Color(0xFF0D120F);
  static const Color canvas = Color(0xFF111713);
  static const Color surface = Color(0xFF171E1A);
  static const Color surfaceRaised = Color(0xFF202923);
  static const Color sage = Color(0xFFAEC3A6);
  static const Color sageBright = Color(0xFFC8D7BB);
  static const Color sageDeep = Color(0xFF35483A);
  static const Color text = Color(0xFFF1F4EE);
  static const Color textMuted = Color(0xFFAAB5AA);
  static const Color outline = Color(0xFF3A473E);
  static const Color danger = Color(0xFFE49A98);

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.dark(
      primary: sage,
      onPrimary: ink,
      primaryContainer: sageDeep,
      onPrimaryContainer: sageBright,
      secondary: sageBright,
      onSecondary: ink,
      secondaryContainer: const Color(0xFF2D3B31),
      onSecondaryContainer: sageBright,
      surface: surface,
      onSurface: text,
      surfaceContainerHighest: surfaceRaised,
      onSurfaceVariant: textMuted,
      outline: outline,
      outlineVariant: const Color(0xFF2C382F),
      error: danger,
      onError: ink,
      errorContainer: const Color(0xFF422322),
      onErrorContainer: const Color(0xFFFFDAD7),
    );

    final baseTextTheme = ThemeData.dark().textTheme.apply(
          bodyColor: text,
          displayColor: text,
        );

    TextStyle? sageText(TextStyle? style) => GoogleFonts.poppins(
          textStyle: style,
          color: style?.color ?? text,
        );

    final textTheme = baseTextTheme.copyWith(
      displayLarge: sageText(baseTextTheme.displayLarge),
      displayMedium: sageText(baseTextTheme.displayMedium),
      displaySmall: sageText(baseTextTheme.displaySmall),
      headlineLarge: sageText(baseTextTheme.headlineLarge),
      headlineMedium: sageText(baseTextTheme.headlineMedium),
      headlineSmall: sageText(baseTextTheme.headlineSmall),
      titleLarge: sageText(baseTextTheme.titleLarge),
      titleMedium: sageText(baseTextTheme.titleMedium),
      titleSmall: sageText(baseTextTheme.titleSmall),
      bodyLarge: sageText(baseTextTheme.bodyLarge),
      bodyMedium: sageText(baseTextTheme.bodyMedium),
      bodySmall: sageText(baseTextTheme.bodySmall),
      labelLarge: sageText(baseTextTheme.labelLarge),
      labelMedium: sageText(baseTextTheme.labelMedium),
      labelSmall: sageText(baseTextTheme.labelSmall),
    );

    return MaterialApp(
      title: 'ROOMAI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colorScheme,
        brightness: Brightness.dark,
        useMaterial3: true,
        textTheme: textTheme,
        scaffoldBackgroundColor: canvas,
        splashColor: sage.withValues(alpha: 0.12),
        highlightColor: sage.withValues(alpha: 0.08),
        appBarTheme: AppBarTheme(
          centerTitle: false,
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: canvas,
          surfaceTintColor: Colors.transparent,
          foregroundColor: text,
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: text,
          ),
        ),
        cardTheme: CardThemeData(
          color: surface,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: outline),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 54),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            elevation: 0,
            backgroundColor: sage,
            foregroundColor: ink,
            disabledBackgroundColor: surfaceRaised,
            disabledForegroundColor: textMuted,
            textStyle: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 54),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            foregroundColor: sageBright,
            side: const BorderSide(color: outline, width: 1.2),
            textStyle: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: sageBright,
            textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: surface,
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          labelStyle: const TextStyle(color: textMuted),
          hintStyle: const TextStyle(color: Color(0xFF718076)),
          counterStyle: const TextStyle(color: textMuted),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: outline),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: outline),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: sage, width: 1.5),
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: surfaceRaised,
          contentTextStyle: GoogleFonts.poppins(color: text),
          actionTextColor: sageBright,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        progressIndicatorTheme: const ProgressIndicatorThemeData(color: sage),
      ),
      home: const SplashScreen(),
    );
  }
}

// Compatibility alias for the starter widget test; the app itself uses the
// more descriptive AiInteriorDesignApp name above.
class MyApp extends AiInteriorDesignApp {
  const MyApp({super.key});
}