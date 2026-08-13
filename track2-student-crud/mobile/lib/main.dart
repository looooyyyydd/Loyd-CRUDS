import 'package:flutter/material.dart';
import 'api_service.dart';
import 'student.dart';

void main() => runApp(const Track2App());

class Track2App extends StatelessWidget {
  const Track2App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Track 2 Student CRUD',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: LoginPage(api: ApiService()),
    );
  }
}

class LoginPage extends StatefulWidget {
  final ApiService api;
  const LoginPage({super.key, required this.api});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final username = TextEditingController(text: 'admin');
  final password = TextEditingController(text: 'admin123');
  bool loading = false;
  String? error;

  Future<void> login() async {
    setState(() { loading = true; error = null; });
    try {
      await widget.api.login(username.text.trim(), password.text);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => StudentPage(api: widget.api)));
    } catch (e) {
      setState(() => error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Track 2 Student CRUD', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                TextField(controller: username, decoration: const InputDecoration(labelText: 'Username', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder())),
                if (error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(error!, style: const TextStyle(color: Colors.red))),
                const SizedBox(height: 16),
                FilledButton(onPressed: loading ? null : login, child: Text(loading ? 'Logging in...' : 'Login')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class StudentPage extends StatefulWidget {
  final ApiService api;
  const StudentPage({super.key, required this.api});

  @override
  State<StudentPage> createState() => _StudentPageState();
}

class _StudentPageState extends State<StudentPage> {
  List<Student> students = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    setState(() => loading = true);
    try {
      students = await widget.api.listStudents();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> edit([Student? student]) async {
    final result = await showDialog<Student>(context: context, builder: (_) => StudentDialog(student: student));
    if (result == null) return;
    try {
      if (student?.id == null) await widget.api.createStudent(result);
      else await widget.api.updateStudent(student!.id!, result);
      await refresh();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> remove(Student student) async {
    if (student.id == null) return;
    await widget.api.deleteStudent(student.id!);
    await refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Students')),
      floatingActionButton: FloatingActionButton(onPressed: () => edit(), child: const Icon(Icons.add)),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: refresh,
              child: ListView.builder(
                itemCount: students.length,
                itemBuilder: (_, index) {
                  final student = students[index];
                  return ListTile(
                    title: Text(student.fullName),
                    subtitle: Text('${student.studentNumber} • ${student.course} Year ${student.yearLevel}'),
                    onTap: () => edit(student),
                    trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => remove(student)),
                  );
                },
              ),
            ),
    );
  }
}

class StudentDialog extends StatefulWidget {
  final Student? student;
  const StudentDialog({super.key, this.student});

  @override
  State<StudentDialog> createState() => _StudentDialogState();
}

class _StudentDialogState extends State<StudentDialog> {
  late final studentNumber = TextEditingController(text: widget.student?.studentNumber ?? '');
  late final firstName = TextEditingController(text: widget.student?.firstName ?? '');
  late final middleName = TextEditingController(text: widget.student?.middleName ?? '');
  late final lastName = TextEditingController(text: widget.student?.lastName ?? '');
  late final email = TextEditingController(text: widget.student?.email ?? '');
  late final course = TextEditingController(text: widget.student?.course ?? 'BSCS');
  late int yearLevel = widget.student?.yearLevel ?? 1;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.student == null ? 'Add Student' : 'Edit Student'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: studentNumber, decoration: const InputDecoration(labelText: 'Student Number')),
            TextField(controller: firstName, decoration: const InputDecoration(labelText: 'First Name')),
            TextField(controller: middleName, decoration: const InputDecoration(labelText: 'Middle Name')),
            TextField(controller: lastName, decoration: const InputDecoration(labelText: 'Last Name')),
            TextField(controller: email, decoration: const InputDecoration(labelText: 'Email')),
            TextField(controller: course, decoration: const InputDecoration(labelText: 'Course')),
            DropdownButtonFormField<int>(
              value: yearLevel,
              decoration: const InputDecoration(labelText: 'Year Level'),
              items: [1, 2, 3, 4, 5, 6].map((year) => DropdownMenuItem(value: year, child: Text('$year'))).toList(),
              onChanged: (value) => setState(() => yearLevel = value ?? 1),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            Student(
              id: widget.student?.id,
              studentNumber: studentNumber.text.trim(),
              firstName: firstName.text.trim(),
              middleName: middleName.text.trim(),
              lastName: lastName.text.trim(),
              email: email.text.trim(),
              course: course.text.trim(),
              yearLevel: yearLevel,
            ),
          ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
