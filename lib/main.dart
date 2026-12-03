import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/l10n_helpers.dart';

import 'screens/auth_gate.dart';
import 'screens/home_shell.dart';
import 'models/models.dart';
import 'services/firebase_config.dart';
import 'services/tmdb_service.dart';
import 'state/app_state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Seçilen dil cihazda saklanır; seçilmediyse telefonun dili kullanılır.
  SharedPreferences? prefs;
  try {
    prefs = await SharedPreferences.getInstance();
  } catch (e) {
    debugPrint('Ayarlar okunamadı: $e');
  }
  final savedLang = prefs?.getString('language');
  final state = AppState(
    locale: savedLang == null ? null : Locale(savedLang),
    onLocaleChanged: (l) => l == null ? prefs?.remove('language') : prefs?.setString('language', l.languageCode),
  );

  // Firebase ayarları verildiyse giriş ve bulut açılır, verilmediyse örnek veriyle çalışır.
  var firebaseReady = false;
  if (FirebaseConfig.isConfigured) {
    try {
      await Firebase.initializeApp(options: FirebaseConfig.options);
      firebaseReady = true;
    } catch (e) {
      debugPrint('Firebase açılamadı, örnek veriyle devam: $e');
    }
  }

  // Aramayla eklenen film ve diziler cihazda saklanır.
  state.onCustomTitlesChanged = (list) => prefs?.setString(
        'customTitles',
        jsonEncode([for (final t in list) t.toJson()]),
      );
  try {
    final raw = prefs?.getString('customTitles');
    if (raw != null) {
      state.restoreCustomTitles([
        for (final j in (jsonDecode(raw) as List).cast<Map<String, Object?>>()) MediaTitle.fromJson(j),
      ]);
    }
  } catch (e) {
    debugPrint('Eklenen yapımlar okunamadı: $e');
  }

  final tmdb = TmdbService();
  // TMDB anahtarı verildiyse gerçek katalog yüklenir, yoksa örnek veriyle çalışır.
  if (tmdb.isConfigured) {
    state.loadCatalog((lang) => tmdb.fetchCatalog(language: lang));
    state.searchSource = (q, lang) => tmdb.search(q, language: lang);
    state.completeSource = tmdb.complete;
  }
  runApp(IzleyelimApp(state: state, firebaseReady: firebaseReady));
}

class IzleyelimApp extends StatelessWidget {
  const IzleyelimApp({super.key, required this.state, this.firebaseReady = false});

  final AppState state;
  final bool firebaseReady;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => MaterialApp(
          onGenerateTitle: (context) => context.l.appTitle,
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          locale: state.locale,
          supportedLocales: supportedAppLocales,
          localizationsDelegates: appLocalizationsDelegates,
          // Telefonun dili desteklenmiyorsa İngilizce.
          localeResolutionCallback: (device, supported) => supported.firstWhere(
            (l) => l.languageCode == device?.languageCode,
            orElse: () => const Locale('en'),
          ),
          home: firebaseReady
              ? AuthGate(auth: FirebaseAuth.instance, db: FirebaseFirestore.instance)
              : const HomeShell(),
        ),
      ),
    );
  }
}
