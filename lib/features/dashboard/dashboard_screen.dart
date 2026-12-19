import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../data/models/models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/collection_provider.dart';
import '../../widgets/common.dart';

class StudyProgressCard extends StatelessWidget {
  const StudyProgressCard({super.key, required this.done, required this.total});
  final int done, total;
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Assignment progress', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            LinearProgressIndicator(value: total == 0 ? 0 : done / total, minHeight: 8),
            const SizedBox(height: 8),
            Text(total == 0 ? 'No assignments yet' : '$done of $total completed'),
          ]),
        ),
      );
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onNavigate});
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final modules = context.watch<CollectionProvider<Module>>();
    final assignments = context.watch<CollectionProvider<Assignment>>();
    final sessions = context.watch<CollectionProvider<StudySession>>();
    final notes = context.watch<CollectionProvider<Note>>();
    final name = context.watch<AuthProvider>().displayName;
    final now = DateTime.now();
    final fmt = DateFormat('EEE, d MMM');

    final open = assignments.items.where((a) => !a.done).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    final upcomingSessions = sessions.items
        .where((s) => !s.sessionDate.isBefore(DateTime(now.year, now.month, now.day)))
        .toList()
      ..sort((a, b) => a.sessionDate.compareTo(b.sessionDate));

    Widget stat(String label, int n, IconData icon, int tab) => Expanded(
          child: Card(
            child: InkWell(
              onTap: () => onNavigate(tab),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Column(children: [
                  Icon(icon),
                  Text('$n', style: Theme.of(context).textTheme.headlineSmall),
                  Text(label, style: Theme.of(context).textTheme.bodySmall),
                ]),
              ),
            ),
          ),
        );

    return Column(children: [
      SyncStatusIndicator(
          pending: modules.hasPendingWrites || assignments.hasPendingWrites || sessions.hasPendingWrites || notes.hasPendingWrites,
          fromCache: modules.fromCache),
      Expanded(
        child: ListView(padding: const EdgeInsets.all(8), children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text('Welcome, $name', style: Theme.of(context).textTheme.titleLarge),
          ),
          Row(children: [
            stat('Modules', modules.items.length, Icons.menu_book, 1),
            stat('Open tasks', open.length, Icons.assignment, 2),
            stat('Notes', notes.items.length, Icons.note_alt, 4),
          ]),
          StudyProgressCard(
              done: assignments.items.where((a) => a.done).length, total: assignments.items.length),
          _section(context, 'Upcoming deadlines'),
          if (open.isEmpty) const ListTile(title: Text('No pending deadlines')),
          for (final a in open.take(3))
            EntityCard(
              title: a.title,
              subtitle: 'Due ${fmt.format(a.dueDate)} - ${a.priority}',
              leading: Icon(Icons.flag, color: a.dueDate.isBefore(now) ? Colors.red : null),
            ),
          _section(context, 'Upcoming study sessions'),
          if (upcomingSessions.isEmpty) const ListTile(title: Text('No upcoming sessions')),
          for (final s in upcomingSessions.take(3))
            EntityCard(
              title: s.title,
              subtitle: '${fmt.format(s.sessionDate)}, ${s.startTime}-${s.endTime}',
              leading: const Icon(Icons.schedule),
            ),
        ]),
      ),
    ]);
  }

  Widget _section(BuildContext c, String t) => Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 4),
      child: Text(t, style: Theme.of(c).textTheme.titleMedium));
}
