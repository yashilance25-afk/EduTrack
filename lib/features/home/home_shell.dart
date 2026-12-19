import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../assignments/assignments_screen.dart';
import '../api_lab/api_lab_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../modules/modules_screen.dart';
import '../notes/notes_screen.dart';
import '../planner/planner_screen.dart';

/// Custom bottom navigation wrapper used across the app.
class CustomBottomNavigation extends StatelessWidget {
  const CustomBottomNavigation({super.key, required this.index, required this.onChanged});
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => NavigationBar(
        selectedIndex: index,
        onDestinationSelected: onChanged,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'Modules'),
          NavigationDestination(icon: Icon(Icons.assignment_outlined), label: 'Tasks'),
          NavigationDestination(icon: Icon(Icons.event_outlined), label: 'Planner'),
          NavigationDestination(icon: Icon(Icons.note_alt_outlined), label: 'Notes'),
        ],
      );
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _i = 0;
  static const _titles = ['Dashboard', 'Modules', 'Assignments', 'Study Planner', 'Study Notes'];

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(onNavigate: (i) => setState(() => _i = i)),
      const ModulesScreen(),
      const AssignmentsScreen(),
      const PlannerScreen(),
      const NotesScreen(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_i]),
        actions: [
          IconButton(
            tooltip: 'API test lab',
            icon: const Icon(Icons.api),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ApiLabScreen())),
          ),
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      body: IndexedStack(index: _i, children: pages),
      bottomNavigationBar: CustomBottomNavigation(index: _i, onChanged: (v) => setState(() => _i = v)),
    );
  }
}
