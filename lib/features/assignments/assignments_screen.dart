
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/validators.dart';
import '../../data/models/models.dart';
import '../../providers/collection_provider.dart';
import '../../widgets/common.dart';

class AssignmentsScreen extends StatefulWidget {
  const AssignmentsScreen({super.key});

  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen> {
  String _filter = 'All';

  static const priorities = ['Low', 'Medium', 'High'];

  Future<void> _form(BuildContext context, {Assignment? a}) async {
    final provider =
        context.read<CollectionProvider<Assignment>>();

    final modules =
        context.read<CollectionProvider<Module>>().items;

    final formKey = GlobalKey<FormState>();

    final titleController =
        TextEditingController(text: a?.title);

    final descriptionController =
        TextEditingController(text: a?.description);

    DateTime? dueDate = a?.dueDate;

    String priority = a?.priority ?? 'Medium';

    String moduleId = modules.any((m) => m.id == a?.moduleId)
        ? a!.moduleId
        : '';

    await showFormDialog(
      context,
      title: a == null ? 'Add assignment' : 'Edit assignment',
      formKey: formKey,

      // Controllers are owned and disposed by the dialog.
      controllers: [
        titleController,
        descriptionController,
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
          controller: descriptionController,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Description',
          ),
        ),

        DropdownButtonFormField<String>(
          initialValue: moduleId,
          decoration: const InputDecoration(
            labelText: 'Module',
          ),
          items: [
            const DropdownMenuItem(
              value: '',
              child: Text('None'),
            ),
            for (final module in modules)
              DropdownMenuItem(
                value: module.id,
                child: Text(module.code),
              ),
          ],
          onChanged: (value) {
            moduleId = value ?? '';
          },
        ),

        PickerFormField<DateTime>(
          label: 'Due date',
          initial: dueDate,
          display: (date) =>
              DateFormat('d MMM yyyy').format(date),
          pick: (context, currentDate) {
            return showDatePicker(
              context: context,
              initialDate: currentDate ?? DateTime.now(),
              firstDate: DateTime(2020),
              lastDate: DateTime(2100),
            );
          },
          onPicked: (date) {
            dueDate = date;
          },
        ),

        DropdownButtonFormField<String>(
          initialValue: priority,
          decoration: const InputDecoration(
            labelText: 'Priority',
          ),
          items: [
            for (final item in priorities)
              DropdownMenuItem(
                value: item,
                child: Text(item),
              ),
          ],
          onChanged: (value) {
            priority = value ?? 'Medium';
          },
        ),
      ],

      onSave: () {
        if (dueDate == null) return Future.value(false);

        final assignment = Assignment(
          id: a?.id ?? '',
          moduleId: moduleId,
          title: titleController.text.trim(),
          description: descriptionController.text.trim(),
          dueDate: dueDate!,
          priority: priority,
          status: a?.status ?? 'todo',
        );

        return provider.save(
          assignment,
          isNew: a == null,
        );
      },
    );

    // Do not dispose controllers here.
    // _ManagedFormDialog handles their lifecycle.
  }

  @override
  Widget build(BuildContext context) {
    final provider =
        context.watch<CollectionProvider<Assignment>>();

    final modules =
        context.watch<CollectionProvider<Module>>().items;

    final list = provider.items
        .where((assignment) {
          switch (_filter) {
            case 'Open':
              return !assignment.done;
            case 'Done':
              return assignment.done;
            default:
              return true;
          }
        })
        .toList()
      ..sort(
        (a, b) => a.dueDate.compareTo(b.dueDate),
      );

    final dateFormat = DateFormat('d MMM yyyy');

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _form(context),
        icon: const Icon(Icons.add),
        label: const Text('Assignment'),
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'All',
                  label: Text('All'),
                ),
                ButtonSegment(
                  value: 'Open',
                  label: Text('Open'),
                ),
                ButtonSegment(
                  value: 'Done',
                  label: Text('Done'),
                ),
              ],
              selected: {_filter},
              onSelectionChanged: (selection) {
                setState(() {
                  _filter = selection.first;
                });
              },
            ),
          ),

          Expanded(
            child: CollectionView<Assignment>(
              provider: provider,
              items: list,
              emptyText: 'No assignments to show.',
              itemBuilder: (context, assignment) {
                final moduleCode = modules
                    .where(
                      (module) =>
                          module.id == assignment.moduleId,
                    )
                    .map((module) => module.code)
                    .firstOrNull;

                return EntityCard(
                  title: assignment.title,

                  subtitle:
                      '${moduleCode ?? 'No module'}'
                      ' | Due ${dateFormat.format(assignment.dueDate)}'
                      ' | ${assignment.priority}',

                  leading: Checkbox(
                    value: assignment.done,
                    onChanged: (value) {
                      provider.save(
                        assignment.copyWith(
                          status: value == true ? 'done' : 'todo',
                        ),
                        isNew: false,
                      );
                    },
                  ),

                  onEdit: () {
                    _form(context, a: assignment);
                  },

                  onDelete: () async {
                    final confirmed = await confirmDelete(
                      context,
                      assignment.title,
                    );

                    if (!confirmed || !context.mounted) return;

                    final success =
                        await provider.remove(assignment.id);

                    if (!context.mounted) return;

                    snack(
                      context,
                      success
                          ? 'Assignment deleted'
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
