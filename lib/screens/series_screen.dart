import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_helpers.dart';

import '../logic/spoiler.dart';
import '../state/app_state.dart';
import 'series_detail_screen.dart';
import 'fx.dart';
import 'widgets.dart';

/// Takip edilen diziler ve ilerleme.
class SeriesScreen extends StatelessWidget {
  const SeriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      children: [
        GradientText(context.l.navSeries, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        for (final t in app.mySeries)
          Card(
            child: ListTile(
              leading: PosterBox(title: t, size: 36),
              title: Text(t.name),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${episodeLabel(context.l, app.progressOf('me', t.id))} · '
                      '${context.l.friendsWatching(app.friendsWatching(t).length)}'),
                  const SizedBox(height: 4),
                  GradientProgress(
                    value: SpoilerGuard.watchedCount(t, app.progressOf('me', t.id)) / t.totalEpisodes,
                  ),
                ],
              ),
              trailing: IconButton(
                tooltip: context.l.markNextWatched,
                icon: const Icon(Icons.check_circle_outline),
                onPressed: () => app.markNextWatched(t),
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => SeriesDetailScreen(titleId: t.id)),
              ),
            ),
          ),
        if (app.otherSeries.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(context.l.startFollowing, style: Theme.of(context).textTheme.titleMedium),
          for (final t in app.otherSeries)
            ListTile(
              leading: PosterBox(title: t, size: 36),
              title: Text(t.name),
              subtitle: Text(context.l.friendsWatching(app.friendsWatching(t).length)),
              trailing: FilledButton.tonal(onPressed: () => app.followSeries(t), child: Text(context.l.follow)),
            ),
        ],
      ],
    );
  }
}
