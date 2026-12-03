import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_helpers.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'fx.dart';
import 'series_detail_screen.dart';
import 'widgets.dart';

/// Şu an izlenen bir film ya da diziyi adıyla arayıp listeye ekleme.
class AddWatchingScreen extends StatefulWidget {
  const AddWatchingScreen({super.key});

  @override
  State<AddWatchingScreen> createState() => _AddWatchingScreenState();
}

class _AddWatchingScreenState extends State<AddWatchingScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  List<MediaTitle> _results = const [];
  bool _loading = false;
  bool _error = false;
  String? _adding;
  int _requestId = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () => _search(q));
  }

  Future<void> _search(String q) async {
    final id = ++_requestId;
    final app = AppScope.of(context);
    setState(() {
      _loading = q.trim().isNotEmpty;
      _error = false;
    });
    try {
      final list = await app.search(q);
      if (!mounted || id != _requestId) return;
      setState(() => _results = list);
    } catch (_) {
      if (!mounted || id != _requestId) return;
      setState(() => _error = true);
    } finally {
      if (mounted && id == _requestId) setState(() => _loading = false);
    }
  }

  Future<void> _add(MediaTitle t) async {
    final app = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final l = context.l;
    setState(() => _adding = t.id);
    try {
      final full = await app.addWatching(t);
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(l.addedToList(full.name))));
      if (full.type == TitleType.dizi) {
        // Diziyse hemen son izlenen bölümü seçebilsin.
        navigator.pushReplacement(
          MaterialPageRoute<void>(builder: (_) => SeriesDetailScreen(titleId: full.id)),
        );
      } else {
        navigator.pop();
      }
    } catch (_) {
      if (mounted) messenger.showSnackBar(SnackBar(content: Text(l.searchError)));
    } finally {
      if (mounted) setState(() => _adding = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = context.l;
    final query = _controller.text.trim();
    return AuroraBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                child: Row(children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                    onPressed: () => Navigator.maybePop(context),
                  ),
                  Expanded(
                    child: GradientText(l.addWatching, style: Theme.of(context).textTheme.headlineSmall),
                  ),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: GlassPanel(
                  radius: 24,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  child: Row(children: [
                    const Icon(Icons.search_rounded, color: AppColors.primaryLight),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        autofocus: true,
                        textInputAction: TextInputAction.search,
                        onChanged: _onChanged,
                        onSubmitted: _search,
                        decoration: InputDecoration(
                          hintText: l.searchTitleHint,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                        ),
                      ),
                    ),
                    if (_loading)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                      ),
                  ]),
                ),
              ),
              Expanded(
                child: query.isEmpty
                    ? _Hint(icon: Icons.local_movies_rounded, text: l.searchStartHint)
                    : _error
                        ? _Hint(icon: Icons.wifi_off_rounded, text: l.searchError)
                        : _results.isEmpty && !_loading
                            ? _Hint(icon: Icons.search_off_rounded, text: l.noResults)
                            : ListView.separated(
                                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                                itemCount: _results.length,
                                separatorBuilder: (_, _) => const SizedBox(height: 10),
                                itemBuilder: (context, i) {
                                  final t = _results[i];
                                  return _ResultCard(
                                    title: t,
                                    onList: app.isOnMyList(t.id),
                                    busy: _adding == t.id,
                                    onAdd: _adding == null ? () => _add(t) : null,
                                  );
                                },
                              ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 48, color: AppColors.primaryLight),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted)),
          ]),
        ),
      );
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.title, required this.onList, required this.busy, required this.onAdd});

  final MediaTitle title;
  final bool onList;
  final bool busy;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final kind = title.type == TitleType.film ? l.tagFilm : l.tagSeries;
    return GlassPanel(
      padding: const EdgeInsets.all(10),
      child: Row(children: [
        PosterBox(title: title, size: 56),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              title.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 16, fontVariations: [FontVariation('wght', 700)]),
            ),
            const SizedBox(height: 4),
            Text(
              title.year > 0 ? '$kind · ${title.year}' : kind,
              style: const TextStyle(fontSize: 12, color: AppColors.primaryLight),
            ),
          ]),
        ),
        const SizedBox(width: 8),
        if (onList)
          Tooltip(
            message: l.onMyList,
            child: const Icon(Icons.check_circle_rounded, color: AppColors.accent, size: 28),
          )
        else if (busy)
          const SizedBox(
            width: 40,
            height: 40,
            child: Padding(
              padding: EdgeInsets.all(10),
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(shape: BoxShape.circle, gradient: AppColors.signature, boxShadow: AppColors.glow()),
            child: IconButton(
              tooltip: l.add,
              icon: const Icon(Icons.add_rounded, color: AppColors.onPrimary),
              onPressed: onAdd,
            ),
          ),
      ]),
    );
  }
}
