import 'package:flutter/material.dart';
import 'add_task_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: HomeScreen());
  }
}

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> tasks = [];

  String searchText = "";
  String selectedStatus = "All";

  // ✅ LOAD DATA
  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  void loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString("tasks");

    if (data != null) {
      setState(() {
        tasks = List<Map<String, dynamic>>.from(json.decode(data));
      });
    }
  }

  // ✅ SAVE DATA
  void saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("tasks", json.encode(tasks));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Task Manager")),

      body: Column(
        children: [
          // 🔍 SEARCH
          Padding(
            padding: EdgeInsets.all(10),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search tasks...",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                setState(() {
                  searchText = value.toLowerCase();
                });
              },
            ),
          ),

          // 🔽 FILTER
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: DropdownButton<String>(
              value: selectedStatus,
              isExpanded: true,
              items: [
                "All",
                "To-Do",
                "In Progress",
                "Done",
              ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (value) {
                setState(() {
                  selectedStatus = value!;
                });
              },
            ),
          ),

          // 📋 TASK LIST
          Expanded(
            child: tasks.isEmpty
                ? Center(child: Text("No Tasks Yet"))
                : ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];

                      // 🔍 SEARCH FILTER
                      if (searchText.isNotEmpty &&
                          !task["title"].toLowerCase().contains(searchText)) {
                        return SizedBox();
                      }

                      // 🔽 STATUS FILTER
                      if (selectedStatus != "All" &&
                          task["status"] != selectedStatus) {
                        return SizedBox();
                      }

                      // 🚫 BLOCKED LOGIC
                      bool isBlocked = false;

                      if (task["blockedBy"] != null) {
                        final blockedTask = tasks.firstWhere(
                          (t) => t["title"] == task["blockedBy"],
                          orElse: () => {},
                        );

                        if (blockedTask.isNotEmpty &&
                            blockedTask["status"] != "Done") {
                          isBlocked = true;
                        }
                      }

                      return Opacity(
                        opacity: isBlocked ? 0.4 : 1.0,
                        child: Card(
                          margin: EdgeInsets.all(10),
                          child: ListTile(
                            // ✏ EDIT
                            onTap: () async {
                              final updatedTask = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AddTaskScreen(
                                    tasks: tasks,
                                    existingTask: task,
                                  ),
                                ),
                              );

                              if (updatedTask != null) {
                                setState(() {
                                  tasks[index] = updatedTask;
                                  saveTasks();
                                });
                              }
                            },

                            title: Text(task["title"]),

                            subtitle: Text(
                              "${task["description"]}\nDue: ${task["dueDate"] != null ? task["dueDate"].toString().split(' ')[0] : "No Date"}",
                            ),

                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(task["status"]),
                                IconButton(
                                  icon: Icon(Icons.delete, color: Colors.red),
                                  onPressed: () {
                                    setState(() {
                                      tasks.removeAt(index);
                                      saveTasks();
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),

      // ➕ ADD TASK
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final newTask = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddTaskScreen(tasks: tasks),
            ),
          );

          if (newTask != null) {
            setState(() {
              tasks.add(newTask);
              saveTasks();
            });
          }
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
