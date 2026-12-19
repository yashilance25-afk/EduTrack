
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/validators.dart';
import '../../data/models/models.dart';
import '../../providers/collection_provider.dart';
import '../../widgets/common.dart';

/// Main offline-capable feature.
/// Reads and writes use Firestore local persistence.
class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  Future<void> _form(BuildContext context, {Note? n}) async {
    final provider = context.read<CollectionProvider<Note>>();

    final formKey = GlobalKey<FormState>();

    final titleController = TextEditingController(
      text: n?.title,
    );

    final contentController = TextEditingController(
      text: n?.content,
    );

    await showFormDialog(
      context,
      title: n == null ? 'New note' : 'Edit note',
      formKey: formKey,

      // The dialog owns and disposes these controllers.
      controllers: [
        titleController,
        contentController,
      ],

      fields: [
        TextFormField(
          controller: titleController,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Title',
          ),
          validator: (value) =>
              Validators.required(value, 'Title'),
        ),

        TextFormField(
          controller: contentController,
          maxLines: 6,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Content',
            alignLabelWithHint: true,
          ),
          validator: (value) =>
              Validators.required(value, 'Content'),
        ),
      ],

      onSave: () {
        final note = Note(
          id: n?.id ?? '',
          title: titleController.text.trim(),
          content: contentController.text.trim(),
        );

        return provider.save(
          note,
          isNew: n == null,
        );
      },
    );

    // Do not dispose controllers here.
    // _ManagedFormDialog handles their lifecycle.
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CollectionProvider<Note>>();

    final list = [...provider.items]
      ..sort(
        (a, b) => b.updatedAt.compareTo(a.updatedAt),
      );

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _form(context),
        icon: const Icon(Icons.add),
        label: const Text('Note'),
      ),

      body: CollectionView<Note>(
        provider: provider,
        items: list,
        emptyText: 'No notes yet. Tap + to write one.',
        itemBuilder: (context, note) {
          return EntityCard(
            title: note.title,
            subtitle: note.content,
            leading: const CircleAvatar(
              child: Icon(Icons.note_alt),
            ),

            onTap: () {
              _form(context, n: note);
            },

            onEdit: () {
              _form(context, n: note);
            },

            onDelete: () async {
              final confirmed = await confirmDelete(
                context,
                note.title,
              );

              if (!confirmed || !context.mounted) return;

              final success = await provider.remove(note.id);

              if (!context.mounted) return;

              snack(
                context,
                success ? 'Note deleted' : 'Delete failed',
              );
            },
          );
        },
      ),
    );
  }
}
