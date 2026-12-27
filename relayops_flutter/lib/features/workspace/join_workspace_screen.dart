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
import '../../widgets/states.dart';
import 'workspace_providers.dart';

class JoinWorkspaceScreen extends ConsumerStatefulWidget {
  const JoinWorkspaceScreen({super.key});

  @override
  ConsumerState<JoinWorkspaceScreen> createState() =>
      _JoinWorkspaceScreenState();
}

class _JoinWorkspaceScreenState extends ConsumerState<JoinWorkspaceScreen> {
  final _form = GlobalKey<FormState>();
  final _code = TextEditingController();
  var _busy = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      // Joining again changes nothing on the server, so say so here.
      final mine = await ref.read(myWorkspacesProvider.future);
      final joined = await client.workspace.joinWorkspace(_code.text);
      HapticFeedback.mediumImpact();
      if (!mounted) return;
      ref.invalidate(myWorkspacesProvider);
      if (mine.any((w) => w.workspaceId == joined.workspaceId)) {
        showMessage(context, Strings.alreadyMember(joined.name));
      }
      context.go(Routes.workspace(joined.workspaceId));
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      showMessage(context, errorMessage(error));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text(Strings.joinWorkspace)),
    body: Form(
      key: _form,
      child: FormPage(
        children: [
          TextFormField(
            controller: _code,
            autofocus: true,
            autocorrect: false,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[a-zA-Z0-9]')),
              LengthLimitingTextInputFormatter(8),
            ],
            decoration: const InputDecoration(
              labelText: Strings.inviteCode,
              helperText: Strings.inviteCodeHint,
            ),
            autovalidateMode: AutovalidateMode.onUserInteractionIfError,
            validator: (value) =>
                value?.length == 8 ? null : Strings.inviteCodeError,
            onFieldSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 24),
          SubmitButton(label: Strings.join, busy: _busy, onPressed: _submit),
        ],
      ),
    ),
  );
}
