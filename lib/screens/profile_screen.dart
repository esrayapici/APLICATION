import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_helpers.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'fx.dart';

/// Abonelikler: eşleştirme yalnızca gruptaki aboneliklerde olan yapımları gösterir.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = context.l;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      children: [
        if (app.isOnline) ...[
          const _AccountCard(),
          const SizedBox(height: 24),
        ],
        GradientText(l.language, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 12),
        const _LanguagePicker(),
        const SizedBox(height: 28),
        GradientText(l.mySubscriptions, style: Theme.of(context).textTheme.headlineMedium),
        Text(l.subscriptionsHint),
        const SizedBox(height: 8),
        for (final p in Platform.values)
          CheckboxListTile(
            value: app.myPlatforms.contains(p),
            title: Text(p.label),
            onChanged: (_) => app.togglePlatform(p),
          ),
        const Divider(height: 32),
        Text(l.friends, style: Theme.of(context).textTheme.titleLarge),
        if (app.friends.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(l.noFriendsYet),
          ),
        for (final f in app.friends)
          ListTile(
            leading: CircleAvatar(child: Text(f.name.characters.first)),
            title: Text(f.name),
            subtitle: Text(f.platforms.map((p) => p.label).join(', ')),
          ),
      ],
    );
  }
}

/// Hesap bilgisi, arkadaş kodu ve arkadaş ekleme.
class _AccountCard extends StatefulWidget {
  const _AccountCard();

  @override
  State<_AccountCard> createState() => _AccountCardState();
}

class _AccountCardState extends State<_AccountCard> {
  final _code = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _add(AppState app) async {
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l;
    setState(() => _busy = true);
    try {
      final name = await app.addFriend(_code.text);
      _code.clear();
      messenger.showSnackBar(SnackBar(content: Text(l.friendAdded(name))));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(friendErrorText(l, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final code = app.myFriendCode ?? '…';
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: Text(context.l.hello(app.myName), style: text.titleLarge)),
              TextButton(onPressed: app.signOut, child: Text(context.l.signOut)),
            ]),
            const SizedBox(height: 12),
            Text(context.l.yourFriendCode),
            Row(children: [
              SelectableText(code, style: text.headlineSmall?.copyWith(letterSpacing: 4)),
              IconButton(
                tooltip: context.l.copy,
                icon: const Icon(Icons.copy),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: code));
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(context.l.codeCopied)));
                },
              ),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _code,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    labelText: context.l.friendsCode,
                    border: const OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _add(app),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(onPressed: _busy ? null : () => _add(app), child: Text(context.l.add)),
            ]),
          ],
        ),
      ),
    );
  }
}

/// Dil seçimi: telefonun dili ya da Türkçe / Română / English.
class _LanguagePicker extends StatelessWidget {
  const _LanguagePicker();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final options = <(Locale?, String)>[
      (null, context.l.systemLanguage),
      for (final loc in supportedAppLocales) (loc, localeName(loc)),
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (loc, name) in options)
          ChoiceChip(
            label: Text(
              name,
              style: TextStyle(
                fontVariations: const [FontVariation('wght', 600)],
                color: app.locale == loc ? AppColors.onPrimary : AppColors.text,
              ),
            ),
            selected: app.locale == loc,
            showCheckmark: false,
            onSelected: (_) => app.setLocale(loc),
          ),
      ],
    );
  }
}
