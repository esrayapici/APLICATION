import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ro.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n)!;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ro'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Popmatch'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Pick together with friends, watch spoiler-free.'**
  String get tagline;

  /// No description provided for @navMatch.
  ///
  /// In en, this message translates to:
  /// **'Match'**
  String get navMatch;

  /// No description provided for @navSeries.
  ///
  /// In en, this message translates to:
  /// **'My series'**
  String get navSeries;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @friendFallback.
  ///
  /// In en, this message translates to:
  /// **'Friend'**
  String get friendFallback;

  /// No description provided for @film.
  ///
  /// In en, this message translates to:
  /// **'Film'**
  String get film;

  /// No description provided for @series.
  ///
  /// In en, this message translates to:
  /// **'Series'**
  String get series;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @tagFilm.
  ///
  /// In en, this message translates to:
  /// **'FILM'**
  String get tagFilm;

  /// No description provided for @tagSeries.
  ///
  /// In en, this message translates to:
  /// **'SERIES'**
  String get tagSeries;

  /// No description provided for @seriesSeasons.
  ///
  /// In en, this message translates to:
  /// **'Series · {count, plural, =1{1 season} other{{count} seasons}}'**
  String seriesSeasons(int count);

  /// No description provided for @watchingWithWho.
  ///
  /// In en, this message translates to:
  /// **'WHO\'S WATCHING TONIGHT?'**
  String get watchingWithWho;

  /// No description provided for @chooseGroup.
  ///
  /// In en, this message translates to:
  /// **'Choose group'**
  String get chooseGroup;

  /// No description provided for @matches.
  ///
  /// In en, this message translates to:
  /// **'Matches'**
  String get matches;

  /// No description provided for @noMatchesYet.
  ///
  /// In en, this message translates to:
  /// **'No matches yet.'**
  String get noMatchesYet;

  /// No description provided for @deckEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing left to vote on for this group.'**
  String get deckEmpty;

  /// No description provided for @pass.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get pass;

  /// No description provided for @like.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get like;

  /// No description provided for @stampLike.
  ///
  /// In en, this message translates to:
  /// **'WATCH'**
  String get stampLike;

  /// No description provided for @stampPass.
  ///
  /// In en, this message translates to:
  /// **'NOPE'**
  String get stampPass;

  /// No description provided for @everyoneAgrees.
  ///
  /// In en, this message translates to:
  /// **'EVERYONE AGREES'**
  String get everyoneAgrees;

  /// No description provided for @itsAMatch.
  ///
  /// In en, this message translates to:
  /// **'It\'s a match!'**
  String get itsAMatch;

  /// No description provided for @wantToWatch.
  ///
  /// In en, this message translates to:
  /// **'{names} want to watch'**
  String wantToWatch(String names);

  /// No description provided for @letsWatch.
  ///
  /// In en, this message translates to:
  /// **'Let\'s watch'**
  String get letsWatch;

  /// No description provided for @groupOnlyMe.
  ///
  /// In en, this message translates to:
  /// **'Just me'**
  String get groupOnlyMe;

  /// No description provided for @groupAllFriends.
  ///
  /// In en, this message translates to:
  /// **'All my friends'**
  String get groupAllFriends;

  /// No description provided for @notStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get notStarted;

  /// No description provided for @episodeShort.
  ///
  /// In en, this message translates to:
  /// **'S{season}E{episode}'**
  String episodeShort(int season, int episode);

  /// No description provided for @friendsWatching.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No friends watching} =1{1 friend watching} other{{count} friends watching}}'**
  String friendsWatching(int count);

  /// No description provided for @markNextWatched.
  ///
  /// In en, this message translates to:
  /// **'I watched the next episode'**
  String get markNextWatched;

  /// No description provided for @follow.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get follow;

  /// No description provided for @startFollowing.
  ///
  /// In en, this message translates to:
  /// **'Start following'**
  String get startFollowing;

  /// No description provided for @youAt.
  ///
  /// In en, this message translates to:
  /// **'You: {episode}'**
  String youAt(String episode);

  /// No description provided for @episodesWatched.
  ///
  /// In en, this message translates to:
  /// **'{watched}/{total} episodes'**
  String episodesWatched(int watched, int total);

  /// No description provided for @friends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get friends;

  /// No description provided for @noFriendWatching.
  ///
  /// In en, this message translates to:
  /// **'None of your friends watch this series.'**
  String get noFriendWatching;

  /// No description provided for @episodes.
  ///
  /// In en, this message translates to:
  /// **'Episodes'**
  String get episodes;

  /// No description provided for @tapLastWatched.
  ///
  /// In en, this message translates to:
  /// **'Tap the last episode you watched.'**
  String get tapLastWatched;

  /// No description provided for @seasonN.
  ///
  /// In en, this message translates to:
  /// **'Season {n}'**
  String seasonN(int n);

  /// No description provided for @resetProgress.
  ///
  /// In en, this message translates to:
  /// **'Reset progress'**
  String get resetProgress;

  /// No description provided for @aheadOfYou.
  ///
  /// In en, this message translates to:
  /// **'Ahead of you'**
  String get aheadOfYou;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @noSharedEpisode.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t watched a shared episode yet'**
  String get noSharedEpisode;

  /// No description provided for @safeZone.
  ///
  /// In en, this message translates to:
  /// **'Safe zone: up to {episode}'**
  String safeZone(String episode);

  /// No description provided for @messagesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load messages. Check your connection.'**
  String get messagesLoadError;

  /// No description provided for @friendAheadHint.
  ///
  /// In en, this message translates to:
  /// **'Your friend is ahead. Later episodes\' messages unlock as you watch.'**
  String get friendAheadHint;

  /// No description provided for @chatOpensHint.
  ///
  /// In en, this message translates to:
  /// **'Chat opens once you\'ve both watched at least one episode.'**
  String get chatOpensHint;

  /// No description provided for @typeMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a message'**
  String get typeMessage;

  /// No description provided for @spoilerHidden.
  ///
  /// In en, this message translates to:
  /// **'Spoiler hidden. Unlocks when you watch this episode.'**
  String get spoilerHidden;

  /// No description provided for @mySubscriptions.
  ///
  /// In en, this message translates to:
  /// **'My subscriptions'**
  String get mySubscriptions;

  /// No description provided for @subscriptionsHint.
  ///
  /// In en, this message translates to:
  /// **'Group picks are filtered by the group\'s subscriptions.'**
  String get subscriptionsHint;

  /// No description provided for @noFriendsYet.
  ///
  /// In en, this message translates to:
  /// **'No friends yet. Share your friend code or enter one.'**
  String get noFriendsYet;

  /// No description provided for @friendAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added as a friend.'**
  String friendAdded(String name);

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String hello(String name);

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @yourFriendCode.
  ///
  /// In en, this message translates to:
  /// **'Your friend code'**
  String get yourFriendCode;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @codeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied.'**
  String get codeCopied;

  /// No description provided for @friendsCode.
  ///
  /// In en, this message translates to:
  /// **'Friend\'s code'**
  String get friendsCode;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @systemLanguage.
  ///
  /// In en, this message translates to:
  /// **'Phone language'**
  String get systemLanguage;

  /// No description provided for @errFriendNotFound.
  ///
  /// In en, this message translates to:
  /// **'No user found with this code.'**
  String get errFriendNotFound;

  /// No description provided for @errOwnCode.
  ///
  /// In en, this message translates to:
  /// **'That\'s your own code.'**
  String get errOwnCode;

  /// No description provided for @errSignInToAdd.
  ///
  /// In en, this message translates to:
  /// **'Sign in to add friends.'**
  String get errSignInToAdd;

  /// No description provided for @errGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong ({code}).'**
  String errGeneric(String code);

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @enterName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get enterName;

  /// No description provided for @max40.
  ///
  /// In en, this message translates to:
  /// **'At most 40 characters'**
  String get max40;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @enterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get enterValidEmail;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @min6.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters'**
  String get min6;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get haveAccount;

  /// No description provided for @newAccount.
  ///
  /// In en, this message translates to:
  /// **'Create a new account'**
  String get newAccount;

  /// No description provided for @tryDemo.
  ///
  /// In en, this message translates to:
  /// **'Try with sample data'**
  String get tryDemo;

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email address.'**
  String get authInvalidEmail;

  /// No description provided for @authEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account already exists with this email. Try signing in.'**
  String get authEmailInUse;

  /// No description provided for @authWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters.'**
  String get authWeakPassword;

  /// No description provided for @authWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password.'**
  String get authWrongCredentials;

  /// No description provided for @authNoNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get authNoNetwork;

  /// No description provided for @authTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again a bit later.'**
  String get authTooMany;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @groupFridayNight.
  ///
  /// In en, this message translates to:
  /// **'Friday Night'**
  String get groupFridayNight;

  /// No description provided for @groupWithLove.
  ///
  /// In en, this message translates to:
  /// **'With My Love'**
  String get groupWithLove;

  /// No description provided for @addWatching.
  ///
  /// In en, this message translates to:
  /// **'Add what I\'m watching'**
  String get addWatching;

  /// No description provided for @searchTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Film or series name'**
  String get searchTitleHint;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResults;

  /// No description provided for @searchStartHint.
  ///
  /// In en, this message translates to:
  /// **'Type the name of what you\'re watching and add it to your list.'**
  String get searchStartHint;

  /// No description provided for @addedToList.
  ///
  /// In en, this message translates to:
  /// **'{name} added to your list'**
  String addedToList(String name);

  /// No description provided for @onMyList.
  ///
  /// In en, this message translates to:
  /// **'On your list'**
  String get onMyList;

  /// No description provided for @watchingFilms.
  ///
  /// In en, this message translates to:
  /// **'Films I\'m watching'**
  String get watchingFilms;

  /// No description provided for @finishedIt.
  ///
  /// In en, this message translates to:
  /// **'I finished it'**
  String get finishedIt;

  /// No description provided for @searchError.
  ///
  /// In en, this message translates to:
  /// **'Search failed, check your connection.'**
  String get searchError;

  /// No description provided for @myListEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your list is empty. Add a film or series you\'re watching.'**
  String get myListEmpty;
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ro', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return L10nEn();
    case 'ro':
      return L10nRo();
    case 'tr':
      return L10nTr();
  }

  throw FlutterError(
    'L10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
