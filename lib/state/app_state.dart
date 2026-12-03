import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/widgets.dart';

import '../data/mock_data.dart' as data;
import '../logic/matching.dart';
import '../logic/spoiler.dart';
import '../models/models.dart';
import '../services/social_service.dart';

/// Uygulama durumu. Giriş yapılmadıysa örnek veriyle (bellekte) çalışır;
/// [connect] çağrılınca arkadaşlar, ilerleme ve sohbet Firebase ile senkronlanır.
class AppState extends ChangeNotifier {
  AppState({List<MediaTitle>? catalog, Locale? locale, this.onLocaleChanged})
      : _catalog = catalog ?? data.titles,
        // ignore: prefer_initializing_formals
        _locale = locale;

  List<MediaTitle> _catalog;
  bool loadingCatalog = false;

  // ---------- Dil ----------

  Locale? _locale;

  /// Kullanıcının seçtiği dil; null ise telefonun dili kullanılır.
  Locale? get locale => _locale;

  /// Dil değişince çağrılır (seçimi cihaza kaydetmek için).
  final void Function(Locale? locale)? onLocaleChanged;

  /// Telefonun dili ya da seçilen dil; desteklenmiyorsa İngilizce.
  Locale get effectiveLocale {
    final wanted = _locale ?? PlatformDispatcher.instance.locale;
    return switch (wanted.languageCode) {
      'tr' => const Locale('tr'),
      'ro' => const Locale('ro'),
      _ => const Locale('en'),
    };
  }

  /// TMDB'nin beklediği dil kodu (tür adları ve özetler bu dilde gelir).
  String get catalogLanguage => switch (effectiveLocale.languageCode) {
        'tr' => 'tr-TR',
        'ro' => 'ro-RO',
        _ => 'en-US',
      };

  void setLocale(Locale? locale) {
    if (locale == _locale) return;
    _locale = locale;
    onLocaleChanged?.call(locale);
    notifyListeners();
    if (_catalogSource != null) _reloadCatalog();
  }

  // ---------- Katalog ----------

  Future<List<MediaTitle>> Function(String language)? _catalogSource;

  /// Kataloğu gerçek kaynaktan (TMDB) seçili dilde yükler; hata olursa örnek veride kalır.
  Future<void> loadCatalog(Future<List<MediaTitle>> Function(String language) source) {
    _catalogSource = source;
    return _reloadCatalog();
  }

  Future<void> _reloadCatalog() async {
    final source = _catalogSource;
    if (source == null) return;
    loadingCatalog = true;
    notifyListeners();
    try {
      final list = await source(catalogLanguage);
      if (list.isNotEmpty) {
        final ids = {for (final t in list) t.id};
        _catalog = [...list, ..._custom.where((t) => !ids.contains(t.id))];
      }
    } catch (e) {
      debugPrint('Katalog yüklenemedi, örnek veri kullanılıyor: $e');
    } finally {
      loadingCatalog = false;
      notifyListeners();
    }
  }

  Set<Platform> myPlatforms = {Platform.netflix, Platform.primeVideo};

  final Map<String, Set<String>> _likes = {
    for (final e in data.seedLikes.entries) e.key: {...e.value},
    data.me: {},
  };
  final Map<String, Set<String>> _passes = {};
  final Map<String, Map<String, EpisodeRef>> _progress = {
    for (final e in data.seedProgress.entries) e.key: {...e.value},
  };
  final List<EpisodeMessage> _messages = [...data.seedMessages];

  // ---------- Bulut (Firebase) ----------

  SocialService? _social;
  SocialService? get social => _social;
  bool get isOnline => _social != null;
  String myName = 'Sen';
  String? myFriendCode;
  List<Friend> _friends = [...data.friends];
  final _subs = <StreamSubscription<Object?>>[];
  final _friendProgressSubs = <String, StreamSubscription<Object?>>{};

