import 'package:flutter/material.dart';

import 'transicao_android.dart';

/// Identidade visual da Sprint 5. Consulte design.md para usos e contrastes.
class AppTheme {
  AppTheme._();

  static const laranjaPrincipal = Color(0xFFA74600);
  static const laranjaDestaque = Color(0xFFE56700);
  static const laranjaSuave = Color(0xFFFFF0E2);
  static const laranjaSobreFoto = Color(0xFFFFB784);
  static const fundoClaro = Color(0xFFF8F6F2);
  static const papelQuente = Color(0xFFFFF9F3);
  static const texto = Color(0xFF261E18);
  static const textoSecundario = Color(0xFF6E6258);
  static const borda = Color(0xFFE8E1D9);
  static const bordaCampo = Color(0xFFDCD4CA);
  static const branco = Colors.white;
  static const oficinaEscura = Color(0xFF281710);
  static const oficinaLaranja = Color(0xFF703714);
  static const textoSobreFoto = Color(0xFFFFF8F0);
  static const textoSuaveSobreFoto = Color(0xFFF1DFD0);
  static const verdeSucesso = Color(0xFF256147);
  static const fundoSucesso = Color(0xFFE6F3EA);
  static const textoAtencao = Color(0xFF8B4900);
  static const fundoAtencao = Color(0xFFFFF0DA);
  static const vermelhoErro = Color(0xFF9A352B);
  static const fundoErro = Color(0xFFFAE8E5);

  static const fotoOficina = 'assets/images/oficina.jpg';
  static const espacoXs = 4.0;
  static const espacoSm = 8.0;
  static const espacoMd = 16.0;
  static const espacoLg = 24.0;
  static const espacoXl = 40.0;
  static const raioBorda = 14.0;
  static const raioControle = 9.0;
  static const larguraPainel = 1180.0;
  static const larguraCadastro = 960.0;

  static const formatoControle = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(raioControle)),
  );

  static ButtonStyle get botaoSobreFoto => FilledButton.styleFrom(
    backgroundColor: laranjaSobreFoto,
    foregroundColor: oficinaEscura,
    shape: formatoControle,
    minimumSize: const Size(0, 48),
  );

  static ThemeData get claro {
    final esquema = ColorScheme.fromSeed(seedColor: laranjaPrincipal).copyWith(
      primary: laranjaPrincipal,
      onPrimary: branco,
      primaryContainer: laranjaSuave,
      onPrimaryContainer: laranjaPrincipal,
      surface: branco,
      onSurface: texto,
      onSurfaceVariant: textoSecundario,
      surfaceContainerLow: fundoClaro,
      surfaceContainerHigh: papelQuente,
      outline: bordaCampo,
      outlineVariant: borda,
      error: vermelhoErro,
      errorContainer: fundoErro,
      onErrorContainer: vermelhoErro,
    );
    final base = ThemeData(useMaterial3: true, colorScheme: esquema);
    final tipos = base.textTheme;
    const formatoCartao = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(raioBorda)),
      side: BorderSide(color: borda),
    );

    return base.copyWith(
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          ...base.pageTransitionsTheme.builders,
          TargetPlatform.android: const TransicaoAndroid(),
        },
      ),
      scaffoldBackgroundColor: fundoClaro,
      textTheme: tipos.copyWith(
        headlineLarge: tipos.headlineLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -1.2,
        ),
        headlineSmall: tipos.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
        ),
        titleLarge: tipos.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        titleMedium: tipos.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: branco,
        foregroundColor: texto,
        surfaceTintColor: Colors.transparent,
        shape: Border(bottom: BorderSide(color: borda)),
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: const CardThemeData(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: branco,
        shape: formatoCartao,
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: branco,
        shape: formatoCartao,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: espacoMd),
          minimumSize: const Size(0, 44),
          shape: formatoControle,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: texto,
          minimumSize: const Size(0, 44),
          side: const BorderSide(color: bordaCampo),
          shape: formatoControle,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        elevation: 0,
        backgroundColor: laranjaPrincipal,
        foregroundColor: branco,
        shape: formatoControle,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: branco,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(raioControle)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(raioControle)),
          borderSide: BorderSide(color: bordaCampo),
        ),
      ),
    );
  }
}
