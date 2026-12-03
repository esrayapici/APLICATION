// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class L10nEn extends L10n {
  L10nEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Popmatch';

  @override
  String get tagline => 'Pick together with friends, watch spoiler-free.';

  @override
  String get navMatch => 'Match';

  @override
  String get navSeries => 'My series';

  @override
  String get navProfile => 'Profile';

  @override
  String get you => 'You';

  @override
  String get friendFallback => 'Friend';

  @override
  String get film => 'Film';

  @override
  String get series => 'Series';

  @override
  String get all => 'All';

  @override
  String get tagFilm => 'FILM';

  @override
  String get tagSeries => 'SERIES';

  @override
  String seriesSeasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seasons',
      one: '1 season',
    );
    return 'Series · $_temp0';
  }

  @override
  String get watchingWithWho => 'WHO\'S WATCHING TONIGHT?';

  @override
  String get chooseGroup => 'Choose group';

  @override
  String get matches => 'Matches';

  @override
  String get noMatchesYet => 'No matches yet.';

  @override
  String get deckEmpty => 'Nothing left to vote on for this group.';

  @override
  String get pass => 'Skip';

  @override
  String get like => 'Like';

  @override
  String get stampLike => 'WATCH';

  @override
  String get stampPass => 'NOPE';

  @override
  String get everyoneAgrees => 'EVERYONE AGREES';

  @override
  String get itsAMatch => 'It\'s a match!';

  @override
  String wantToWatch(String names) {
    return '$names want to watch';
  }

  @override
  String get letsWatch => 'Let\'s watch';

  @override
  String get groupOnlyMe => 'Just me';

  @override
  String get groupAllFriends => 'All my friends';

  @override
  String get notStarted => 'Not started';

  @override
  String episodeShort(int season, int episode) {
    return 'S${season}E$episode';
  }

  @override
  String friendsWatching(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count friends watching',
      one: '1 friend watching',
      zero: 'No friends watching',
    );
    return '$_temp0';
  }

  @override
  String get markNextWatched => 'I watched the next episode';

  @override
  String get follow => 'Follow';

  @override
  String get startFollowing => 'Start following';

  @override
  String youAt(String episode) {
    return 'You: $episode';
  }

  @override
  String episodesWatched(int watched, int total) {
    return '$watched/$total episodes';
  }

  @override
  String get friends => 'Friends';

  @override
  String get noFriendWatching => 'None of your friends watch this series.';

  @override
  String get episodes => 'Episodes';

  @override
  String get tapLastWatched => 'Tap the last episode you watched.';

  @override
  String seasonN(int n) {
    return 'Season $n';
  }

  @override
  String get resetProgress => 'Reset progress';

  @override
  String get aheadOfYou => 'Ahead of you';

  @override
  String get chat => 'Chat';

  @override
  String get noSharedEpisode => 'You haven\'t watched a shared episode yet';

  @override
  String safeZone(String episode) {
    return 'Safe zone: up to $episode';
  }

  @override
  String get messagesLoadError =>
      'Couldn\'t load messages. Check your connection.';

  @override
  String get friendAheadHint =>
      'Your friend is ahead. Later episodes\' messages unlock as you watch.';

  @override
  String get chatOpensHint =>
      'Chat opens once you\'ve both watched at least one episode.';

  @override
  String get typeMessage => 'Type a message';

  @override
  String get spoilerHidden =>
      'Spoiler hidden. Unlocks when you watch this episode.';

  @override
  String get mySubscriptions => 'My subscriptions';

  @override
  String get subscriptionsHint =>
      'Group picks are filtered by the group\'s subscriptions.';

  @override
  String get noFriendsYet =>
      'No friends yet. Share your friend code or enter one.';

  @override
  String friendAdded(String name) {
    return '$name added as a friend.';
  }

  @override
  String hello(String name) {
    return 'Hi, $name';
  }

  @override
  String get signOut => 'Sign out';

  @override
  String get yourFriendCode => 'Your friend code';

  @override
  String get copy => 'Copy';

  @override
  String get codeCopied => 'Code copied.';

  @override
  String get friendsCode => 'Friend\'s code';

  @override
  String get add => 'Add';

  @override
  String get language => 'Language';

  @override
  String get systemLanguage => 'Phone language';

  @override
  String get errFriendNotFound => 'No user found with this code.';

  @override
  String get errOwnCode => 'That\'s your own code.';

  @override
  String get errSignInToAdd => 'Sign in to add friends.';

  @override
  String errGeneric(String code) {
    return 'Something went wrong ($code).';
  }

  @override
  String get yourName => 'Your name';

  @override
  String get enterName => 'Enter your name';

  @override
  String get max40 => 'At most 40 characters';

  @override
  String get email => 'Email';

  @override
  String get enterValidEmail => 'Enter a valid email';

  @override
  String get password => 'Password';

  @override
  String get min6 => 'At least 6 characters';

  @override
  String get createAccount => 'Create account';

  @override
  String get signIn => 'Sign in';

  @override
  String get haveAccount => 'I already have an account';

  @override
  String get newAccount => 'Create a new account';

  @override
  String get tryDemo => 'Try with sample data';

  @override
  String get authInvalidEmail => 'Invalid email address.';

  @override
  String get authEmailInUse =>
      'An account already exists with this email. Try signing in.';

  @override
  String get authWeakPassword => 'Password must be at least 6 characters.';

  @override
  String get authWrongCredentials => 'Wrong email or password.';

  @override
  String get authNoNetwork => 'No internet connection.';

  @override
  String get authTooMany => 'Too many attempts. Try again a bit later.';

  @override
  String get send => 'Send';

  @override
  String get groupFridayNight => 'Friday Night';

  @override
  String get groupWithLove => 'With My Love';

  @override
  String get addWatching => 'Add what I\'m watching';

  @override
  String get searchTitleHint => 'Film or series name';

  @override
  String get noResults => 'No results';

  @override
  String get searchStartHint =>
      'Type the name of what you\'re watching and add it to your list.';

  @override
  String addedToList(String name) {
    return '$name added to your list';
  }

  @override
  String get onMyList => 'On your list';

  @override
  String get watchingFilms => 'Films I\'m watching';

  @override
  String get finishedIt => 'I finished it';

  @override
  String get searchError => 'Search failed, check your connection.';

  @override
  String get myListEmpty =>
      'Your list is empty. Add a film or series you\'re watching.';
}
