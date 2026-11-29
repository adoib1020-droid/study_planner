import 'package:material_ui/material_ui.dart';

import 'database_helper.dart' as db;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await db.initDatabase();
  runApp(
    const MaterialApp(debugShowCheckedModeBanner: false, home: StudyPlanner()),
  );
}

class StudyPlanner extends StatefulWidget {
  const StudyPlanner({super.key});

  @override
  State<StudyPlanner> createState() => _StudyPlannerState();
}

class _StudyPlannerState extends State<StudyPlanner> {
  // LOGIC - Data
  List<Map<String, dynamic>> goals = [];

  @override
  void initState() {
    super.initState();
    loadGoals();
  }

  Future<void> loadGoals() async {
    final saved = await db.getGoals();
    setState(() => goals = saved);
  }

  // LOGIC - Statistics
  int get totalHours => goals.fold(0, (sum, g) => sum + (g['hours'] as int));
  int get completed => goals.where((g) => g['done']).length;
  int get remaining => goals.length - completed;

  // LOGIC - Functions
  Future<void> toggleGoal(int i, bool? value) async {
    final newValue = value ?? false;
    await db.updateGoal(goals[i]['id'], newValue);
    setState(() => goals[i]['done'] = newValue);
  }

  Future<void> deleteGoal(int i) async {
    await db.deleteGoal(goals[i]['id']);
    setState(() => goals.removeAt(i));
  }

  Future<void> addGoal() async {
    final newGoal = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddGoalScreen()),
    );
    if (newGoal != null) {
      final id = await db.insertGoal(newGoal);
      newGoal['id'] = id;
      setState(() => goals.add(newGoal));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // STATIC - AppBar
      appBar: AppBar(
        title: const Text('My Study Planner'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // STATIC - Summary Row
          Row(
            children: [
              SummaryCard('Total hours', totalHours),
              SummaryCard('Completed', completed),
              SummaryCard('Remaining', remaining),
            ],
          ),
          // CONNECTION - Goals List
          Expanded(
            child: goals.isEmpty
                ? const Center(child: Text('No goals yet. Tap + to add one!'))
                : ListView.builder(
                    itemCount: goals.length,
                    itemBuilder: (context, i) {
                      return CheckboxListTile(
                        value: goals[i]['done'],
                        title: Text(
                          goals[i]['subject'],
                          style: TextStyle(
                            decoration: goals[i]['done']
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        subtitle: Text('${goals[i]['hours']} hours'),
                        secondary: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => deleteGoal(i),
                        ),
                        onChanged: (v) => toggleGoal(i, v),
                      );
                    },
                  ),
          ),
        ],
      ),
      // CONNECTION - Open Second Screen
      floatingActionButton: FloatingActionButton(
        onPressed: addGoal,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// STATIC - Reusable Summary Card
class SummaryCard extends StatelessWidget {
  final String title;
  final int value;

  const SummaryCard(this.title, this.value, {super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(children: [Text('$value'), Text(title)]),
        ),
      ),
    );
  }
}

// PHASE 4 - Second Screen
class AddGoalScreen extends StatefulWidget {
  const AddGoalScreen({super.key});

  @override
  State<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends State<AddGoalScreen> {
  // LOGIC
  final subjectController = TextEditingController();
  final hoursController = TextEditingController();
  String error = '';

  void saveGoal() {
    final subject = subjectController.text.trim();
    final hours = int.tryParse(hoursController.text);

    if (subject.isEmpty || hours == null || hours <= 0) {
      setState(() => error = 'Enter a subject and hours greater than 0');
      return;
    }

    Navigator.pop(context, {'subject': subject, 'hours': hours, 'done': false});
  }

  @override
  void dispose() {
    subjectController.dispose();
    hoursController.dispose();
    super.dispose();
  }

  // STATIC
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Goal'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: subjectController,
              decoration: const InputDecoration(labelText: 'Subject'),
            ),
            TextField(
              controller: hoursController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Hours'),
            ),
            if (error.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(error, style: const TextStyle(color: Colors.red)),
              ),
            const SizedBox(height: 16),
            // CONNECTION
            ElevatedButton(onPressed: saveGoal, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}