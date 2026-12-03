// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class L10nTr extends L10n {
  L10nTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Popmatch';

  @override
  String get tagline => 'Arkadaşlarınla birlikte seç, spoilersız izle.';

  @override
  String get navMatch => 'Eşleş';

  @override
  String get navSeries => 'Dizilerim';

  @override
  String get navProfile => 'Profil';

  @override
  String get you => 'Sen';

  @override
  String get friendFallback => 'Arkadaş';

  @override
  String get film => 'Film';

  @override
  String get series => 'Dizi';

  @override
  String get all => 'Hepsi';

  @override
  String get tagFilm => 'FİLM';

  @override
  String get tagSeries => 'DİZİ';

  @override
  String seriesSeasons(int count) {
    return 'Dizi · $count sezon';
  }

  @override
  String get watchingWithWho => 'BU AKŞAM KİMLE?';

  @override
  String get chooseGroup => 'Grup seç';

  @override
  String get matches => 'Eşleşmeler';

  @override
  String get noMatchesYet => 'Henüz eşleşme yok.';

  @override
  String get deckEmpty => 'Bu grup için oylanacak yapım kalmadı.';

  @override
  String get pass => 'Geç';

  @override
  String get like => 'Beğen';

  @override
  String get stampLike => 'İZLERİM';

  @override
  String get stampPass => 'GEÇ';

  @override
  String get everyoneAgrees => 'HERKES AYNI FİKİRDE';

  @override
  String get itsAMatch => 'Eşleşme!';

  @override
  String wantToWatch(String names) {
    return '$names izlemek istiyor';
  }

  @override
  String get letsWatch => 'Hadi izleyelim';

  @override
  String get groupOnlyMe => 'Sadece ben';

  @override
  String get groupAllFriends => 'Tüm arkadaşlarım';

  @override
  String get notStarted => 'Başlamadı';

  @override
  String episodeShort(int season, int episode) {
    return 'S${season}B$episode';
  }

  @override
  String friendsWatching(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arkadaş izliyor',
      zero: 'İzleyen arkadaş yok',
    );
    return '$_temp0';
  }

  @override
  String get markNextWatched => 'Sonraki bölümü izledim';

  @override
  String get follow => 'Takip et';

  @override
  String get startFollowing => 'Takibe al';

  @override
  String youAt(String episode) {
    return 'Sen: $episode';
  }

  @override
  String episodesWatched(int watched, int total) {
    return '$watched/$total bölüm';
  }

  @override
  String get friends => 'Arkadaşlar';

  @override
  String get noFriendWatching => 'Bu diziyi izleyen arkadaşın yok.';

  @override
  String get episodes => 'Bölümler';

  @override
  String get tapLastWatched => 'Son izlediğin bölüme dokun.';

  @override
  String seasonN(int n) {
    return 'Sezon $n';
  }

  @override
  String get resetProgress => 'İlerlemeyi sıfırla';

  @override
  String get aheadOfYou => 'Senden önde';

  @override
  String get chat => 'Sohbet';

  @override
  String get noSharedEpisode => 'Henüz ortak izlediğiniz bölüm yok';

  @override
  String safeZone(String episode) {
    return 'Güvenli bölge: $episode dahil';
  }

  @override
  String get messagesLoadError =>
      'Mesajlar yüklenemedi. Bağlantını kontrol et.';

  @override
  String get friendAheadHint =>
      'Arkadaşın senden önde. Sonraki bölümlerin mesajları sen izledikçe açılır.';

  @override
  String get chatOpensHint =>
      'İkiniz de en az bir bölüm izleyince sohbet açılır.';

  @override
  String get typeMessage => 'Mesaj yaz';

  @override
  String get spoilerHidden => 'Spoiler gizlendi. Bu bölümü izleyince açılır.';

  @override
  String get mySubscriptions => 'Aboneliklerim';

  @override
  String get subscriptionsHint =>
      'Grup önerileri, gruptaki aboneliklere göre filtrelenir.';

  @override
  String get noFriendsYet =>
      'Henüz arkadaşın yok. Arkadaş kodunu paylaş ya da bir kod gir.';

  @override
  String friendAdded(String name) {
    return '$name arkadaş olarak eklendi.';
  }

  @override
  String hello(String name) {
    return 'Merhaba, $name';
  }

  @override
  String get signOut => 'Çıkış yap';

  @override
  String get yourFriendCode => 'Arkadaş kodun';

  @override
  String get copy => 'Kopyala';

  @override
  String get codeCopied => 'Kod kopyalandı.';

  @override
  String get friendsCode => 'Arkadaşının kodu';

  @override
  String get add => 'Ekle';

  @override
  String get language => 'Dil';

  @override
  String get systemLanguage => 'Telefonun dili';

  @override
  String get errFriendNotFound => 'Bu kodla bir kullanıcı bulunamadı.';

  @override
  String get errOwnCode => 'Bu senin kendi kodun.';

  @override
  String get errSignInToAdd => 'Arkadaş eklemek için giriş yapmalısın.';

  @override
  String errGeneric(String code) {
    return 'Bir sorun oluştu ($code).';
  }

  @override
  String get yourName => 'Adın';

  @override
  String get enterName => 'Adını yaz';

  @override
  String get max40 => 'En fazla 40 karakter';

  @override
  String get email => 'E-posta';

  @override
  String get enterValidEmail => 'Geçerli bir e-posta yaz';

  @override
  String get password => 'Şifre';

  @override
  String get min6 => 'En az 6 karakter';

  @override
  String get createAccount => 'Hesap oluştur';

  @override
  String get signIn => 'Giriş yap';

  @override
  String get haveAccount => 'Zaten hesabım var';

  @override
  String get newAccount => 'Yeni hesap oluştur';

  @override
  String get tryDemo => 'Örnek verilerle dene';

  @override
  String get authInvalidEmail => 'E-posta adresi geçersiz.';

  @override
  String get authEmailInUse =>
      'Bu e-postayla zaten bir hesap var. Giriş yapmayı dene.';

  @override
  String get authWeakPassword => 'Şifre en az 6 karakter olmalı.';

  @override
  String get authWrongCredentials => 'E-posta ya da şifre hatalı.';

  @override
  String get authNoNetwork => 'İnternet bağlantısı yok.';

  @override
  String get authTooMany =>
      'Çok fazla deneme yapıldı. Biraz sonra tekrar dene.';

  @override
  String get send => 'Gönder';

  @override
  String get groupFridayNight => 'Cuma Akşamı';

  @override
  String get groupWithLove => 'Sevgilimle';

  @override
  String get addWatching => 'Şu an izlediğimi ekle';

  @override
  String get searchTitleHint => 'Film ya da dizi adı';

  @override
  String get noResults => 'Sonuç bulunamadı';

  @override
  String get searchStartHint =>
      'İzlediğin film ya da dizinin adını yaz, listene ekle.';

  @override
  String addedToList(String name) {
    return '$name listene eklendi';
  }

  @override
  String get onMyList => 'Listende';

  @override
  String get watchingFilms => 'İzlediğim filmler';

  @override
  String get finishedIt => 'Bitirdim';

  @override
  String get searchError => 'Arama yapılamadı, internetini kontrol et.';

  @override
  String get myListEmpty => 'Listen boş. İzlediğin bir film ya da diziyi ekle.';
}
