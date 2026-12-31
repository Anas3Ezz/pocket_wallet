import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/l10n/l10n.dart';

const _maxNameLength = 50;

class const EditNameDialog({required final String name, super.key})
    extends StatefulWidget {
  @override
  State<EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<EditNameDialog> {
  late final _controller = TextEditingController(text: widget.name);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.profileEditNameTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(labelText: l10n.profileNameLabel),
        textCapitalization: TextCapitalization.words,
        inputFormatters: [LengthLimitingTextInputFormatter(_maxNameLength)],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancelButton),
        ),
        ValueListenableBuilder(
          valueListenable: _controller,
          builder: (context, value, _) => FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(96, 48)),
            onPressed: value.text.trim().isEmpty
                ? null
                : () => Navigator.pop(context, value.text),
            child: Text(l10n.profileSaveButton),
          ),
        ),
      ],
    );
  }
}
