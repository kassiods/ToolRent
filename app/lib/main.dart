import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/supabase_auth_repository.dart';
import 'ui/screens/boas_vindas_screen.dart';

/// Ponto de entrada do ToolRent.
///
/// Mostra o app imediatamente e configura o Supabase no primeiro login real.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Future<void>? inicializacao;
  runApp(
    ToolRentApp(
      authRepository: SupabaseAuthRepository(
        inicializar: () => inicializacao ??= _configurarSupabase(),
      ),
    ),
  );
}

Future<void> _configurarSupabase() async {
  await dotenv.load();
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL'] ?? '',
    publishableKey: dotenv.env['SUPABASE_ANON_KEY'] ?? '',
  );
}

class ToolRentApp extends StatelessWidget {
  const ToolRentApp({super.key, this.authRepository});

  /// Injeção para testes: sem ela, usa o repositório real do Supabase.
  final AuthRepository? authRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ToolRent',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.claro,
      home: BoasVindasScreen(
        authRepository: authRepository ?? SupabaseAuthRepository(),
      ),
    );
  }
}
