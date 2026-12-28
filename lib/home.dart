import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_screen.dart';
import 'add_note.dart';
import 'view_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final supabase = Supabase.instance.client;

  List notesList = [];
  bool isLoading = false;

  fetchNotesFunction() async {
    setState(() => isLoading = true);

    try {
      final data = await supabase.from('notes').select();

      if (!mounted) return;

      setState(() => notesList = data);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  logoutFunction() async {
    await supabase.auth.signOut();

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    fetchNotesFunction();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Notes'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            onPressed: logoutFunction,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : notesList.isEmpty
          ? const Center(
        child: Text(
          'No Notes Added Yet!',
          style: TextStyle(fontSize: 18),
        ),
      )
          : ListView.builder(
        itemCount: notesList.length,
        itemBuilder: (context, index) {
          final note = notesList[index];

          return ListTile(
            title: Text(note['Title'] ?? ''),
            subtitle: Text(
              note['Description'] ?? '',
              maxLines: 1,
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 16,
            ),
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ViewScreen(
                    noteId: note['id'],
                    title: note['Title'] ?? '',
                    description: note['Description'] ?? '',
                  ),
                ),
              );

              if (mounted) fetchNotesFunction();
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddNoteScreen(),
            ),
          );

          if (mounted) fetchNotesFunction();
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}