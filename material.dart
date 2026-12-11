import 'package:flutter/material.dart';

void main() => runApp(MaterialApp(debugShowCheckedModeBanner: false, theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true, scaffoldBackgroundColor: const Color(0xFFF3F6F5)), home: const TodoListScreen()));

class Todo {
  final String id, title;
  bool done;
  Todo(this.id, this.title, {this.done = false});
}

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});
  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  final List<Todo> _tasks = [];
  final _ctrl = TextEditingController();
  int _nextId = 0;

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  void _addTask() {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    setState(() => _tasks.add(Todo('t${_nextId++}', text)));
    _ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final remaining = _tasks.where((t) => !t.done).length;
    final completed = _tasks.length - remaining;
    final teal = Colors.teal.shade700;

    return Scaffold(
      appBar: AppBar(backgroundColor: teal, foregroundColor: Colors.white, title: Text('My Tasks ($remaining left)', style: const TextStyle(fontWeight: FontWeight.w600))),
      body: Column(children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          decoration: BoxDecoration(color: teal, borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24))),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Row(children: [
              Expanded(child: TextField(controller: _ctrl, onSubmitted: (_) => _addTask(), decoration: const InputDecoration(hintText: 'Add a new task...', border: InputBorder.none))),
              IconButton.filled(onPressed: _addTask, style: IconButton.styleFrom(backgroundColor: teal, foregroundColor: Colors.white), icon: const Icon(Icons.add)),
            ]),
          ),
        ),
        if (_tasks.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('$completed of ${_tasks.length} completed', style: TextStyle(color: Colors.teal.shade900, fontWeight: FontWeight.w600, fontSize: 12)),
                Text('Swipe left to delete', style: TextStyle(color: Colors.grey.shade600, fontSize: 11)),
              ]),
              const SizedBox(height: 6),
              ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: completed / _tasks.length, minHeight: 6, backgroundColor: Colors.teal.shade100, color: Colors.teal.shade600)),
            ]),
          ),
        Expanded(
          child: _tasks.isEmpty
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  CircleAvatar(radius: 34, backgroundColor: Colors.teal.shade50, child: Icon(Icons.checklist_rounded, size: 36, color: teal)),
                  const SizedBox(height: 12),
                  const Text('Nothing on your list', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text('Add a task above to start planning your day.', style: TextStyle(color: Colors.grey.shade600)),
                ]))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                  itemCount: _tasks.length,
                  itemBuilder: (_, i) {
                    final task = _tasks[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Dismissible(
                        key: ValueKey(task.id),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) => setState(() => _tasks.removeWhere((t) => t.id == task.id)),
                        background: Container(alignment: Alignment.centerRight, padding: const EdgeInsets.symmetric(horizontal: 20), decoration: BoxDecoration(color: Colors.red.shade500, borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.delete_sweep_rounded, color: Colors.white)),
                        child: Card(
                          color: Colors.white, elevation: 0.5, margin: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          child: CheckboxListTile(
                            value: task.done, activeColor: teal, checkboxShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)), controlAffinity: ListTileControlAffinity.leading,
                            onChanged: (v) => setState(() => task.done = v ?? false),
                            title: Text(task.title, style: TextStyle(fontWeight: FontWeight.w500, decoration: task.done ? TextDecoration.lineThrough : null, color: task.done ? Colors.grey.shade500 : Colors.grey.shade900)),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}
