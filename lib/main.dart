import 'package:flutter/material.dart';
import 'database_helper.dart';

final dbHelper = DatabaseHelper();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dbHelper.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SQFlite Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List<Map<String, dynamic>> rows = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SQFlite Demo'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                ElevatedButton(onPressed: _insert, child: const Text('Insert')),
                ElevatedButton(onPressed: _query, child: const Text('Query')),
                ElevatedButton(onPressed: _update, child: const Text('Update')),
                ElevatedButton(onPressed: _delete, child: const Text('Delete')),
                ElevatedButton(onPressed: _deleteAll, child: const Text('Delete All')),
                ElevatedButton(onPressed: _queryByIdSample, child: const Text('Query ID 1')),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(width: 1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: rows.isEmpty
                    ? const Center(child: Text('No rows yet. Press Insert then Query.'))
                    : ListView.builder(
                        itemCount: rows.length,
                        itemBuilder: (context, index) {
                          final r = rows[index];
                          return ListTile(
                            title: Text(r[DatabaseHelper.columnName].toString()),
                            subtitle: Text('Age: ${r[DatabaseHelper.columnAge]}  ID: ${r[DatabaseHelper.columnId]}'),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _insert() async {
    Map<String, dynamic> row = {
      DatabaseHelper.columnName: 'Bob',
      DatabaseHelper.columnAge: 23
    };
    final id = await dbHelper.insert(row);
    debugPrint('Inserted row id: $id');
    _query(); // fixed: no await
  }

  void _query() async {
    final allRows = await dbHelper.queryAllRows();
    debugPrint('Query all rows: $allRows');
    setState(() {
      rows = allRows;
    });
  }

  void _update() async {
    if (rows.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No rows to update')),
      );
      return;
    }
    final id = rows.first[DatabaseHelper.columnId] as int;
    Map<String, dynamic> row = {
      DatabaseHelper.columnId: id,
      DatabaseHelper.columnName: 'Mary',
      DatabaseHelper.columnAge: 32
    };
    final rowsAffected = await dbHelper.update(row);
    debugPrint('Updated $rowsAffected row(s)');
    _query(); // fixed: no await
  }

  void _delete() async {
    final count = await dbHelper.queryRowCount();
    if (count == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No rows to delete')),
      );
      return;
    }
    final id = count; // delete last row
    final rowsDeleted = await dbHelper.delete(id);
    debugPrint('Deleted $rowsDeleted row(s): row $id');
    _query(); // fixed: no await
  }

  void _deleteAll() async {
    final deleted = await dbHelper.deleteAll();
    debugPrint('Deleted all rows: $deleted');
    _query(); // fixed: no await
  }

  void _queryByIdSample() async {
    final r = await dbHelper.queryRowById(1);
    debugPrint('Query id 1: $r');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Query ID 1'),
        content: Text(r == null ? 'No row with id 1' : r.toString()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          )
        ],
      ),
    );
  }
}
