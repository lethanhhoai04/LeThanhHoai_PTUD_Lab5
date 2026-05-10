import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:velocity_x/velocity_x.dart';
import 'package:http/http.dart' as http;

import 'config.dart';
import 'loginPage.dart';

class Dashboard extends StatefulWidget {
  final String token;

  const Dashboard({required this.token, Key? key}) : super(key: key);

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  final TextEditingController _todoTitle = TextEditingController();
  final TextEditingController _todoDesc = TextEditingController();
  List? items;
  bool _isLoading = true;

  // Header dùng chung cho mọi request cần auth
  Map<String, String> get _headers => {
        "Content-Type": "application/json",
        "Authorization": "Bearer ${widget.token}",
      };

  @override
  void initState() {
    super.initState();
    getTodoList();
  }

  // GET /api/todo/getUserTodoList — dùng Authorization header
  void getTodoList() async {
    setState(() => _isLoading = true);
    try {
      var response = await http.get(
        Uri.parse(getToDoList),
        headers: _headers,
      );
      print('getTodoList: ${response.statusCode} - ${response.body}');
      var jsonResponse = jsonDecode(response.body);
      if (jsonResponse['status'] == true) {
        setState(() {
          items = jsonResponse['data'];
        });
      }
    } catch (e) {
      print('getTodoList error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // POST /api/todo/createToDo — title + description trong body, token trong header
  void addTodo() async {
    if (_todoTitle.text.isNotEmpty && _todoDesc.text.isNotEmpty) {
      try {
        var response = await http.post(
          Uri.parse(addtodo),
          headers: _headers,
          body: jsonEncode({
            "title": _todoTitle.text.trim(),
            "description": _todoDesc.text.trim(),
          }),
        );
        print('addTodo: ${response.statusCode} - ${response.body}');
        var jsonResponse = jsonDecode(response.body);
        if (jsonResponse['status'] == true) {
          _todoTitle.clear();
          _todoDesc.clear();
          if (!mounted) return;
          Navigator.pop(context);
          getTodoList();
        } else {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(jsonResponse['message'] ?? 'Thêm thất bại')),
          );
        }
      } catch (e) {
        print('addTodo error: $e');
      }
    }
  }

  // DELETE /api/todo/deleteTodo/:id — id trong URL, token trong header
  void deleteItem(String id) async {
    try {
      var response = await http.delete(
        Uri.parse("$deleteTodo/$id"),
        headers: _headers,
      );
      print('deleteItem: ${response.statusCode} - ${response.body}');
      var jsonResponse = jsonDecode(response.body);
      if (jsonResponse['status'] == true) {
        getTodoList();
      }
    } catch (e) {
      print('deleteItem error: $e');
    }
  }

  void logout() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => SignInPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.lightBlueAccent,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.only(
              top: 60.0,
              left: 30.0,
              right: 30.0,
              bottom: 30.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CircleAvatar(
                      child: Icon(Icons.list, size: 30.0),
                      backgroundColor: Colors.white,
                      radius: 30.0,
                    ),
                    const SizedBox(height: 10.0),
                    const Text(
                      'ToDo with NodeJS + MongoDB',
                      style: TextStyle(
                        fontSize: 22.0,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      '${items == null ? 0 : items!.length} Task',
                      style: const TextStyle(fontSize: 18),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: logout,
                  icon: const Icon(Icons.logout, color: Colors.white, size: 28),
                  tooltip: 'Đăng xuất',
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : items == null || items!.isEmpty
                        ? const Center(child: Text('Chưa có công việc nào'))
                        : ListView.builder(
                            itemCount: items!.length,
                            itemBuilder: (context, int index) {
                              return Slidable(
                                key: ValueKey(items![index]['_id']),
                                endActionPane: ActionPane(
                                  motion: const ScrollMotion(),
                                  children: [
                                    SlidableAction(
                                      backgroundColor: const Color(0xFFFE4A49),
                                      foregroundColor: Colors.white,
                                      icon: Icons.delete,
                                      label: 'Xóa',
                                      onPressed: (BuildContext context) {
                                        deleteItem('${items![index]['_id']}');
                                      },
                                    ),
                                  ],
                                ),
                                child: Card(
                                  child: ListTile(
                                    leading: const Icon(Icons.task),
                                    title: Text('${items![index]['title']}'),
                                    subtitle: Text(
                                        '${items![index]['description'] ?? ''}'),
                                  ),
                                ),
                              );
                            },
                          ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _displayTextInputDialog(context),
        tooltip: 'Add-ToDo',
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _displayTextInputDialog(BuildContext context) async {
    _todoTitle.clear();
    _todoDesc.clear();
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Thêm công việc'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _todoTitle,
                decoration: const InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  hintText: "Tiêu đề",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(10.0)),
                  ),
                ),
              ).p4().px8(),
              TextField(
                controller: _todoDesc,
                decoration: const InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  hintText: "Mô tả",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(10.0)),
                  ),
                ),
              ).p4().px8(),
              ElevatedButton(
                onPressed: addTodo,
                child: const Text("Thêm"),
              ),
            ],
          ),
        );
      },
    );
  }
}
