import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../breaches/breach_providers.dart';
import '../breaches/breach_source.dart';
import '../l10n/l10n.dart';
import 'breach_texts.dart';
import 'widgets.dart';

/// Checks one typed password against the passwords seen in known breaches.
/// The password stays on the phone, and nothing about the check is kept.
class PasswordCheckPage extends ConsumerStatefulWidget {
  const PasswordCheckPage({super.key});

  @override
  ConsumerState<PasswordCheckPage> createState() => _PasswordCheckPageState();
}

class _PasswordCheckPageState extends ConsumerState<PasswordCheckPage> {
  final _password = TextEditingController();
  bool _shown = false;
  bool _busy = false;

  /// How often the password that is in the field was seen. Null before a
  /// check and after the field changes.
  int? _seen;
  String? _problem;

  @override
  void dispose() {
    _password.clear();
    _password.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final password = _password.text;
    if (password.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _seen = null;
      _problem = null;
    });
    int? seen;
    String? problem;
    try {
      seen = await timesBreached(password, ref.read(breachSourceProvider));
    } on BreachSourceFailure catch (e) {
      problem = e.reason;
    } on Object catch (e) {
      problem = '$e';
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      // The answer is about the password that was asked about: when the
      // field was changed meanwhile, it says nothing.
      if (_password.text == password) {
        _seen = seen;
        _problem = problem;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final seen = _seen;
    final problem = _problem;
    return Scaffold(
      appBar: AppBar(title: Text(l.passwordCheckTile)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: ZtSpacing.sm),
        children: [
          Paragraph(l.passwordIntro, key: const Key('password-intro')),
          Padding(
            padding: const EdgeInsets.all(ZtSpacing.md),
            child: TextField(
              key: const Key('password-field'),
              controller: _password,
              obscureText: !_shown,
              // Nothing typed here is learned, suggested or saved by the
              // keyboard or the phone.
              autocorrect: false,
              enableSuggestions: false,
              enableIMEPersonalizedLearning: false,
              keyboardType: TextInputType.visiblePassword,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: l.passwordField,
                suffixIcon: IconButton(
                  key: const Key('password-show'),
                  tooltip: _shown ? l.passwordHide : l.passwordShow,
                  icon: Icon(
                    _shown
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                  onPressed: () => setState(() => _shown = !_shown),
                ),
              ),
              onChanged: (_) {
                if (_seen != null || _problem != null) {
                  setState(() {
                    _seen = null;
                    _problem = null;
                  });
                } else {
                  // The button wakes up with the first character.
                  setState(() {});
                }
              },
              onSubmitted: (_) => _check(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZtSpacing.md),
            child: FilledButton(
              key: const Key('password-check'),
              onPressed: _busy || _password.text.isEmpty ? null : _check,
              child: _busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l.passwordCheck),
            ),
          ),
          if (seen != null || problem != null)
            Padding(
              padding: const EdgeInsets.all(ZtSpacing.md),
              child: Card(
                key: const Key('password-result'),
                child: Padding(
                  padding: const EdgeInsets.all(ZtSpacing.md),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        problem != null
                            ? Icons.cloud_off_outlined
                            : seen! > 0
                            ? Icons.gpp_bad_outlined
                            : Icons.check_circle_outline,
                        color: problem == null && seen! > 0
                            ? theme.colorScheme.error
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: ZtSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              problem != null
                                  ? l.passwordFailed(problem)
                                  : seen! > 0
                                  ? l.passwordFound(seen, countText(l, seen))
                                  : l.passwordNotFound,
                              key: const Key('password-result-text'),
                              style: theme.textTheme.titleMedium,
                            ),
                            if (problem == null) ...[
                              const SizedBox(height: ZtSpacing.sm),
                              Text(
                                seen! > 0
                                    ? l.passwordFoundAdvice
                                    : l.passwordNotFoundNote,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Paragraph(l.passwordHow, key: const Key('password-how'), small: true),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZtSpacing.sm),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                key: const Key('password-source'),
                onPressed: () => openLink(context, ref, haveIBeenPwned),
                child: Text(l.breachSourceLink),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
