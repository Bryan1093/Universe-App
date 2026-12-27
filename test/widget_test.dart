import 'package:astralis_cosmos/app.dart';
import 'package:astralis_cosmos/data/repositories/progress_repository.dart';
import 'package:astralis_cosmos/data/services/nasa_api_service.dart';
import 'package:astralis_cosmos/presentation/screens/cosmic_detail_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'AstralisApp loads 7-API shell, navigates Hoy/Radar/Explorar/Lab, and completes quiz',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      AstralisApp(
        progressRepository: InMemoryProgressRepository(),
        nasaApiService: OfflineNasaApiService(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('ASTRALIS'), findsOneWidget);
    expect(find.text('GALERÍAS POR TELESCOPIO (FOTOS REALES)'), findsOneWidget);
    expect(find.text('¿Qué vio el universo el día que naciste?'), findsOneWidget);

    // Navigate to Radar tab
    await tester.tap(find.text('Radar'));
    await tester.pumpAndSettle();
    expect(find.text('TELEMETRÍA NASA EN TIEMPO REAL'), findsOneWidget);

    // Navigate to Explorar and open TON 618 detail + answer quiz
    await tester.tap(find.text('Explorar'));
    await tester.pumpAndSettle();
    expect(find.text('TON 618'), findsOneWidget);

    await tester.tap(find.text('TON 618'));
    await tester.pumpAndSettle();

    final detailScroll = find
        .descendant(
          of: find.byType(CosmicDetailScreen),
          matching: find.byType(Scrollable),
        )
        .first;

    final whatIfTitle = find.text('¿QUÉ PASARÍA SI VIAJARAS AHÍ?');
    await tester.scrollUntilVisible(whatIfTitle, 200, scrollable: detailScroll);
    expect(whatIfTitle, findsOneWidget);

    final quizOption =
        find.text('Varios sistemas solares enteros lado a lado');
    await tester.scrollUntilVisible(quizOption, 200, scrollable: detailScroll);
    await tester.pumpAndSettle();
    await tester.tap(quizOption);
    await tester.pumpAndSettle();
    expect(find.textContaining('¡Correcto!'), findsOneWidget);

    // Return to shell and navigate Lab (Simulador + Cielo 360°)
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lab'));
    await tester.pumpAndSettle();
    expect(find.text('ESCALA CÓSMICA'), findsOneWidget);

    await tester.tap(find.text('Cielo 360°'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Deslizá para girar 360°'), findsOneWidget);
  });
}