  /// Giriş yapan kullanıcının verilerine bağlanır; örnek arkadaş ve sohbetler kalkar.
  Future<void> connect(SocialService social, {required String name}) async {
    await disconnect();
    _social = social;
    myFriendCode = await social.ensureProfile(name: name);
    _friends = [];
    _progress
      ..clear()
      ..[data.me] = {};
    _messages.clear();
    _likes
      ..clear()
      ..[data.me] = {};
    _subs.add(social.myProfile().listen((p) {
      myName = p.name;
      myFriendCode = p.friendCode;
      myPlatforms = {...p.platforms};
      notifyListeners();
    }));
    _subs.add(social.progress(social.uid).listen((m) {
      _progress[data.me] = {...m};
      notifyListeners();
    }));
    _subs.add(social.likes(social.uid).listen((ids) {
      _likes[data.me] = {...ids};
      notifyListeners();
    }));
    _subs.add(social.friends().listen((list) {
      _friends = list;
      for (final f in list) {
        _friendProgressSubs.putIfAbsent(
          f.id,
          () => social.progress(f.id).listen((m) {
            _progress[f.id] = {...m};
            notifyListeners();
          }),
        );
        _friendProgressSubs.putIfAbsent(
          'likes:${f.id}',
          () => social.likes(f.id).listen((ids) {
            _likes[f.id] = {...ids};
            notifyListeners();
          }),
        );
      }
      notifyListeners();
    }));
    notifyListeners();
  }

  /// Çıkış işlemi (AuthGate tarafından verilir).
  Future<void> Function()? onSignOut;

  Future<void> signOut() async {
    await disconnect();
    notifyListeners();
    await onSignOut?.call();
  }

  Future<void> disconnect() async {
    for (final s in [..._subs, ..._friendProgressSubs.values]) {
      await s.cancel();
    }
    _subs.clear();
    _friendProgressSubs.clear();
    _social = null;
  }

  /// Arkadaş koduyla arkadaş ekler; eklenen kişinin adını döndürür.
  Future<String> addFriend(String code) {
    final s = _social;
    if (s == null) throw const FriendError(FriendErrorCode.signInRequired);
    return s.addFriendByCode(code);
  }

  // ---------- Kişiler ----------

  /// Bulutta: tüm arkadaşlar bir grup, her arkadaş ayrıca ikili grup.
  List<Group> get groups {
    if (!isOnline) return data.groups;
    if (_friends.isEmpty) return const [Group(id: 'solo', name: 'solo', memberIds: [data.me])];
    return [
      Group(id: 'all', name: 'all', memberIds: [data.me, ..._friends.map((f) => f.id)]),
      for (final f in _friends) Group(id: 'p-${f.id}', name: f.name, memberIds: [data.me, f.id]),
    ];
  }

  List<Friend> get friends => _friends;
  List<MediaTitle> get allTitles => _catalog;

  Friend friend(String id) => _friends.firstWhere((f) => f.id == id,
      orElse: () => Friend(id: id, name: 'Arkadaş', platforms: const {}));
  MediaTitle title(String id) => _catalog.firstWhere((t) => t.id == id);
  String nameOf(String id) => id == data.me ? 'Sen' : friend(id).name;

  Set<Platform> platformsOf(String id) =>
      id == data.me ? myPlatforms : friend(id).platforms;

  void togglePlatform(Platform p) {
    myPlatforms.contains(p) ? myPlatforms.remove(p) : myPlatforms.add(p);
    _social?.setPlatforms(myPlatforms);
    notifyListeners();
  }

  // ---------- Eşleştirme ----------

  Set<Platform> groupPlatforms(Group g) =>
      Matcher.groupPlatforms(g.memberIds.map(platformsOf));

  /// Grubun henüz oylamadığım, izleyebileceği yapımlar.
  List<MediaTitle> deckFor(Group g, {TitleType? type}) {
    final seen = {...?_likes[data.me], ...?_passes[g.id]};
    return Matcher.watchable(_catalog, groupPlatforms(g))
        .where((t) => type == null || t.type == type)
        .where((t) => !seen.contains(t.id))
        .toList();
  }

  /// Beğeniyi kaydeder; herkes beğendiyse true döner (eşleşme).
  bool like(Group g, MediaTitle t) {
    _likes[data.me]!.add(t.id);
    _social?.setLike(t.id);
    notifyListeners();
    return Matcher.isMatch(t.id, g.memberIds, _likes);
  }

  void pass(Group g, MediaTitle t) {
    _passes.putIfAbsent(g.id, () => {}).add(t.id);
    notifyListeners();
  }

  List<MediaTitle> matchesFor(Group g) => _catalog
      .where((t) => Matcher.isMatch(t.id, g.memberIds, _likes))
      .toList();

  // ---------- Dizi takibi ----------

  EpisodeRef progressOf(String personId, String titleId) =>
      _progress[personId]?[titleId] ?? EpisodeRef.none;

  /// Takip ettiğim diziler.
  List<MediaTitle> get mySeries => _catalog
      .where((t) => t.type == TitleType.dizi && _progress[data.me]!.containsKey(t.id))
      .toList();

  List<MediaTitle> get otherSeries => _catalog
      .where((t) => t.type == TitleType.dizi && !_progress[data.me]!.containsKey(t.id))
      .toList();

