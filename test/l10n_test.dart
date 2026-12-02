import 'package:flutter_test/flutter_test.dart';
import 'package:izleyelim/l10n/l10n_helpers.dart';
import 'package:izleyelim/main.dart';
import 'package:izleyelim/models/models.dart';
import 'package:izleyelim/state/app_state.dart';
import 'package:material_ui/material_ui.dart' show Locale, Size;

void main() {
  Future<void> pumpApp(WidgetTester tester, AppState state) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(IzleyelimApp(state: state));
    await tester.pumpAndSettle();
  }

  for (final (code, matchTab, seriesTab, emptyHint, group) in [
    ('tr', 'Eşleş', 'Dizilerim', 'BU AKŞAM KİMLE?', 'Cuma Akşamı'),
    ('ro', 'Potrivire', 'Serialele mele', 'CU CINE PRIVIM DIN SEARĂ?', 'Vineri seara'),
    ('en', 'Match', 'My series', "WHO'S WATCHING TONIGHT?", 'Friday Night'),
  ]) {
    testWidgets('uygulama $code dilinde açılır', (tester) async {
      await pumpApp(tester, AppState(locale: Locale(code)));
      expect(find.text(emptyHint), findsOneWidget);
      expect(find.byTooltip(matchTab), findsOneWidget);
      expect(find.byTooltip(seriesTab), findsOneWidget);
      expect(find.text(group), findsOneWidget);
    });
  }

  testWidgets('Profil’den dil değişince arayüz ve kayıt güncellenir', (tester) async {
    Locale? saved;
    final state = AppState(locale: const Locale('tr'), onLocaleChanged: (l) => saved = l);
    await pumpApp(tester, state);

    await tester.tap(find.byTooltip('Profil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Română'));
    await tester.pumpAndSettle();

    expect(saved, const Locale('ro'));
    expect(find.text('Abonamentele mele'), findsOneWidget);
    expect(find.byTooltip('Serialele mele'), findsOneWidget);
  });

  test('bölüm etiketleri dile göre', () async {
    final tr = await L10n.delegate.load(const Locale('tr'));
    final ro = await L10n.delegate.load(const Locale('ro'));
    final en = await L10n.delegate.load(const Locale('en'));
    const ep = EpisodeRef(2, 5);
    expect(episodeLabel(tr, ep), 'S2B5');
    expect(episodeLabel(ro, ep), 'S2E5');
    expect(episodeLabel(en, ep), 'S2E5');
    expect(en.friendsWatching(1), '1 friend watching');
    expect(ro.friendsWatching(3), '3 prieteni urmăresc');
    expect(tr.friendsWatching(3), '3 arkadaş izliyor');
  });

  test('TMDB dili seçili dile uyar', () {
    expect(AppState(locale: const Locale('ro')).catalogLanguage, 'ro-RO');
    expect(AppState(locale: const Locale('en')).catalogLanguage, 'en-US');
    expect(AppState(locale: const Locale('tr')).catalogLanguage, 'tr-TR');
  });
}
