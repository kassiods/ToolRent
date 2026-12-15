import 'package:flutter_test/flutter_test.dart';
import 'package:toolrent_app/main.dart';
import 'package:toolrent_app/ui/screens/boas_vindas_screen.dart';
import 'package:toolrent_app/ui/screens/login_screen.dart';

import 'support/fake_auth_repository.dart';

void main() {
  testWidgets('a abertura do app apresenta a marca e o acesso ao login', (
    tester,
  ) async {
    await tester.pumpWidget(ToolRentApp(authRepository: FakeAuthRepository()));
    await tester.pumpAndSettle();

    expect(find.byType(BoasVindasScreen), findsOneWidget);
    expect(find.text('ToolRent', findRichText: true), findsOneWidget);
    expect(
      find.textContaining('tirar a obra do papel.', findRichText: true),
      findsOneWidget,
    );

    final acesso = find.text('Acessar ToolRent');
    await tester.ensureVisible(acesso);
    await tester.pumpAndSettle();
    await tester.tap(acesso);
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.tap(find.text('Voltar'));
    await tester.pumpAndSettle();
    expect(find.byType(BoasVindasScreen), findsOneWidget);
  });
}
