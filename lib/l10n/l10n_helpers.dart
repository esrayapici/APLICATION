import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/social_service.dart';
import '../state/app_state.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

/// Çeviri kaynakları. Flutter 3.50'de Material ve Cupertino çevirileri kendi
/// paketlerinden gelir; otomatik üretilen listeyi bu yüzden kullanmıyoruz.
const appLocalizationsDelegates = <LocalizationsDelegate<Object?>>[
  L10n.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
];

/// Desteklenen diller: Türkçe, Romence, İngilizce.
const supportedAppLocales = [Locale('tr'), Locale('ro'), Locale('en')];

extension L10nContext on BuildContext {
  L10n get l => L10n.of(this);
}

/// "S1B5" (tr) / "S1E5" (en, ro) ya da "Başlamadı".
String episodeLabel(L10n l, EpisodeRef ep) =>
    ep == EpisodeRef.none ? l.notStarted : l.episodeShort(ep.season, ep.episode);

/// Kendim için "Sen" / "You" / "Tu", diğerleri için arkadaşın adı.
String personName(L10n l, AppState app, String id) => id == 'me' ? l.you : app.nameOf(id);

/// Otomatik grupların adları dile göre, kullanıcı gruplarının adı olduğu gibi.
String groupName(L10n l, Group g) => switch (g.id) {
      'solo' => l.groupOnlyMe,
      'all' => l.groupAllFriends,
      // Örnek gruplar da dile göre çevrilir.
      'g1' => l.groupFridayNight,
      'g2' => l.groupWithLove,
      _ => g.name,
    };

String friendErrorText(L10n l, Object e) => switch (e) {
      FriendError(code: FriendErrorCode.notFound) => l.errFriendNotFound,
      FriendError(code: FriendErrorCode.ownCode) => l.errOwnCode,
      FriendError(code: FriendErrorCode.signInRequired) => l.errSignInToAdd,
      _ => l.errGeneric('$e'),
    };

/// Dil adı, kendi dilinde.
String localeName(Locale l) => switch (l.languageCode) {
      'tr' => 'Türkçe',
      'ro' => 'Română',
      _ => 'English',
    };
