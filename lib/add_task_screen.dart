import 'package:flutter/material.dart';

class AddTaskScreen extends StatefulWidget {
  final List<Map<String, dynamic>> tasks;
  final Map<String, dynamic>? existingTask;

  AddTaskScreen({required this.tasks, this.existingTask});

  @override
  _AddTaskScreenState createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  String status = "To-Do";
  DateTime? selectedDate;
  String? blockedBy;

  @override
  void initState() {
    super.initState();

    if (widget.existingTask != null) {
      titleController.text = widget.existingTask!["title"];
      descriptionController.text = widget.existingTask!["description"];
      status = widget.existingTask!["status"];
      blockedBy = widget.existingTask!["blockedBy"];

      if (widget.existingTask!["dueDate"] != null) {
        selectedDate = DateTime.parse(widget.existingTask!["dueDate"]);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add Task")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // TITLE
            TextField(
              controller: titleController,
              decoration: InputDecoration(labelText: "Title"),
            ),

            // DESCRIPTION
            TextField(
              controller: descriptionController,
              decoration: InputDecoration(labelText: "Description"),
            ),

            SizedBox(height: 10),

            // STATUS
            DropdownButton<String>(
              value: status,
              isExpanded: true,
              items: [
                "To-Do",
                "In Progress",
                "Done",
              ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (value) {
                setState(() {
                  status = value!;
                });
              },
            ),

            SizedBox(height: 10),

            // BLOCKED BY
            DropdownButton<String>(
              hint: Text("Blocked By (Optional)"),
              value: widget.tasks.any((t) => t["title"] == blockedBy)
                  ? blockedBy
                  : null,
              isExpanded: true,
              items: widget.tasks
                  .map(
                    (task) => DropdownMenuItem<String>(
                      value: task["title"],
                      child: Text(task["title"]),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  blockedBy = value;
                });
              },
            ),

            SizedBox(height: 10),

            // DATE
            ElevatedButton(
              onPressed: () async {
                DateTime? pickedDate = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );

                if (pickedDate != null) {
                  setState(() {
                    selectedDate = pickedDate;
                  });
                }
              },
              child: Text(
                selectedDate == null
                    ? "Pick Due Date"
                    : "Due: ${selectedDate!.toLocal().toString().split(' ')[0]}",
              ),
            ),

            SizedBox(height: 20),

            // SAVE
            ElevatedButton(
              onPressed: () async {
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) =>
                      Center(child: CircularProgressIndicator()),
                );
                await Future.delayed(Duration(seconds: 2));

                final task = {
                  "title": titleController.text,
                  "description": descriptionController.text,
                  "status": status,
                  "dueDate": selectedDate?.toString(),
                  "blockedBy": blockedBy,
                };

                Navigator.pop(context, task);
              },
              child: Text("Save Task"),
            ),
          ],
        ),
      ),
    );
  }
}
