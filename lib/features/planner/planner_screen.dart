
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/validators.dart';
import '../../data/models/models.dart';
import '../../providers/collection_provider.dart';
import '../../widgets/common.dart';

String _fmtTime(TimeOfDay time) {
  return '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';
}

TimeOfDay _parse(String value) {
  final parts = value.split(':');

  return TimeOfDay(
    hour: int.parse(parts[0]),
    minute: int.parse(parts[1]),
  );
}

class PlannerScreen extends StatelessWidget {
  const PlannerScreen({super.key});

  Future<void> _form(BuildContext context, {StudySession? s}) async {
    final provider =
        context.read<CollectionProvider<StudySession>>();

    final formKey = GlobalKey<FormState>();

    final titleController = TextEditingController(text: s?.title);
    final descriptionController =
        TextEditingController(text: s?.description);

    DateTime? sessionDate = s?.sessionDate;
    String? startTime = s?.startTime;
    String? endTime = s?.endTime;

    Future<String?> pickTime(
      BuildContext context,
      String? currentTime,
    ) async {
      final selected = await showTimePicker(
        context: context,
        initialTime: currentTime == null
            ? TimeOfDay.now()
            : _parse(currentTime),
      );

      return selected == null ? null : _fmtTime(selected);
    }

    await showFormDialog(
      context,
      title: s == null ? 'Add study session' : 'Edit study session',
      formKey: formKey,

      // Controllers are owned by the form dialog.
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

        PickerFormField<DateTime>(
          label: 'Date',
          initial: sessionDate,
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
            sessionDate = date;
          },
        ),

        PickerFormField<String>(
          label: 'Start time',
          initial: startTime,
          display: (value) => value,
          pick: pickTime,
          onPicked: (value) {
            startTime = value;
          },
        ),

        PickerFormField<String>(
          label: 'End time',
          initial: endTime,
          display: (value) => value,
          pick: pickTime,
          onPicked: (value) {
            endTime = value;
          },
          validator: (_) =>
              Validators.endAfterStart(startTime, endTime),
        ),
      ],

      onSave: () {
        if (sessionDate == null ||
            startTime == null ||
            endTime == null) {
          return Future.value(false);
        }

        final session = StudySession(
          id: s?.id ?? '',
          title: titleController.text.trim(),
          description: descriptionController.text.trim(),
          sessionDate: sessionDate!,
          startTime: startTime!,
          endTime: endTime!,
        );

        return provider.save(
          session,
          isNew: s == null,
        );
      },
    );

    // Do not dispose controllers here.
    // _ManagedFormDialog handles their lifecycle.
  }

  @override
  Widget build(BuildContext context) {
    final provider =
        context.watch<CollectionProvider<StudySession>>();

    final list = [...provider.items]
      ..sort((a, b) {
        final dateComparison =
            a.sessionDate.compareTo(b.sessionDate);

        return dateComparison != 0
            ? dateComparison
            : a.startTime.compareTo(b.startTime);
      });

    final dateFormat = DateFormat('EEE, d MMM yyyy');

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _form(context),
        icon: const Icon(Icons.add),
        label: const Text('Session'),
      ),

      body: CollectionView<StudySession>(
        provider: provider,
        items: list,
        emptyText: 'No study sessions scheduled.',
        itemBuilder: (context, session) {
          return EntityCard(
            title: session.title,
            subtitle:
                '${dateFormat.format(session.sessionDate)}  '
                '${session.startTime}-${session.endTime}',
            leading: const CircleAvatar(
              child: Icon(Icons.schedule),
            ),
            onEdit: () {
              _form(context, s: session);
            },
            onDelete: () async {
              final confirmed = await confirmDelete(
                context,
                session.title,
              );

              if (!confirmed || !context.mounted) return;

              final success =
                  await provider.remove(session.id);

              if (!context.mounted) return;

              snack(
                context,
                success
                    ? 'Session deleted'
                    : 'Delete failed',
              );
            },
          );
        },
      ),
    );
  }
}
