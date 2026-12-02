import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_helpers.dart';

/// E-posta ve şifreyle giriş / kayıt.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.auth, required this.onSignedIn, required this.onTryDemo});

  final FirebaseAuth auth;

  /// Giriş başarılı olunca kullanıcı ve (kayıtta) girilen ad ile çağrılır.
  final void Function(User user, String? name) onSignedIn;
  final VoidCallback onTryDemo;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final email = _email.text.trim();
      final cred = _register
          ? await widget.auth.createUserWithEmailAndPassword(email: email, password: _password.text)
          : await widget.auth.signInWithEmailAndPassword(email: email, password: _password.text);
      final name = _register ? _name.text.trim() : null;
      if (name != null) await cred.user!.updateDisplayName(name);
      widget.onSignedIn(cred.user!, name);
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _error = _message(context.l, e.code));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static String _message(L10n l, String code) => switch (code) {
        'invalid-email' => l.authInvalidEmail,
        'email-already-in-use' => l.authEmailInUse,
        'weak-password' => l.authWeakPassword,
        'user-not-found' || 'wrong-password' || 'invalid-credential' => l.authWrongCredentials,
        'network-request-failed' => l.authNoNetwork,
        'too-many-requests' => l.authTooMany,
        _ => l.errGeneric(code),
      };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = context.l;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _form,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l.appTitle, style: text.displaySmall, textAlign: TextAlign.center),
                      const SizedBox(height: 8),
                      Text(l.tagline, textAlign: TextAlign.center),
                      const SizedBox(height: 32),
                      if (_register) ...[
                        TextFormField(
                          controller: _name,
                          decoration: InputDecoration(labelText: l.yourName, border: const OutlineInputBorder()),
                          textCapitalization: TextCapitalization.words,
                          autofillHints: const [AutofillHints.givenName],
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? l.enterName
                              : (v.trim().length > 40 ? l.max40 : null),
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextFormField(
                        controller: _email,
                        decoration: InputDecoration(labelText: l.email, border: const OutlineInputBorder()),
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        validator: (v) => (v == null || !v.contains('@')) ? l.enterValidEmail : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _password,
                        decoration: InputDecoration(labelText: l.password, border: const OutlineInputBorder()),
                        obscureText: true,
                        autofillHints: [_register ? AutofillHints.newPassword : AutofillHints.password],
                        validator: (v) => (v == null || v.length < 6) ? l.min6 : null,
                        onFieldSubmitted: (_) => _submit(),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                      ],
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: _busy ? null : _submit,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(_register ? l.createAccount : l.signIn),
                        ),
                      ),
                      TextButton(
                        onPressed: _busy ? null : () => setState(() => _register = !_register),
                        child: Text(_register ? l.haveAccount : l.newAccount),
                      ),
                      const Divider(height: 32),
                      OutlinedButton(onPressed: widget.onTryDemo, child: Text(l.tryDemo)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
