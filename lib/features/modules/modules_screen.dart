
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/validators.dart';
import '../../data/models/models.dart';
import '../../providers/collection_provider.dart';
import '../../widgets/common.dart';

class ModulesScreen extends StatefulWidget {
  const ModulesScreen({super.key});

  @override
  State<ModulesScreen> createState() => _ModulesScreenState();
}

class _ModulesScreenState extends State<ModulesScreen> {
  String _q = '';

  Future<void> _form(BuildContext context, {Module? m}) async {
    final provider = context.read<CollectionProvider<Module>>();

    final formKey = GlobalKey<FormState>();

    final codeController = TextEditingController(text: m?.code);
    final nameController = TextEditingController(text: m?.name);
    final descriptionController =
        TextEditingController(text: m?.description);

    await showFormDialog(
      context,
      title: m == null ? 'Add module' : 'Edit module',
      formKey: formKey,

      // The dialog now owns these controllers.
      controllers: [
        codeController,
        nameController,
        descriptionController,
      ],

      fields: [
        TextFormField(
          controller: codeController,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            labelText: 'Module code',
          ),
          validator: (value) =>
              Validators.required(value, 'Module code'),
        ),
        TextFormField(
          controller: nameController,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Module name',
          ),
          validator: (value) =>
              Validators.required(value, 'Module name'),
        ),
        TextFormField(
          controller: descriptionController,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Description',
          ),
        ),
      ],

      onSave: () {
        final module = Module(
          id: m?.id ?? '',
          code: codeController.text.trim(),
          name: nameController.text.trim(),
          description: descriptionController.text.trim(),
        );

        return provider.save(
          module,
          isNew: m == null,
        );
      },
    );

    // Do not dispose controllers here.
    // _ManagedFormDialog owns and disposes them.
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CollectionProvider<Module>>();

    final list = provider.items
        .where(
          (module) =>
              '${module.code} ${module.name}'
                  .toLowerCase()
                  .contains(_q.toLowerCase()),
        )
        .toList()
      ..sort((a, b) => a.code.compareTo(b.code));

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _form(context),
        icon: const Icon(Icons.add),
        label: const Text('Module'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search modules',
              ),
              onChanged: (value) {
                setState(() {
                  _q = value;
                });
              },
            ),
          ),
          Expanded(
            child: CollectionView<Module>(
              provider: provider,
              items: list,
              emptyText: 'No modules yet. Tap + to add one.',
              itemBuilder: (context, module) {
                return EntityCard(
                  title: '${module.code} - ${module.name}',
                  subtitle: module.description,
                  leading: const CircleAvatar(
                    child: Icon(Icons.menu_book),
                  ),
                  onEdit: () => _form(context, m: module),
                  onDelete: () async {
                    final confirmed =
                        await confirmDelete(context, module.name);

                    if (!confirmed || !context.mounted) return;

                    final success = await provider.remove(module.id);

                    if (!context.mounted) return;

                    snack(
                      context,
                      success
                          ? 'Module deleted'
                          : 'Delete failed',
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
