import 'package:flutter_test/flutter_test.dart';
import 'package:previsao_do_tempo/main.dart';

void main() {
  testWidgets('mostra a tela de busca', (tester) async {
    await tester.pumpWidget(const PrevisaoApp());

    expect(find.text('Previsão do Tempo'), findsOneWidget);
    expect(find.text('Digite o nome de uma cidade'), findsOneWidget);
  });
}
