import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_helpers.dart';

import '../logic/spoiler.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'fx.dart';

/// Bir arkadaşla dizi sohbeti. Her mesaj bir bölüme bağlıdır:
/// - O bölümü izlemediysen mesaj kilitli görünür.
/// - Yalnızca ikinizin de izlediği bölümler hakkında yazabilirsin.
class EpisodeChatScreen extends StatefulWidget {
  const EpisodeChatScreen({super.key, required this.titleId, required this.friendId});

  final String titleId;
  final String friendId;

  @override
  State<EpisodeChatScreen> createState() => _EpisodeChatScreenState();
}

class _EpisodeChatScreenState extends State<EpisodeChatScreen> {
  final _controller = TextEditingController();
  EpisodeRef? _target;
  Stream<List<EpisodeMessage>>? _stream;
  EpisodeRef? _streamFor;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final t = app.title(widget.titleId);
    final friend = app.friend(widget.friendId);
    final mine = app.progressOf('me', t.id);
    final theirs = app.progressOf(friend.id, t.id);
    final shared = SpoilerGuard.sharedProgress(mine, theirs);
    final postable = SpoilerGuard.allEpisodes(t)
        .where((ep) => SpoilerGuard.canPost(ep, mine, theirs))
        .toList();
    final target = postable.contains(_target) ? _target : (postable.isEmpty ? null : postable.last);
    // İlerlemem değişince akışı yenile: sunucu yalnızca izlediğim bölümlere kadarını verir.
    if (_stream == null || _streamFor != mine) {
      _stream = app.conversationStream(t, friend.id);
      _streamFor = mine;
    }
    final name = personName(context.l, app, friend.id);

    return AuroraBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              // Üst bilgi: kim, hangi dizi, güvenli bölge.
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                child: Row(children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                    onPressed: () => Navigator.maybePop(context),
                  ),
                  _Avatar(letter: name.characters.first, size: 42),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(name, style: Theme.of(context).textTheme.titleLarge, overflow: TextOverflow.ellipsis),
                      Text(t.name,
                          style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                          overflow: TextOverflow.ellipsis),
                    ]),
                  ),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: GlassPanel(
                  radius: 18,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(children: [
                    const Icon(Icons.shield_moon_rounded, size: 18, color: AppColors.primaryLight),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        shared == EpisodeRef.none
                            ? context.l.noSharedEpisode
                            : context.l.safeZone(episodeLabel(context.l, shared)),
                        style: const TextStyle(fontSize: 13, color: AppColors.cream),
                      ),
                    ),
                  ]),
                ),
              ),
              Expanded(
                child: StreamBuilder<List<EpisodeMessage>>(
                  stream: _stream,
                  builder: (context, snap) {
                    final messages = snap.data ?? const <EpisodeMessage>[];
                    final children = <Widget>[];
                    EpisodeRef? lastEp;
                    for (final m in messages) {
                      if (m.episode != lastEp) {
                        children.add(_EpisodeDivider(label: episodeLabel(context.l, m.episode)));
                        lastEp = m.episode;
                      }
                      children.add(_Bubble(message: m, visible: SpoilerGuard.canSee(m, mine)));
                    }
                    return ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      children: [
                        if (snap.hasError)
                          Text(context.l.messagesLoadError, style: const TextStyle(color: AppColors.hot)),
                        ...children,
                        if (app.isOnline && mine < theirs)
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              context.l.friendAheadHint,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                child: GlassPanel(
                  radius: 28,
                  padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
                  child: target == null
                      ? Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(children: [
                            const Icon(Icons.lock_rounded, size: 18, color: AppColors.primaryLight),
                            const SizedBox(width: 8),
                            Expanded(child: Text(context.l.chatOpensHint, style: const TextStyle(fontSize: 13))),
                          ]),
                        )
                      : Row(
                          children: [
                            PopupMenuButton<EpisodeRef>(
                              tooltip: context.l.episodes,
                              initialValue: target,
                              onSelected: (ep) => setState(() => _target = ep),
                              itemBuilder: (_) => [
                                for (final ep in postable.reversed)
                                  PopupMenuItem(value: ep, child: Text(episodeLabel(context.l, ep))),
                              ],
                              child: Container(
                                height: 44,
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryContainer,
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
                                ),
                                child: Row(mainAxisSize: MainAxisSize.min, children: [
                                  Text(
                                    context.l.episodeShort(target.season, target.episode),
                                    style: const TextStyle(
                                      color: AppColors.primaryLight,
                                      fontVariations: [FontVariation('wght', 700)],
                                    ),
                                  ),
                                  const Icon(Icons.expand_more_rounded, size: 18, color: AppColors.primaryLight),
                                ]),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _controller,
                                decoration: InputDecoration(
                                  hintText: context.l.typeMessage,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  filled: false,
                                  isDense: true,
                                ),
                                onSubmitted: (_) => _send(app, t, target),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppColors.signature,
                                boxShadow: AppColors.glow(),
                              ),
                              child: IconButton(
                                tooltip: context.l.send,
                                icon: const Icon(Icons.send_rounded, color: AppColors.onPrimary),
                                onPressed: () => _send(app, t, target),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _send(AppState app, MediaTitle t, EpisodeRef ep) {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    app.sendMessage(t, widget.friendId, ep, text);
    _controller.clear();
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.letter, this.size = 28});
  final String letter;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppColors.signature),
        child: Text(
          letter,
          style: TextStyle(
            color: AppColors.onPrimary,
            fontSize: size * 0.42,
            fontVariations: const [FontVariation('wght', 800)],
          ),
        ),
      );
}

class _EpisodeDivider extends StatelessWidget {
  const _EpisodeDivider({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(children: [
          const Expanded(child: Divider(color: AppColors.line)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              label.toUpperCase(),
              style: const TextStyle(fontSize: 11, letterSpacing: 1.2, color: AppColors.primaryLight),
            ),
          ),
          const Expanded(child: Divider(color: AppColors.line)),
        ]),
      );
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.visible});

  final EpisodeMessage message;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    final mineMsg = message.authorId == 'me';
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(20),
      topRight: const Radius.circular(20),
      bottomLeft: Radius.circular(mineMsg ? 20 : 6),
      bottomRight: Radius.circular(mineMsg ? 6 : 20),
    );
    final Widget body = visible
        ? Text(
            message.text,
            style: TextStyle(color: mineMsg ? AppColors.onPrimary : AppColors.text, height: 1.35),
          )
        : Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.lock_rounded, size: 16, color: AppColors.primaryLight),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                context.l.spoilerHidden,
                style: const TextStyle(fontStyle: FontStyle.italic, color: AppColors.textMuted),
              ),
            ),
          ]);
    return Align(
      alignment: mineMsg ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 290),
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: mineMsg && visible ? AppColors.signature : null,
          color: mineMsg && visible ? null : AppColors.card.withValues(alpha: visible ? 0.85 : 0.5),
          border: visible && !mineMsg
              ? Border.all(color: AppColors.line)
              : (!visible ? Border.all(color: AppColors.gold.withValues(alpha: 0.4)) : null),
        ),
        child: body,
      ),
    );
  }
}
