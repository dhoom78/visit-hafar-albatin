// Flutter UI: favorite note bottom sheet.
import 'package:flutter/material.dart';

import '../core/app_language.dart';
import '../core/app_strings.dart';
import '../models/place.dart';

Future<String?> showFavoriteReasonSheet({
  required BuildContext context,
  required AppLanguage language,
  required Place place,
  String initialReason = '',
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: _FavoriteReasonSheet(
          language: language,
          place: place,
          initialReason: initialReason,
        ),
      );
    },
  );
}

class _FavoriteReasonSheet extends StatefulWidget {
  const _FavoriteReasonSheet({
    required this.language,
    required this.place,
    required this.initialReason,
  });

  final AppLanguage language;
  final Place place;
  final String initialReason;

  @override
  State<_FavoriteReasonSheet> createState() => _FavoriteReasonSheetState();
}

class _FavoriteReasonSheetState extends State<_FavoriteReasonSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialReason,
  );
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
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
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.favoriteReasonTitle,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                strings.favoriteReasonSubtitle(
                  widget.place.name(widget.language),
                ),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _controller,
                autofocus: true,
                minLines: 3,
                maxLines: 5,
                decoration: InputDecoration(
                  labelText: strings.favoriteReasonLabel,
                  hintText: strings.favoriteReasonHint,
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if ((value ?? '').trim().isEmpty) {
                    return strings.validationFavoriteReason();
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(strings.cancelLabel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        if (!_formKey.currentState!.validate()) return;
                        Navigator.of(context).pop(_controller.text.trim());
                      },
                      child: Text(strings.saveFavoriteReasonCta),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
