import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_helpers.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'fx.dart';
import 'widgets.dart';

/// Grupla film/dizi seçme: kartı sağa kaydır = beğen, sola = geç.
/// Gruptaki herkes beğenirse "Eşleşme!" çıkar.
class MatchScreen extends StatefulWidget {
  const MatchScreen({super.key});

  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen> {
  int _groupIndex = 0;
  TitleType? _type; // null = hepsi

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final groupIndex = _groupIndex.clamp(0, app.groups.length - 1);
    final group = app.groups[groupIndex];
    final deck = app.deckFor(group, type: _type);
    final matches = app.matchesFor(group);

    final text = Theme.of(context).textTheme;
    final l = context.l;
    final names = [for (final id in group.memberIds) personName(l, app, id)];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: PopupMenuButton<int>(
                  tooltip: l.chooseGroup,
                  initialValue: groupIndex,
                  onSelected: (i) => setState(() => _groupIndex = i),
                  color: AppColors.cardHigh,
                  itemBuilder: (_) => [
                    for (var i = 0; i < app.groups.length; i++)
                      PopupMenuItem(
                        value: i,
                        child: Text(groupName(l, app.groups[i])),
                      ),
                  ],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.watchingWithWho,
                        style: text.labelSmall?.copyWith(
                          color: AppColors.textMuted,
                          letterSpacing: 1.6,
                        ),
                      ),
                      Row(
                        children: [
                          Flexible(
                            child: GradientText(
                              groupName(l, group),
                              style: text.headlineMedium,
                            ),
                          ),
                          const Icon(
                            Icons.expand_more_rounded,
                            color: AppColors.textMuted,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Badge(
                label: Text('${matches.length}'),
                isLabelVisible: matches.isNotEmpty,
                backgroundColor: AppColors.gold,
                textColor: AppColors.onPrimary,
                child: GlassPanel(
                  radius: 24,
                  child: IconButton(
                    tooltip: l.matches,
                    icon: const Icon(
                      Icons.celebration_outlined,
                      color: AppColors.text,
                    ),
                    onPressed: () => _showMatches(context, matches),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _Avatars(names: names),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  names.join(', '),
                  style: text.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (value, label) in [
                (null, l.all),
                (TitleType.film, l.film),
                (TitleType.dizi, l.series),
              ]) ...[
                _FilterPill(
                  label: label,
                  selected: _type == value,
                  onTap: () => setState(() => _type = value),
                ),
              ],
            ],
          ),
          const SizedBox(height: 18),
          Expanded(
            child: deck.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.movie_filter_outlined,
                          size: 48,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l.deckEmpty,
                          style: text.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : _SwipeCard(
                    key: ValueKey(deck.first.id),
                    title: deck.first,
                    groupPlatforms: app.groupPlatforms(group),
                    onLike: () {
                      final t = deck.first;
                      if (app.like(group, t)) _celebrate(context, t, names);
                    },
                    onPass: () => app.pass(group, deck.first),
                  ),
          ),
        ],
      ),
    );
  }

  void _celebrate(BuildContext context, MediaTitle t, List<String> names) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        opaque: false,
        barrierColor: Colors.black54,
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, _, _) => _MatchOverlay(title: t, names: names),
        transitionsBuilder: (_, anim, _, child) => FadeTransition(
          opacity: anim,
          child: ScaleTransition(
            scale: Tween(
              begin: 0.9,
              end: 1.0,
            ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutBack)),
            child: child,
          ),
        ),
      ),
    );
  }

  void _showMatches(BuildContext context, List<MediaTitle> matches) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            context.l.matches,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (matches.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(context.l.noMatchesYet),
            ),
          for (final t in matches)
            ListTile(
              leading: PosterBox(title: t, size: 32),
              title: Text(t.name),
              subtitle: Text(
                '${t.type == TitleType.film ? context.l.film : context.l.series} · ${t.platforms.map((p) => p.label).join(', ')}',
              ),
            ),
        ],
      ),
    );
  }
}

