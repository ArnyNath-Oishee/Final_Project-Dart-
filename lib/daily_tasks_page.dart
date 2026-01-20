import 'package:flutter/material.dart';

class DailyTasksPage extends StatefulWidget {
  const DailyTasksPage({super.key});

  @override
  State<DailyTasksPage> createState() => _DailyTasksPageState();
}

class _DailyTasksPageState extends State<DailyTasksPage> {
  DateTime selectedDate = DateTime.now();
  final TextEditingController controller = TextEditingController();
  final List<Map<String, dynamic>> tasks = [];
  final Color primaryColor = Colors.transparent;

  void addTask() {
    if (controller.text.isNotEmpty) {
      setState(() {
        tasks.add({'title': controller.text, 'done': false});
      });
      controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daily Tasks"),
        backgroundColor: primaryColor,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Color.fromARGB(255, 19, 103, 129),
        child: Icon(Icons.add),
        onPressed: () => showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text("Add Task"),
            content: TextField(
              controller: controller,
              decoration: InputDecoration(hintText: "Task"),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  addTask();
                  Navigator.pop(context);
                },
                child: Text("ADD"),
              ),
            ],
          ),
        ),
      ),
      body: Center(
        child: SizedBox(
          width: 400,
          height: 500,
          child: Card(
            color: primaryColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (date != null) {
                        setState(() => selectedDate = date);
                      }
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.calendar_today, color: Colors.white),
                        const SizedBox(width: 10),
                        Text(
                          "${selectedDate.day}-${selectedDate.month}-${selectedDate.year}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),

                  Expanded(
                    child: tasks.isEmpty
                        ? Center(
                            child: Text(
                              "No tasks added yet",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                          )
                        : ListView.builder(
                            itemCount: tasks.length,
                            itemBuilder: (context, index) {
                              final task = tasks[index];
                              return CheckboxListTile(
                                checkColor: primaryColor,
                                activeColor: Color.fromARGB(255, 19, 103, 129),
                                title: Text(
                                  task['title'],
                                  style: TextStyle(color: Colors.white),
                                ),
                                value: task['done'],
                                onChanged: (val) {
                                  setState(() {
                                    task['done'] = val!;
                                  });
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
