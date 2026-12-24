// Flutter authentication UI: sign-in and account creation sheet.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/app_language.dart';
import '../core/app_strings.dart';
import '../repositories/auth_repository.dart';

enum AuthSheetMode { signIn, signUp }

Future<void> showAuthSheet({
  required BuildContext context,
  required AuthRepository authRepository,
  required AppLanguage language,
  AuthSheetMode initialMode = AuthSheetMode.signIn,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: AuthSheet(
          authRepository: authRepository,
          language: language,
          initialMode: initialMode,
        ),
      );
    },
  );
}

class AuthSheet extends StatefulWidget {
  const AuthSheet({
    super.key,
    required this.authRepository,
    required this.language,
    required this.initialMode,
  });

  final AuthRepository authRepository;
  final AppLanguage language;
  final AuthSheetMode initialMode;

  @override
  State<AuthSheet> createState() => _AuthSheetState();
}

class _AuthSheetState extends State<AuthSheet> {
  late AuthSheetMode _mode = widget.initialMode;
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;
  String? _errorText;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(widget.language);
    final theme = Theme.of(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                strings.authSheetTitle,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                strings.authSheetSubtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                children: [
                  ChoiceChip(
                    label: Text(strings.signInLabel),
                    selected: _mode == AuthSheetMode.signIn,
                    onSelected: (_) => setState(() {
                      _mode = AuthSheetMode.signIn;
                      _errorText = null;
                    }),
                  ),
                  ChoiceChip(
                    label: Text(strings.createAccountLabel),
                    selected: _mode == AuthSheetMode.signUp,
                    onSelected: (_) => setState(() {
                      _mode = AuthSheetMode.signUp;
                      _errorText = null;
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (_mode == AuthSheetMode.signUp) ...[
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: strings.nameLabel,
                    prefixIcon: const Icon(Icons.person_outline_rounded),
                  ),
                  validator: (value) {
                    if (_mode == AuthSheetMode.signUp &&
                        (value == null || value.trim().length < 2)) {
                      return strings.validationName();
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: strings.emailLabel,
                  prefixIcon: const Icon(Icons.email_outlined),
                ),
                validator: (value) {
                  final email = value?.trim() ?? '';
                  if (email.isEmpty || !email.contains('@')) {
                    return strings.validationEmail();
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: strings.passwordLabel,
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                ),
                validator: (value) {
                  if ((value ?? '').trim().length < 6) {
                    return strings.validationPassword();
                  }
                  return null;
                },
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorText!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          _mode == AuthSheetMode.signIn
                              ? strings.authSubmitSignIn
                              : strings.authSubmitSignUp,
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final strings = AppStrings.of(widget.language);

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });

    try {
      if (_mode == AuthSheetMode.signIn) {
        await widget.authRepository.signIn(
          email: _emailController.text,
          password: _passwordController.text,
          language: widget.language,
        );
      } else {
        await widget.authRepository.signUp(
          displayName: _nameController.text,
          email: _emailController.text,
          password: _passwordController.text,
          language: widget.language,
        );
      }

      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(strings.authSuccessSnack)));
    } on FirebaseAuthException catch (error) {
      setState(() {
        _errorText = strings.firebaseError(error.code);
      });
    } catch (_) {
      setState(() {
        _errorText = strings.firebaseError('unknown');
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }
}
