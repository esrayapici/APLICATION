import 'package:flutter_test/flutter_test.dart' hide Matcher;
import 'package:izleyelim/data/mock_data.dart' as data;
import 'package:izleyelim/logic/matching.dart';
import 'package:izleyelim/logic/spoiler.dart';
import 'package:izleyelim/models/models.dart';
import 'package:izleyelim/state/app_state.dart';

void main() {
  final series = data.titles.firstWhere((t) => t.id == 'd1'); // [8, 8, 6]

  group('SpoilerGuard', () {
    test('ortak ilerleme, geride olanın ilerlemesidir', () {
      expect(SpoilerGuard.sharedProgress(const EpisodeRef(1, 5), const EpisodeRef(2, 3)),
          const EpisodeRef(1, 5));
    });

    test('izlemediğin bölümün mesajı gizlenir', () {
      final m = EpisodeMessage(authorId: 'ayse', friendId: 'ayse', titleId: 'd1',
          episode: const EpisodeRef(2, 1), text: 'spoiler', sentAt: DateTime(2026));
      expect(SpoilerGuard.canSee(m, const EpisodeRef(1, 8)), isFalse);
      expect(SpoilerGuard.canSee(m, const EpisodeRef(2, 1)), isTrue);
    });

    test('yalnızca ikinizin de izlediği bölüme yazabilirsin', () {
      const me = EpisodeRef(2, 2);
      const friend = EpisodeRef(1, 4);
      expect(SpoilerGuard.canPost(const EpisodeRef(1, 4), me, friend), isTrue);
      expect(SpoilerGuard.canPost(const EpisodeRef(1, 5), me, friend), isFalse);
      expect(SpoilerGuard.canPost(EpisodeRef.none, me, friend), isFalse);
    });

    test('sonraki bölüm sezon geçişini bilir', () {
      expect(SpoilerGuard.nextEpisode(series, const EpisodeRef(1, 8)), const EpisodeRef(2, 1));
      expect(SpoilerGuard.nextEpisode(series, const EpisodeRef(3, 6)), isNull);
      expect(SpoilerGuard.watchedCount(series, const EpisodeRef(2, 1)), 9);
    });
  });

  group('Matcher', () {
    test('herkes beğenirse eşleşme olur', () {
      final likes = {'me': {'f1'}, 'ayse': {'f1', 'f3'}};
      expect(Matcher.isMatch('f1', ['me', 'ayse'], likes), isTrue);
      expect(Matcher.isMatch('f3', ['me', 'ayse'], likes), isFalse);
    });

    test('grubun abonelikleri dışındaki yapımlar gösterilmez', () {
      final list = Matcher.watchable(data.titles, {Platform.mubi});
      expect(list.map((t) => t.id), ['f2']);
    });
  });

  test('aramayla izlediğim film ve diziyi listeme eklerim, kaydedilir ve çıkarırım', () async {
    final app = AppState();
    List<MediaTitle>? saved;
    app.onCustomTitlesChanged = (l) => saved = l;
    const film = MediaTitle(id: 'movie-77', name: 'Yeni Film', type: TitleType.film, year: 2024, genres: [], platforms: {});
    const dizi = MediaTitle(id: 'tv-88', name: 'Yeni Dizi', type: TitleType.dizi, year: 2024, genres: [], platforms: {});
    app.searchSource = (q, lang) async => [film, dizi];
    app.completeSource = (t) async => t.type == TitleType.dizi
        ? MediaTitle(id: t.id, name: t.name, type: t.type, year: t.year, genres: const [], platforms: const {}, seasons: const [4])
        : t;

    final results = await app.search('yeni');
    expect(results.map((t) => t.id), containsAll(['movie-77', 'tv-88']));

    await app.addWatching(film);
    final added = await app.addWatching(dizi);
    expect(added.seasons, [4]);
    expect(app.myFilms.map((t) => t.id), ['movie-77']);
    expect(app.mySeries.map((t) => t.id), contains('tv-88'));
    expect(saved!.map((t) => t.id), ['movie-77', 'tv-88']);

    // Kaydedilen JSON geri yüklenebilir.
    final copy = MediaTitle.fromJson(saved!.last.toJson());
    expect(copy.seasons, [4]);
    expect(copy.type, TitleType.dizi);

    app.removeFromMyList(film);
    expect(app.myFilms, isEmpty);
  });

  test('arama kaynağı yoksa katalogda arar', () async {
    final app = AppState();
    final r = await app.search('karanlık');
    expect(r.map((t) => t.name), contains('Karanlık Orman'));
  });
}
