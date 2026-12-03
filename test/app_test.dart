import 'package:flutter_test/flutter_test.dart';
import 'package:izleyelim/main.dart';
import 'package:izleyelim/state/app_state.dart';
import 'package:izleyelim/models/models.dart';
import 'package:material_ui/material_ui.dart' show Locale, Size, TextField;

void main() {
  testWidgets('üç sekme açılır ve dizi sohbeti spoiler gizler', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(IzleyelimApp(state: AppState(locale: const Locale('tr'))));
    expect(find.text('Cuma Akşamı'), findsOneWidget);

    await tester.tap(find.byTooltip('Dizilerim'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Karanlık Orman'));
    await tester.pumpAndSettle();

    // Ayşe S2B3'te, ben S1B5'teyim: Ayşe'nin bölümü gizli.
    expect(find.text('Senden önde'), findsOneWidget);
    await tester.tap(find.byTooltip('Sohbet').first);
    await tester.pumpAndSettle();

    expect(find.text('Bu bölümün sonu çok iyiydi!'), findsOneWidget);
    expect(find.textContaining('Mağaradaki kapı'), findsNothing);
    expect(find.textContaining('Spoiler gizlendi'), findsOneWidget);
  });

  testWidgets('Dizilerim’den izlediğim bir film eklenir', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = AppState(locale: const Locale('tr'));
    await tester.pumpWidget(IzleyelimApp(state: state));
    await tester.tap(find.byTooltip('Dizilerim'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Şu an izlediğimi ekle'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Soygun');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    final film = state.allTitles.firstWhere((t) => t.type == TitleType.film && t.name.contains('Soygun'));
    expect(find.text(film.name), findsOneWidget);
    await tester.tap(find.byTooltip('Ekle').first);
    await tester.pumpAndSettle();

    expect(find.text('İzlediğim filmler'), findsOneWidget);
    expect(state.myFilms.map((t) => t.id), [film.id]);
  });
}
