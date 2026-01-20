import 'package:exam_preparation_checklist/material_list_page.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:exam_preparation_checklist/course.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:exam_preparation_checklist/daily_tasks_page.dart';

class HomeScreen extends StatefulWidget {
  final String username;

  const HomeScreen({super.key, required this.username});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SupabaseClient supabase = Supabase.instance.client;
  final TextEditingController controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  late final Stream<List<Map<String, dynamic>>> _coursesStream;

  @override
  void initState() {
    super.initState();
    _coursesStream = supabase
        .from('courses')
        .stream(primaryKey: ['id'])
        .eq('uuid', supabase.auth.currentUser!.id);
  }

  Future<void> _addCourse(String courseName) async {
    await supabase.from('courses').insert({
      'course': courseName,
      'uuid': supabase.auth.currentUser!.id,
    });
  }

  void logout() {
    Navigator.pop(context);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Logged out")));
  }

  void mySnackBar(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Exam Preparation Checker',
          style: GoogleFonts.concertOne(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            color: const Color.fromARGB(255, 19, 103, 129),
          ),
        ),
        actions: [IconButton(icon: Icon(Icons.logout), onPressed: logout)],
      ),

      drawer: Drawer(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  DrawerHeader(
                    decoration: const BoxDecoration(color: Colors.transparent),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircleAvatar(
                          radius: 32,
                          backgroundColor: Colors.white,
                          child: Icon(
                            Icons.person,
                            size: 40,
                            color: Colors.indigo,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          widget.username,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.home, color: Colors.white),
                    title: Text('Home', style: TextStyle(color: Colors.white)),
                    onTap: () => Navigator.pop(context),
                  ),
                  ListTile(
                    leading: Icon(Icons.checklist, color: Colors.white),
                    title: Text(
                      'Daily Tasks',
                      style: TextStyle(color: Colors.white),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DailyTasksPage(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            Divider(color: Colors.white54),
            ListTile(
              leading: Icon(Icons.logout, color: Colors.white),
              title: Text('Logout', style: TextStyle(color: Colors.white)),
              onTap: logout,
            ),
            SizedBox(height: 10),
          ],
        ),
      ),

      body: Column(
        children: [
          SizedBox(height: 20),
          Text(
            "My Courses",
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 30),

          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _coursesStream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Center(child: CircularProgressIndicator());
                }

                final courses = snapshot.data!;
                if (courses.isEmpty) {
                  return Center(child: Text("No courses found"));
                }

                return GridView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: courses.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 3 / 2,
                  ),
                  itemBuilder: (context, index) {
                    final course = courses[index];
                    final courseId = course['id'];

                    return StreamBuilder<List<Map<String, dynamic>>>(
                      stream: supabase
                          .from('notes')
                          .stream(primaryKey: ['id'])
                          .eq('course_id', courseId),
                      builder: (context, noteSnapshot) {
                        final notes = noteSnapshot.data ?? [];
                        final completed = notes
                            .where((n) => n['is_done'] == true)
                            .length;
                        final total = notes.length;
                        final progress = total == 0 ? 0.0 : completed / total;

                        return GestureDetector(
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => SubjectDetailScreen(
                                  course: Course(
                                    id: courseId,
                                    name: course['course'],
                                    notes: [],
                                  ),
                                ),
                              ),
                            );
                          },
                          child: Card(
                            color: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(12),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    course['course'],
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 25,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.all(8),
                                    child: LinearProgressIndicator(
                                      value: progress,
                                      backgroundColor: Colors.white30,
                                      valueColor: AlwaysStoppedAnimation(
                                        Colors.grey,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${(progress * 100).toInt()}% Complete',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color.fromARGB(255, 19, 103, 129),
        child: const Icon(Icons.add),
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text("Add Course"),
              content: TextFormField(
                controller: controller,
                key: _formKey,
                decoration: const InputDecoration(hintText: "Course name"),
              ),
              actions: [
                TextButton(
                  onPressed: () async {
                    if (controller.text.isNotEmpty) {
                      await _addCourse(controller.text);
                      mySnackBar("Course Added");
                      controller.clear();
                      Navigator.pop(context);
                    }
                  },
                  child: const Text("ADD"),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
