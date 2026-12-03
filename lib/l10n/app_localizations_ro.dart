// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Romanian Moldavian Moldovan (`ro`).
class L10nRo extends L10n {
  L10nRo([String locale = 'ro']) : super(locale);

  @override
  String get appTitle => 'Popmatch';

  @override
  String get tagline =>
      'Alegeți împreună cu prietenii, vizionați fără spoilere.';

  @override
  String get navMatch => 'Potrivire';

  @override
  String get navSeries => 'Serialele mele';

  @override
  String get navProfile => 'Profil';

  @override
  String get you => 'Tu';

  @override
  String get friendFallback => 'Prieten';

  @override
  String get film => 'Film';

  @override
  String get series => 'Serial';

  @override
  String get all => 'Toate';

  @override
  String get tagFilm => 'FILM';

  @override
  String get tagSeries => 'SERIAL';

  @override
  String seriesSeasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de sezoane',
      few: '$count sezoane',
      one: '1 sezon',
    );
    return 'Serial · $_temp0';
  }

  @override
  String get watchingWithWho => 'CU CINE PRIVIM DIN SEARĂ?';

  @override
  String get chooseGroup => 'Alege grupul';

  @override
  String get matches => 'Potriviri';

  @override
  String get noMatchesYet => 'Încă nicio potrivire.';

  @override
  String get deckEmpty => 'Nu a mai rămas nimic de votat pentru acest grup.';

  @override
  String get pass => 'Treci';

  @override
  String get like => 'Îmi place';

  @override
  String get stampLike => 'DA';

  @override
  String get stampPass => 'NU';

  @override
  String get everyoneAgrees => 'TOȚI SUNT DE ACORD';

  @override
  String get itsAMatch => 'Potrivire!';

  @override
  String wantToWatch(String names) {
    return '$names vor să vadă';
  }

  @override
  String get letsWatch => 'Hai să ne uităm';

  @override
  String get groupOnlyMe => 'Doar eu';

  @override
  String get groupAllFriends => 'Toți prietenii mei';

  @override
  String get notStarted => 'Neînceput';

  @override
  String episodeShort(int season, int episode) {
    return 'S${season}E$episode';
  }

  @override
  String friendsWatching(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de prieteni urmăresc',
      few: '$count prieteni urmăresc',
      one: '1 prieten urmărește',
      zero: 'Niciun prieten nu urmărește',
    );
    return '$_temp0';
  }

  @override
  String get markNextWatched => 'Am văzut episodul următor';

  @override
  String get follow => 'Urmărește';

  @override
  String get startFollowing => 'Începe să urmărești';

  @override
  String youAt(String episode) {
    return 'Tu: $episode';
  }

  @override
  String episodesWatched(int watched, int total) {
    return '$watched/$total episoade';
  }

  @override
  String get friends => 'Prieteni';

  @override
  String get noFriendWatching => 'Niciun prieten nu urmărește acest serial.';

  @override
  String get episodes => 'Episoade';

  @override
  String get tapLastWatched => 'Atinge ultimul episod văzut.';

  @override
  String seasonN(int n) {
    return 'Sezonul $n';
  }

  @override
  String get resetProgress => 'Resetează progresul';

  @override
  String get aheadOfYou => 'Înaintea ta';

  @override
  String get chat => 'Chat';

  @override
  String get noSharedEpisode => 'Încă nu ați văzut un episod comun';

  @override
  String safeZone(String episode) {
    return 'Zonă sigură: până la $episode';
  }

  @override
  String get messagesLoadError =>
      'Mesajele nu s-au putut încărca. Verifică conexiunea.';

  @override
  String get friendAheadHint =>
      'Prietenul tău e înainte. Mesajele episoadelor următoare se deblochează pe măsură ce urmărești.';

  @override
  String get chatOpensHint =>
      'Chatul se deschide după ce ați văzut amândoi cel puțin un episod.';

  @override
  String get typeMessage => 'Scrie un mesaj';

  @override
  String get spoilerHidden =>
      'Spoiler ascuns. Se deblochează când vezi acest episod.';

  @override
  String get mySubscriptions => 'Abonamentele mele';

  @override
  String get subscriptionsHint =>
      'Sugestiile grupului sunt filtrate după abonamentele grupului.';

  @override
  String get noFriendsYet =>
      'Încă nu ai prieteni. Trimite codul tău sau introdu unul.';

  @override
  String friendAdded(String name) {
    return '$name a fost adăugat ca prieten.';
  }

  @override
  String hello(String name) {
    return 'Salut, $name';
  }

  @override
  String get signOut => 'Deconectare';

  @override
  String get yourFriendCode => 'Codul tău de prieten';

  @override
  String get copy => 'Copiază';

  @override
  String get codeCopied => 'Cod copiat.';

  @override
  String get friendsCode => 'Codul prietenului';

  @override
  String get add => 'Adaugă';

  @override
  String get language => 'Limbă';

  @override
  String get systemLanguage => 'Limba telefonului';

  @override
  String get errFriendNotFound => 'Nu există niciun utilizator cu acest cod.';

  @override
  String get errOwnCode => 'Acesta este propriul tău cod.';

  @override
  String get errSignInToAdd => 'Conectează-te ca să adaugi prieteni.';

  @override
  String errGeneric(String code) {
    return 'A apărut o problemă ($code).';
  }

  @override
  String get yourName => 'Numele tău';

  @override
  String get enterName => 'Scrie-ți numele';

  @override
  String get max40 => 'Cel mult 40 de caractere';

  @override
  String get email => 'E-mail';

  @override
  String get enterValidEmail => 'Introdu un e-mail valid';

  @override
  String get password => 'Parolă';

  @override
  String get min6 => 'Cel puțin 6 caractere';

  @override
  String get createAccount => 'Creează cont';

  @override
  String get signIn => 'Conectare';

  @override
  String get haveAccount => 'Am deja cont';

  @override
  String get newAccount => 'Creează un cont nou';

  @override
  String get tryDemo => 'Încearcă cu date demo';

  @override
  String get authInvalidEmail => 'Adresă de e-mail invalidă.';

  @override
  String get authEmailInUse =>
      'Există deja un cont cu acest e-mail. Încearcă să te conectezi.';

  @override
  String get authWeakPassword =>
      'Parola trebuie să aibă cel puțin 6 caractere.';

  @override
  String get authWrongCredentials => 'E-mail sau parolă greșită.';

  @override
  String get authNoNetwork => 'Nu există conexiune la internet.';

  @override
  String get authTooMany =>
      'Prea multe încercări. Încearcă din nou puțin mai târziu.';

  @override
  String get send => 'Trimite';

  @override
  String get groupFridayNight => 'Vineri seara';

  @override
  String get groupWithLove => 'Cu iubirea mea';

  @override
  String get addWatching => 'Adaugă ce urmăresc acum';

  @override
  String get searchTitleHint => 'Numele filmului sau serialului';

  @override
  String get noResults => 'Niciun rezultat';

  @override
  String get searchStartHint =>
      'Scrie numele filmului sau serialului pe care îl urmărești și adaugă-l în listă.';

  @override
  String addedToList(String name) {
    return '$name a fost adăugat în listă';
  }

  @override
  String get onMyList => 'În listă';

  @override
  String get watchingFilms => 'Filme pe care le urmăresc';

  @override
  String get finishedIt => 'L-am terminat';

  @override
  String get searchError => 'Căutarea a eșuat, verifică conexiunea.';

  @override
  String get myListEmpty =>
      'Lista ta e goală. Adaugă un film sau un serial pe care îl urmărești.';
}