/// Sürüklenebilir kart: sağa çek = beğen, sola çek = geç.
/// Sürüklerken kart döner ve "İZLERİM" / "GEÇ" damgası belirir.
class _SwipeCard extends StatefulWidget {
  const _SwipeCard({
    super.key,
    required this.title,
    required this.groupPlatforms,
    required this.onLike,
    required this.onPass,
  });

  final MediaTitle title;
  final Set<Platform> groupPlatforms;
  final VoidCallback onLike;
  final VoidCallback onPass;

  @override
  State<_SwipeCard> createState() => _SwipeCardState();
}

class _SwipeCardState extends State<_SwipeCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 260),
      )..addListener(
        () => setState(() => _offset = _tween?.evaluate(_anim) ?? _offset),
      );

  Offset _offset = Offset.zero;
  Tween<Offset>? _tween;

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Future<void> _animateTo(Offset target) async {
    _tween = Tween(begin: _offset, end: target);
    await _anim.forward(from: 0);
  }

  Future<void> _fly(bool like) async {
    final width = MediaQuery.sizeOf(context).width;
    await _animateTo(Offset((like ? 1.6 : -1.6) * width, _offset.dy + 40));
    like ? widget.onLike() : widget.onPass();
  }

  void _onEnd(DragEndDetails d) {
    final width = MediaQuery.sizeOf(context).width;
    final vx = d.velocity.pixelsPerSecond.dx;
    if (_offset.dx > width * 0.28 || vx > 900) {
      _fly(true);
    } else if (_offset.dx < -width * 0.28 || vx < -900) {
      _fly(false);
    } else {
      _animateTo(Offset.zero);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final t = (_offset.dx / (width * 0.35)).clamp(-1.0, 1.0);
    return Column(
      children: [
        Expanded(
          child: GestureDetector(
            onPanUpdate: (d) => setState(() => _offset += d.delta),
            onPanEnd: _onEnd,
            child: Transform.translate(
              offset: _offset,
              child: Transform.rotate(
                angle: t * 0.18,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _PosterCard(
                      title: widget.title,
                      groupPlatforms: widget.groupPlatforms,
                    ),
                    Positioned(
                      top: 28,
                      left: 24,
                      child: _Stamp(
                        label: context.l.stampLike,
                        color: AppColors.primaryLight,
                        angle: -0.25,
                        opacity: t.clamp(0, 1),
                      ),
                    ),
                    Positioned(
                      top: 28,
                      right: 24,
                      child: _Stamp(
                        label: context.l.stampPass,
                        color: AppColors.hot,
                        angle: 0.25,
                        opacity: (-t).clamp(0, 1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _RoundAction(
              label: context.l.pass,
              icon: Icons.close_rounded,
              size: 60,
              onTap: () => _fly(false),
            ),
            const SizedBox(width: 36),
            _RoundAction(
              label: context.l.like,
              icon: Icons.favorite_rounded,
              size: 76,
              onTap: () => _fly(true),
              highlighted: true,
            ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp({
    required this.label,
    required this.color,
    required this.angle,
    required this.opacity,
  });

  final String label;
  final Color color;
  final double angle;
  final double opacity;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Opacity(
      opacity: opacity,
      child: Transform.rotate(
        angle: angle,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(color: color, width: 4),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Bricolage',
              fontSize: 30,
              fontVariations: const [FontVariation('wght', 800)],
              letterSpacing: 1.5,
              color: color,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Tam boy afiş kartı: afiş arka planda, bilgiler alttaki karartmanın üstünde.
class _PosterCard extends StatelessWidget {
  const _PosterCard({required this.title, required this.groupPlatforms});

  final MediaTitle title;
  final Set<Platform> groupPlatforms;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final meta = [
      title.type == TitleType.film
          ? context.l.film
          : context.l.seriesSeasons(title.seasons.length),
      '${title.year}',
      ...title.genres.take(2),
    ].join('  ·  ');

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: AppColors.signature,
        boxShadow: AppColors.glow(),
      ),
      padding: const EdgeInsets.all(2), // ince renkli çerçeve
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          fit: StackFit.expand,
          children: [
            PosterFill(title: title),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.35, 1],
                  colors: [Color(0x000A241F), Color(0xF20A241F)],
                ),
              ),
            ),
            Positioned(
              top: 16,
              left: 16,
              child: _Tag(
                label: title.type == TitleType.film
                    ? context.l.tagFilm
                    : context.l.tagSeries,
                color: title.type == TitleType.film
                    ? AppColors.primary
                    : AppColors.accent,
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title.name, style: text.headlineMedium, maxLines: 2),
                  const SizedBox(height: 6),
                  Text(meta, style: text.bodySmall),
                  const SizedBox(height: 10),
                  Text(
                    title.overview,
                    style: text.bodyMedium?.copyWith(
                      color: AppColors.text.withValues(alpha: 0.85),
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 14),
                  PlatformChips(
                    platforms: title.platforms,
                    highlight: groupPlatforms,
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

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      label,
      style: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 11,
        fontVariations: [FontVariation('wght', 800)],
        letterSpacing: 1.2,
        color: AppColors.onPrimary,
      ),
    ),
  );
}

/// Yuvarlak eylem düğmesi; vurgulu olan imza geçişli ve ışıltılı.
class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.label,
    required this.icon,
    required this.size,
    required this.onTap,
    this.highlighted = false,
  });

  final String label;
  final IconData icon;
  final double size;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: highlighted ? AppColors.signature : null,
            color: highlighted ? null : AppColors.card,
            border: highlighted
                ? null
                : Border.all(color: AppColors.line, width: 1.5),
            boxShadow: highlighted ? AppColors.glow() : null,
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Icon(
              icon,
              size: size * 0.45,
              color: highlighted ? AppColors.onAccent : AppColors.text,
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: selected
              ? AppColors.text
              : Colors.white.withValues(alpha: 0.06),
          border: Border.all(
            color: selected
                ? AppColors.text
                : Colors.white.withValues(alpha: 0.12),
          ),
        ),
        child: Center(
          widthFactor: 1,
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontVariations: [FontVariation('wght', selected ? 700 : 500)],
              color: selected ? AppColors.background : AppColors.textMuted,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Üst üste binen yuvarlak baş harfler.
class _Avatars extends StatelessWidget {
  const _Avatars({required this.names});

  final List<String> names;

  static const _colors = [
    AppColors.primary,
    AppColors.accent,
    AppColors.hot,
    AppColors.primaryLight,
  ];

  @override
  Widget build(BuildContext context) {
    final shown = names.take(4).toList();
    return SizedBox(
      width: 28.0 + (shown.length - 1) * 20,
      height: 28,
      child: Stack(
        children: [
          for (var i = 0; i < shown.length; i++)
            Positioned(
              left: i * 20.0,
              child: Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _colors[i % _colors.length],
                  border: Border.all(color: AppColors.background, width: 2),
                ),
                child: Text(
                  shown[i].characters.first,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontVariations: [FontVariation('wght', 800)],
                    color: AppColors.onPrimary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Tam ekran "Eşleşme!" anı.
class _MatchOverlay extends StatelessWidget {
  const _MatchOverlay({required this.title, required this.names});

  final MediaTitle title;
  final List<String> names;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AuroraBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                const Spacer(),
                Text(
                  context.l.everyoneAgrees,
                  style: text.labelMedium?.copyWith(
                    color: AppColors.accent,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 8),
                GradientText(
                  context.l.itsAMatch,
                  style: text.displaySmall?.copyWith(fontSize: 56),
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.cream,
                      AppColors.gold,
                      AppColors.primaryLight,
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: 200,
                  height: 280,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: AppColors.signature,
                      boxShadow: AppColors.glow(),
                    ),
                    padding: const EdgeInsets.all(2),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: PosterFill(title: title),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  title.name,
                  style: text.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  context.l.wantToWatch(names.join(', ')),
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(color: AppColors.textMuted),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      gradient: AppColors.signature,
                      boxShadow: AppColors.glow(),
                    ),
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.onPrimary,
                        minimumSize: const Size.fromHeight(56),
                      ),
                      child: Text(context.l.letsWatch),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
