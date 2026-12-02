import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_helpers.dart';
import '../logic/spoiler.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'episode_chat_screen.dart';
import 'fx.dart';
import 'widgets.dart';

/// Dizi detayı: büyük afiş başlığı, ilerleme, arkadaşlar ve bölüm ızgarası.
class SeriesDetailScreen extends StatelessWidget {
  const SeriesDetailScreen({super.key, required this.titleId});

  final String titleId;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final t = app.title(titleId);
    final mine = app.progressOf('me', t.id);
    final watched = SpoilerGuard.watchedCount(t, mine);
    final total = t.totalEpisodes;
    final friends = app.friendsWatching(t);
    final text = Theme.of(context).textTheme;

    return AuroraBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 340,
              backgroundColor: AppColors.background,
              surfaceTintColor: Colors.transparent,
              leading: Padding(
                padding: const EdgeInsets.all(8),
                child: GlassPanel(
                  radius: 20,
                  padding: EdgeInsets.zero,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                    onPressed: () => Navigator.maybePop(context),
                  ),
                ),
              ),
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.parallax,
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    PosterFill(title: t),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0.3, 1],
                          colors: [Colors.transparent, AppColors.background],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 16,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(spacing: 6, runSpacing: 6, children: [
                            _Pill(context.l.seriesSeasons(t.seasons.length)),
                            _Pill('${t.year}'),
                            for (final g in t.genres.take(2)) _Pill(g),
                          ]),
                          const SizedBox(height: 10),
                          GradientText(
                            t.name,
                            style: text.displaySmall?.copyWith(height: 1.05),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              sliver: SliverList.list(
                children: [
                  GlassPanel(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Expanded(
                            child: Text(
                              context.l.youAt(episodeLabel(context.l, mine)),
                              style: text.titleMedium,
                            ),
                          ),
                          Text(
                            '$watched/$total',
                            style: text.titleMedium?.copyWith(color: AppColors.primaryLight),
                          ),
                        ]),
                        const SizedBox(height: 12),
                        GradientProgress(value: total == 0 ? 0 : watched / total, height: 8),
                        const SizedBox(height: 14),
                        Row(children: [
                          Expanded(
                            child: FilledButton.icon(
                              icon: const Icon(Icons.check_rounded),
                              label: Text(context.l.markNextWatched),
                              onPressed: SpoilerGuard.nextEpisode(t, mine) == null
                                  ? null
                                  : () => app.markNextWatched(t),
                            ),
                          ),
                        ]),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _SectionTitle(context.l.friends),
                  if (friends.isEmpty)
                    Text(context.l.noFriendWatching, style: const TextStyle(color: AppColors.textMuted)),
                  for (final f in friends)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _FriendCard(title: t, friend: f, mine: mine, theirs: app.progressOf(f.id, t.id)),
                    ),
                  const SizedBox(height: 18),
                  _SectionTitle(context.l.episodes),
                  Text(context.l.tapLastWatched, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                  for (var s = 0; s < t.seasons.length; s++) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 16, bottom: 10),
                      child: Text(
                        context.l.seasonN(s + 1).toUpperCase(),
                        style: const TextStyle(
                          fontSize: 12,
                          letterSpacing: 1.4,
                          color: AppColors.primaryLight,
                          fontVariations: [FontVariation('wght', 700)],
                        ),
                      ),
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (var e = 1; e <= t.seasons[s]; e++)
                          _EpisodeDot(
                            ep: EpisodeRef(s + 1, e),
                            watched: EpisodeRef(s + 1, e) <= mine,
                            current: EpisodeRef(s + 1, e) == mine,
                            onTap: () => app.setProgress(t, EpisodeRef(s + 1, e)),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 20),
                  Center(
                    child: TextButton.icon(
                      icon: const Icon(Icons.restart_alt_rounded, size: 18),
                      onPressed: () => app.setProgress(t, EpisodeRef.none),
                      label: Text(context.l.resetProgress),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(text, style: Theme.of(context).textTheme.titleLarge),
      );
}

class _Pill extends StatelessWidget {
  const _Pill(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.background.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
        ),
        child: Text(text, style: const TextStyle(fontSize: 12, color: AppColors.cream)),
      );
}

class _FriendCard extends StatelessWidget {
  const _FriendCard({required this.title, required this.friend, required this.mine, required this.theirs});

  final MediaTitle title;
  final Friend friend;
  final EpisodeRef mine;
  final EpisodeRef theirs;

  @override
  Widget build(BuildContext context) {
    final ahead = mine < theirs;
    final name = personName(context.l, AppScope.of(context), friend.id);
    return GlassPanel(
      padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
      child: Row(children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppColors.signature),
          child: Text(
            name.characters.first,
            style: const TextStyle(
              color: AppColors.onPrimary,
              fontSize: 18,
              fontVariations: [FontVariation('wght', 800)],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: const TextStyle(fontVariations: [FontVariation('wght', 700)])),
            const SizedBox(height: 2),
            Row(children: [
              Icon(ahead ? Icons.visibility_off_rounded : Icons.play_circle_outline_rounded,
                  size: 14, color: ahead ? AppColors.primaryLight : AppColors.accent),
              const SizedBox(width: 4),
              // Arkadaş öndeyse tam bölümünü göstermiyoruz: bölüm numarası bile ipucu olabilir.
              Flexible(
                child: Text(
                  ahead ? context.l.aheadOfYou : episodeLabel(context.l, theirs),
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ]),
          ]),
        ),
        IconButton.filledTonal(
          tooltip: context.l.chat,
          icon: const Icon(Icons.forum_rounded),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => EpisodeChatScreen(titleId: title.id, friendId: friend.id),
            ),
          ),
        ),
      ]),
    );
  }
}

class _EpisodeDot extends StatelessWidget {
  const _EpisodeDot({required this.ep, required this.watched, required this.current, required this.onTap});

  final EpisodeRef ep;
  final bool watched;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: watched,
        label: episodeLabel(context.l, ep),
        child: InkResponse(
          onTap: onTap,
          radius: 26,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: watched ? AppColors.signature : null,
              color: watched ? null : AppColors.card.withValues(alpha: 0.7),
              border: Border.all(
                color: current ? AppColors.cream : (watched ? Colors.transparent : AppColors.line),
                width: current ? 2.5 : 1,
              ),
              boxShadow: current ? AppColors.glow() : null,
            ),
            child: Text(
              '${ep.episode}',
              style: TextStyle(
                fontVariations: const [FontVariation('wght', 700)],
                color: watched ? AppColors.onPrimary : AppColors.textMuted,
              ),
            ),
          ),
        ),
      );
}
