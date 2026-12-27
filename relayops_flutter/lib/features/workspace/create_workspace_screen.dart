// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../client.dart';
import '../../core/errors.dart';
import '../../core/router.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../widgets/cards.dart';
import '../../widgets/states.dart';
import 'workspace_providers.dart';

class CreateWorkspaceScreen extends ConsumerStatefulWidget {
  const CreateWorkspaceScreen({super.key});

  @override
  ConsumerState<CreateWorkspaceScreen> createState() =>
      _CreateWorkspaceScreenState();
}

class _CreateWorkspaceScreenState extends ConsumerState<CreateWorkspaceScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  var _template = Strings.templates.keys.first;
  var _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final created = await client.workspace.createWorkspace(
        _name.text.trim(),
        _template,
      );
      HapticFeedback.mediumImpact();
      if (!mounted) return;
      ref.invalidate(myWorkspacesProvider);
      context.go(Routes.workspace(created.workspaceId));
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      showMessage(context, errorMessage(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.createWorkspace)),
      body: Form(
        key: _form,
        child: FormPage(
          children: [
            TextFormField(
              controller: _name,
              maxLength: 60,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: Strings.workspaceName,
              ),
              autovalidateMode: AutovalidateMode.onUserInteractionIfError,
              validator: (value) => (value?.trim().length ?? 0) < 2
                  ? Strings.workspaceNameError
                  : null,
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 16),
            Text(Strings.chooseTemplate, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            for (final MapEntry(key: key, value: template)
                in Strings.templates.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: AppCard(
                  selected: _template == key,
                  onTap: () => setState(() => _template = key),
                  child: Semantics(
                    selected: _template == key,
                    child: Row(
                      children: [
                        IconBadge(templateIcon(key)),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                template.name,
                                style: theme.textTheme.titleMedium,
                              ),
                              Text(
                                template.description,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_template == key)
                          const Icon(
                            Icons.check_circle,
                            color: AppColors.accentLight,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            SubmitButton(
              label: Strings.createWorkspace,
              busy: _busy,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
