
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/models/models.dart';
import '../providers/collection_provider.dart';
import '../providers/connectivity_provider.dart';

/// Displays the current online, offline, cached or pending sync state.
class SyncStatusIndicator extends StatelessWidget {
  const SyncStatusIndicator({
    super.key,
    required this.pending,
    required this.fromCache,
  });

  final bool pending;
  final bool fromCache;

  @override
  Widget build(BuildContext context) {
    final online = context.watch<ConnectivityProvider>().online;

    late final IconData icon;
    late final String text;
    late final Color color;

    if (!online) {
      icon = Icons.cloud_off;
      text = 'Offline - changes will sync later';
      color = Colors.orange;
    } else if (pending) {
      icon = Icons.sync;
      text = 'Pending synchronisation';
      color = Colors.amber.shade800;
    } else if (fromCache) {
      icon = Icons.storage;
      text = 'Showing cached data';
      color = Colors.blueGrey;
    } else {
      icon = Icons.cloud_done;
      text = 'Synced with server';
      color = Colors.green;
    }

    return Container(
      width: double.infinity,
      color: color.withValues(alpha: 0.12),
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 6,
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

/// Reusable card for modules, assignments, sessions and notes.
class EntityCard extends StatelessWidget {
  const EntityCard({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: leading,
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: subtitle == null || subtitle!.isEmpty
            ? null
            : Text(
                subtitle!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (trailing != null) trailing!,
            if (onEdit != null)
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Edit',
                onPressed: onEdit,
              ),
            if (onDelete != null)
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Delete',
                onPressed: onDelete,
              ),
          ],
        ),
      ),
    );
  }
}

/// Displays loading, error, empty and collection-list states.
class CollectionView<T extends Entity> extends StatelessWidget {
  const CollectionView({
    super.key,
    required this.provider,
    required this.emptyText,
    required this.itemBuilder,
    this.items,
  });

  final CollectionProvider<T> provider;
  final String emptyText;
  final Widget Function(BuildContext, T) itemBuilder;
  final List<T>? items;

  @override
  Widget build(BuildContext context) {
    final list = items ?? provider.items;

    return Column(
      children: [
        SyncStatusIndicator(
          pending: provider.hasPendingWrites,
          fromCache: provider.fromCache,
        ),
        Expanded(
          child: provider.loading
              ? const Center(
                  child: CircularProgressIndicator(),
                )
              : provider.error != null && list.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          provider.error!,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : list.isEmpty
                      ? Center(
                          child: Text(
                            emptyText,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 88),
                          itemCount: list.length,
                          itemBuilder: (context, index) {
                            return itemBuilder(context, list[index]);
                          },
                        ),
        ),
      ],
    );
  }
}

/// Displays a snackbar message.
void snack(BuildContext context, String msg) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(msg)),
    );
}

/// Asks the user to confirm a delete operation.
Future<bool> confirmDelete(
  BuildContext context,
  String what,
) async {
  return await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Delete?'),
          content: Text('Delete "$what"? This cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      ) ??
      false;
}

/// Form dialog which owns its TextEditingControllers.
///
/// Controllers are disposed only when the dialog is removed from
/// the widget tree. Screen code must not dispose these controllers.
class _ManagedFormDialog extends StatefulWidget {
  const _ManagedFormDialog({
    required this.title,
    required this.formKey,
    required this.fields,
    required this.controllers,
    required this.onSave,
  });

  final String title;
  final GlobalKey<FormState> formKey;
  final List<Widget> fields;
  final List<TextEditingController> controllers;
  final Future<bool> Function() onSave;

  @override
  State<_ManagedFormDialog> createState() =>
      _ManagedFormDialogState();
}

class _ManagedFormDialogState extends State<_ManagedFormDialog> {
  bool _saving = false;

  @override
  void dispose() {
    for (final controller in widget.controllers) {
      controller.dispose();
    }

    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;

    final form = widget.formKey.currentState;

    if (form == null || !form.validate()) {
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      final success = await widget.onSave();

      if (!mounted) return;

      if (success) {
        Navigator.of(context).pop();
      } else {
        setState(() {
          _saving = false;
        });

        snack(context, 'Could not save. Your input was kept.');
      }
    } catch (error, stackTrace) {
      debugPrint('EduTrack form save error: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _saving = false;
      });

      snack(context, 'Save failed. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Form(
          key: widget.formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final field in widget.fields)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: field,
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving
              ? null
              : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              : const Text('Save'),
        ),
      ],
    );
  }
}

/// Opens a form dialog and transfers controller ownership to the dialog.
Future<void> showFormDialog(
  BuildContext context, {
  required String title,
  required GlobalKey<FormState> formKey,
  required List<Widget> fields,
  required List<TextEditingController> controllers,
  required Future<bool> Function() onSave,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return _ManagedFormDialog(
        title: title,
        formKey: formKey,
        fields: fields,
        controllers: controllers,
        onSave: onSave,
      );
    },
  );
}

/// Tap-to-pick form field for dates, times and other selectable values.
class PickerFormField<T> extends FormField<T> {
  PickerFormField({
    super.key,
    required String label,
    required T? initial,
    required String Function(T) display,
    required Future<T?> Function(BuildContext, T?) pick,
    required ValueChanged<T> onPicked,
    String? Function(T?)? validator,
  }) : super(
          initialValue: initial,
          validator: validator ?? (value) {
            return value == null ? 'Select $label' : null;
          },
          builder: (state) => InkWell(
            onTap: () async {
              final value = await pick(
                state.context,
                state.value,
              );

              if (value != null && state.mounted) {
                state.didChange(value);
                onPicked(value);
              }
            },
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: label,
                errorText: state.errorText,
                suffixIcon: const Icon(Icons.arrow_drop_down),
              ),
              child: Text(
                state.value == null
                    ? 'Tap to select'
                    : display(state.value as T),
              ),
            ),
          ),
        );
}
