import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'package:path/path.dart';
import 'package:projects/models/todo_model.dart';
import 'package:sqflite/sqflite.dart';

class DBHelper {
  static Database? _database;

  Future<Database?> get database async {
    if (_database != null) return _database!;
    Directory directory = await getApplicationDocumentsDirectory();
    String path = join(directory.path, 'myDatabase.db');
    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE Todo (id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT, description TEXT)',
        );
      },
    );
    return _database;
  }

  Future<int> insertTodo(TodoModel todoModel) async {
    Database? _db = await database;
    return _db!.insert('Todo', todoModel.toMap());
  }

  Future<List<TodoModel>> getTodo() async {
    Database? _db = await database;

    final result = await _db!.query('Todo');
    return result.map((e) => TodoModel.fromMap(e)).toList();
  }

  deleteData(int id) async {
    Database? _db = await database;

    await _db!.delete('Todo', whereArgs: [id], where: 'id=?');
  }

  updateTodo(TodoModel todoModel) async {
    Database? _db = await database;

    return await _db!.update(
      'Todo',
      todoModel.toMap(),
      where: 'id=?',
      whereArgs: [todoModel.id],
    );
  }
}
