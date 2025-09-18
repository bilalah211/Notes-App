import 'package:flutter/material.dart';

import '../database/db_helper.dart';
import '../models/todo_model.dart';

class MyAppBar extends StatelessWidget {
  const MyAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<TodoModel>>(
      future: DBHelper().getTodo(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Notes',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
              ),
              SizedBox(width: 5),
              Text('(0)'),
            ],
          );
        } else {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Notes',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
              ),
              SizedBox(width: 5),
              Text('(${snapshot.data!.length.toString()})', style: TextStyle()),
            ],
          );
        }
      },
    );
  }
}
