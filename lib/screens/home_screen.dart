import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:projects/database/db_helper.dart';
import 'package:projects/models/todo_model.dart';

import '../widgets/my_appbar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    DBHelper dbHelper = DBHelper();

    return Scaffold(
      appBar: AppBar(centerTitle: true, title: MyAppBar()),
      drawer: Drawer(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Center(
              child: Text(
                '',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(left: 24, right: 24),
          child: Column(
            children: [
              Center(
                child: Text(
                  'All Your Notes in One Place',
                  style: TextStyle(fontSize: 20),
                ),
              ),
              Divider(),
              SizedBox(height: 10),

              FutureBuilder<List<TodoModel>>(
                future: DBHelper().getTodo(),
                builder: (context, AsyncSnapshot snapshot) {
                  if (!snapshot.hasData ||
                      snapshot.data == null ||
                      snapshot.data!.isEmpty) {
                    return Text('No Notes Yet');
                  } else {
                    return Expanded(
                      child: ListView.builder(
                        itemCount: snapshot.data!.length,
                        itemBuilder: (context, index) {
                          final task = snapshot.data![index];
                          return Card(
                            child: ListTile(
                              minVerticalPadding: 15,

                              title: Text(task.title),

                              subtitle: Text(task.description.toString()),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.alarm),
                                  SizedBox(width: 10),

                                  InkWell(
                                    onTap: () {
                                      myShowModalBottomSheet(context, task);
                                    },
                                    child: Icon(Icons.edit),
                                  ),
                                  SizedBox(width: 10),

                                  InkWell(
                                    onTap: () {
                                      showDeleteDialog(context, task);
                                    },
                                    child: Icon(Icons.delete),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green.shade100,
        onPressed: () {
          myShowModalBottomSheet(context, null);
        },
        child: Icon(Icons.note_alt_outlined),
      ),
    );
  }

  //My Bottom Sheet And TextFields
  Future<dynamic> myShowModalBottomSheet(
    BuildContext context,
    TodoModel? task,
  ) {
    if (task != null) {
      titleController.text = task.title;
      descriptionController.text = task.description;
    } else {
      titleController.clear();
      descriptionController.clear();
    }

    return showModalBottomSheet(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(
                task != null ? 'Edit Your Task' : 'Add Your Task',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w400),
              ),

              TextFormField(
                controller: titleController,
                decoration: InputDecoration(hintText: 'Title'),
              ),
              TextFormField(
                controller: descriptionController,

                decoration: InputDecoration(hintText: 'Description'),
              ),
              SizedBox(height: 24),
              SizedBox(
                width: 200,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.black,
                    backgroundColor: Colors.green.shade100,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                    task == null ? _addTask() : _updateTask(task);
                  },
                  child: Text(task == null ? 'Done' : 'Update'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Delete confirmation dialog
  Future<dynamic> showDeleteDialog(BuildContext context, task) {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Do You Want to Delete Your Task'),
          actions: [
            TextButton(
              onPressed: () async {
                await DBHelper().deleteData(task.id);
                Navigator.pop(context);
                setState(() {});
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('Task Deleted')));
              },
              child: Text('Yes'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('No'),
            ),
          ],
        );
      },
    );
  }

  //Add Task
  Future<void> _addTask() async {
    await DBHelper().insertTodo(
      TodoModel(
        title: titleController.text,
        description: descriptionController.text,
      ),
    );
    Navigator.pop(context);
    setState(() {});
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Task Added')));
    titleController.clear();
    descriptionController.clear();
  }

  Future<void> _updateTask(TodoModel task) async {
    await DBHelper().updateTodo(
      TodoModel(
        id: task.id,
        title: titleController.text,
        description: descriptionController.text,
      ),
    );
    Navigator.pop(context);
    setState(() {});
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Task updated')));
    titleController.clear();
    descriptionController.clear();
  }
}
