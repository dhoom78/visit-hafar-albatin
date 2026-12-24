// Flutter startup screen: Firebase setup error and retry flow.
import 'package:flutter/material.dart';

import '../core/app_language.dart';
import '../core/app_strings.dart';

class BackendSetupScreen extends StatelessWidget {
  const BackendSetupScreen({
    super.key,
    required this.language,
    required this.onRetry,
    this.errorMessage,
    this.onLanguageChanged,
  });

  final AppLanguage language;
  final Future<void> Function() onRetry;
  final ValueChanged<AppLanguage>? onLanguageChanged;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(language);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.cloud_off_rounded,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            strings.setupTitle,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (onLanguageChanged != null)
                          DropdownButton<AppLanguage>(
                            value: language,
                            items: AppLanguage.values
                                .map(
                                  (value) => DropdownMenuItem<AppLanguage>(
                                    value: value,
                                    child: Text(strings.languageLabel(value)),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                onLanguageChanged!(value);
                              }
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      strings.setupSubtitle,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (errorMessage != null && errorMessage!.trim().isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(top: 16),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.errorContainer.withValues(
                            alpha: .4,
                          ),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          errorMessage!,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    const SizedBox(height: 20),
                    ...strings.setupSteps.map(
                      (step) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withValues(
                                  alpha: .12,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${strings.setupSteps.indexOf(step) + 1}',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(step)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(strings.retryLabel),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
