// Flutter tab: account, support, language, and theme settings.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/app_language.dart';
import '../../core/app_strings.dart';
import '../../core/url_actions.dart';
import '../../models/app_settings.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/settings_repository.dart';
import '../../widgets/auth_sheet.dart';
import '../../widgets/profile_edit_sheet.dart';
import '../../widgets/section_card.dart';
import '../../widgets/venture_ui.dart';

class MoreTab extends StatelessWidget {
  const MoreTab({
    super.key,
    required this.language,
    required this.strings,
    required this.user,
    required this.authRepository,
    required this.settingsRepository,
    required this.isDarkMode,
    required this.onThemeChanged,
    required this.onLanguageChanged,
    required this.onAuthRequested,
  });

  final AppLanguage language;
  final AppStrings strings;
  final User? user;
  final AuthRepository authRepository;
  final SettingsRepository settingsRepository;
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final ValueChanged<AuthSheetMode> onAuthRequested;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return VenturePageBackground(
      child: SafeArea(
        child: StreamBuilder<AppSettings>(
          stream: settingsRepository.watchPublicSettings(),
          builder: (context, snapshot) {
            final settings = snapshot.data ?? AppSettings.empty();

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
              children: [
                SectionCard(
                  title: user == null
                      ? strings.authSectionTitle
                      : strings.accountSectionTitle,
                  children: [
                    if (user == null)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.favoritesAuthSubtitle,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              FilledButton(
                                onPressed: () =>
                                    onAuthRequested(AuthSheetMode.signIn),
                                child: Text(strings.loginCta),
                              ),
                              FilledButton.tonal(
                                onPressed: () =>
                                    onAuthRequested(AuthSheetMode.signUp),
                                child: Text(strings.signupCta),
                              ),
                            ],
                          ),
                        ],
                      )
                    else
                      StreamBuilder<Map<String, dynamic>>(
                        stream: authRepository.watchUserProfile(user!.uid),
                        builder: (context, profileSnapshot) {
                          final profile =
                              profileSnapshot.data ?? const <String, dynamic>{};
                          final displayName = _valueOrFallback(
                            profile['displayName'] as String?,
                            fallback:
                                user!.displayName?.trim().isNotEmpty == true
                                ? user!.displayName
                                : user!.email,
                            placeholder: strings.accountSectionTitle,
                          );
                          final email = _valueOrFallback(
                            profile['email'] as String?,
                            fallback: user!.email,
                            placeholder: strings.notProvidedLabel,
                          );
                          final phone = _valueOrFallback(
                            profile['phone'] as String?,
                            placeholder: strings.notProvidedLabel,
                          );

                          Future<void> openEditor([
                            ProfileEditField field = ProfileEditField.name,
                          ]) {
                            return showProfileEditSheet(
                              context: context,
                              authRepository: authRepository,
                              language: language,
                              initialDisplayName: displayName,
                              initialEmail: user!.email ?? email,
                              initialPhone: phone == strings.notProvidedLabel
                                  ? ''
                                  : phone,
                              initialField: field,
                            );
                          }

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () => openEditor(),
                                  borderRadius: BorderRadius.circular(24),
                                  child: Ink(
                                    padding: const EdgeInsets.all(18),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primary
                                          .withValues(alpha: .06),
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 24,
                                          backgroundColor: theme
                                              .colorScheme
                                              .primary
                                              .withValues(alpha: .12),
                                          child: Icon(
                                            Icons.person_outline_rounded,
                                            color: theme.colorScheme.primary,
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                displayName,
                                                style: theme
                                                    .textTheme
                                                    .titleMedium
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                strings.tapToEditProfileLabel,
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(
                                                      color: theme
                                                          .colorScheme
                                                          .onSurfaceVariant,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Icon(
                                          Icons.edit_outlined,
                                          color: theme.colorScheme.primary,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.tonal(
                                  onPressed: authRepository.signOut,
                                  child: Text(strings.logoutCta),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                  ],
                ),
                if (settings.hasSupportContent) ...[
                  const SizedBox(height: 16),
                  SectionCard(
                    title: strings.supportSectionTitle,
                    children: [
                      if (settings.supportContacts.isEmpty)
                        Text(
                          strings.noSupportDataLabel,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        )
                      else
                        ...settings.supportContacts.map(
                          (contact) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Container(
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withValues(
                                  alpha: .06,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 4,
                                ),
                                leading: CircleAvatar(
                                  backgroundColor: theme.colorScheme.primary
                                      .withValues(alpha: .15),
                                  child: Icon(
                                    Icons.support_agent,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                                title: Text(contact.label(language)),
                                subtitle: Text(contact.value),
                                trailing: TextButton(
                                  onPressed: () async {
                                    final didLaunch = await openExternalUrl(
                                      contact.actionUrl,
                                    );
                                    if (!context.mounted || didLaunch) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          strings.actionFailedSnack,
                                        ),
                                      ),
                                    );
                                  },
                                  child: Text(contact.actionLabel(language)),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
                if (settings.hasFeedback) ...[
                  const SizedBox(height: 16),
                  SectionCard(
                    title: strings.feedbackSectionTitle,
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.feedback_outlined),
                        title: Text(
                          settings.feedbackLabel(
                            language,
                            strings.feedbackButtonLabel,
                          ),
                        ),
                        trailing: FilledButton(
                          onPressed: () async {
                            final didLaunch = await openExternalUrl(
                              settings.feedbackUrl!,
                            );
                            if (!context.mounted || didLaunch) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(strings.actionFailedSnack),
                              ),
                            );
                          },
                          child: Text(strings.openLinkLabel),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                SectionCard(
                  title: strings.customizationTitle,
                  children: [
                    SwitchListTile(
                      value: isDarkMode,
                      onChanged: onThemeChanged,
                      contentPadding: EdgeInsets.zero,
                      title: Text(strings.darkModeTitle),
                      subtitle: Text(strings.darkModeSubtitle),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.language),
                      title: Text(strings.languageTitle),
                      subtitle: Text(strings.languageLabel(language)),
                      trailing: DropdownButton<AppLanguage>(
                        value: language,
                        items: AppLanguage.values
                            .map(
                              (lang) => DropdownMenuItem<AppLanguage>(
                                value: lang,
                                child: Text(strings.languageLabel(lang)),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            onLanguageChanged(value);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

String _valueOrFallback(
  String? value, {
  String? fallback,
  required String placeholder,
}) {
  final primary = value?.trim() ?? '';
  if (primary.isNotEmpty) return primary;

  final secondary = fallback?.trim() ?? '';
  if (secondary.isNotEmpty) return secondary;

  return placeholder;
}