  /// Şu an izlediğim filmler.
  List<MediaTitle> get myFilms => _catalog
      .where((t) => t.type == TitleType.film && _progress[data.me]!.containsKey(t.id))
      .toList();

  // ---------- Aramayla eklenenler ----------

  final List<MediaTitle> _custom = [];

  /// Aramayla eklediğim yapımlar değişince çağrılır (cihazda saklamak için).
  void Function(List<MediaTitle> custom)? onCustomTitlesChanged;

  /// Önceden kaydedilmiş, aramayla eklenmiş yapımları geri yükler.
  void restoreCustomTitles(List<MediaTitle> titles) {
    for (final t in titles) {
      if (_catalog.any((c) => c.id == t.id)) continue;
      _custom.add(t);
      _catalog = [..._catalog, t];
    }
    notifyListeners();
  }

  /// Arama: [searchSource] (TMDB) varsa oradan, yoksa katalogdan.
  Future<List<MediaTitle>> Function(String query, String language)? searchSource;
  Future<MediaTitle> Function(MediaTitle t)? completeSource;

  Future<List<MediaTitle>> search(String query) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    final local = _catalog.where((t) => t.name.toLowerCase().contains(q)).toList();
    final source = searchSource;
    if (source == null) return local;
    final remote = await source(query, catalogLanguage);
    final ids = {for (final t in local) t.id};
    return [...local, ...remote.where((t) => !ids.contains(t.id))];
  }

  bool isOnMyList(String titleId) => _progress[data.me]!.containsKey(titleId);

  /// Şu an izlediğim bir film ya da diziyi listeme ekler.
  Future<MediaTitle> addWatching(MediaTitle t) async {
    var full = _catalog.where((c) => c.id == t.id).firstOrNull;
    if (full == null) {
      full = completeSource == null ? t : await completeSource!(t);
      _custom.add(full);
      _catalog = [..._catalog, full];
      onCustomTitlesChanged?.call(List.unmodifiable(_custom));
    }
    if (!isOnMyList(full.id)) setProgress(full, EpisodeRef.none);
    notifyListeners();
    return full;
  }

  /// Listemden çıkarır (film bitti ya da diziyi bıraktım).
  void removeFromMyList(MediaTitle t) {
    _progress[data.me]!.remove(t.id);
    _social?.removeProgress(t.id);
    notifyListeners();
  }

  void followSeries(MediaTitle t) {
    if (_progress[data.me]!.containsKey(t.id)) return;
    setProgress(t, EpisodeRef.none);
  }

  void setProgress(MediaTitle t, EpisodeRef ep) {
    _progress[data.me]![t.id] = ep;
    _social?.setProgress(t.id, ep);
    notifyListeners();
  }

  void markNextWatched(MediaTitle t) {
    final next = SpoilerGuard.nextEpisode(t, progressOf(data.me, t.id));
    if (next != null) setProgress(t, next);
  }

  /// Bu diziyi izleyen arkadaşlar.
  List<Friend> friendsWatching(MediaTitle t) => _friends
      .where((f) => _progress[f.id]?.containsKey(t.id) ?? false)
      .toList();

  /// Benimle bir arkadaş arasındaki dizi sohbeti.
  List<EpisodeMessage> conversation(MediaTitle t, String friendId) => _messages
      .where((m) => m.titleId == t.id && m.friendId == friendId)
      .toList()
    ..sort((a, b) => a.episode.compareTo(b.episode) != 0
        ? a.episode.compareTo(b.episode)
        : a.sentAt.compareTo(b.sentAt));

  /// Sohbetin canlı akışı. Bulutta sunucudan, değilse bellekten gelir.
  Stream<List<EpisodeMessage>> conversationStream(MediaTitle t, String friendId) {
    final s = _social;
    if (s != null) return s.messages(t.id, friendId, progressOf(data.me, t.id));
    final controller = StreamController<List<EpisodeMessage>>();
    void push() => controller.add(conversation(t, friendId));
    controller
      ..onListen = () {
        push();
        addListener(push);
      }
      ..onCancel = () => removeListener(push);
    return controller.stream;
  }

  void sendMessage(MediaTitle t, String friendId, EpisodeRef ep, String text) {
    if (_social case final s?) {
      s.sendMessage(t.id, friendId, ep, text);
      return;
    }
    _messages.add(EpisodeMessage(
        authorId: data.me, friendId: friendId, titleId: t.id, episode: ep, text: text, sentAt: DateTime.now()));
    notifyListeners();
  }
}

/// Durumu widget ağacına taşır.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
