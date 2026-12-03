import 'package:flutter_test/flutter_test.dart';
import 'package:tp7/main.dart';

void main() {
  testWidgets('L’application affiche l’écran de connexion', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.text('Login to your account'), findsOneWidget);
  });
}
