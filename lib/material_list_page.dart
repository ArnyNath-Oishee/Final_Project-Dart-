import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'course.dart';

class SubjectDetailScreen extends StatefulWidget {
  final Course course;
  const SubjectDetailScreen({super.key, required this.course});

  @override
  State<SubjectDetailScreen> createState() => _SubjectDetailScreenState();
}

class _SubjectDetailScreenState extends State<SubjectDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _controller = TextEditingController();
  final SupabaseClient supabase = Supabase.instance.client;

  late final Stream<List<Map<String, dynamic>>> _notesStream;

  @override
  void initState() {
    super.initState();
    _notesStream = supabase
        .from('notes')
        .stream(primaryKey: ['id'])
        .eq('course_id', widget.course.id!);
  }

  Future<void> _addNote() async {
    await supabase.from('notes').insert({
      'notes': _controller.text,
      'uuid': supabase.auth.currentUser!.id,
      'course_id': widget.course.id,
      'is_done': false,
    });

    _controller.clear();
  }

  Future<void> _updateNote(int id, String noteText) async {
    await supabase.from('notes').update({'notes': noteText}).eq('id', id);
    _controller.clear();
  }

  Future<void> _toggleDone(int id, bool value) async {
    await supabase.from('notes').update({'is_done': value}).eq('id', id);
  }

  Future<void> _deleteNote(int id) async {
    await supabase.from('notes').delete().eq('id', id);
  }

  void mySnackBar(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.course.name)),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _notesStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          final notes = snapshot.data!;
          if (notes.isEmpty) {
            return Center(child: Text("No notes found"));
          }

          final completed = notes.where((n) => n['is_done'] == true).length;
          final total = notes.length;
          final progress = completed / total;

          return Column(
            children: [
              Padding(
                padding: EdgeInsets.all(12),
                child: LinearProgressIndicator(value: progress),
              ),
              Text("$completed of $total completed"),
              Expanded(
                child: ListView.builder(
                  itemCount: notes.length,
                  itemBuilder: (context, index) {
                    return Card(
                      child: ListTile(
                        leading: Checkbox(
                          value: notes[index]['is_done'] ?? false,
                          onChanged: (value) async {
                            setState(() {
                              notes[index]['is_done'] = value!;
                            });

                            await _toggleDone(notes[index]['id'], value!);
                          },
                        ),

                        title: Text(
                          notes[index]['notes'],
                          style: TextStyle(
                            decoration: notes[index]['is_done'] == true
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () {
                                _controller.text = notes[index]['notes'];
                                showDialog(
                                  context: context,
                                  builder: (context) => SimpleDialog(
                                    title: Text("Update Note"),
                                    contentPadding: EdgeInsets.all(20),
                                    children: [
                                      Form(
                                        key: _formKey,
                                        child: TextFormField(
                                          controller: _controller,
                                          validator: (v) =>
                                              v!.isEmpty ? "Required" : null,
                                        ),
                                      ),
                                      const SizedBox(height: 20),
                                      ElevatedButton(
                                        onPressed: () async {
                                          if (_formKey.currentState!
                                              .validate()) {
                                            await _updateNote(
                                              notes[index]['id'],
                                              _controller.text,
                                            );
                                            mySnackBar("Updated successfully");
                                          }
                                        },
                                        child: const Text("Update"),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),

                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => SimpleDialog(
                                    title: const Text("Are you sure?"),
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context),
                                            child: const Text("Cancel"),
                                          ),
                                          TextButton(
                                            onPressed: () async {
                                              await _deleteNote(
                                                notes[index]['id'],
                                              );
                                              mySnackBar(
                                                "Deleted successfully",
                                              );
                                            },
                                            child: const Text("Delete"),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => SimpleDialog(
              title: const Text("Add Note"),
              contentPadding: const EdgeInsets.all(20),
              children: [
                Form(
                  key: _formKey,
                  child: TextFormField(
                    controller: _controller,
                    validator: (v) => v!.isEmpty ? "Required" : null,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      await _addNote();
                      mySnackBar("Note added");
                    }
                  },
                  child: const Text("Add"),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
