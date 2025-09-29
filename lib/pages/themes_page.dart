import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'questions_page.dart';

class ThemesPage extends StatefulWidget {
  final int phaseId;
  final String phaseTitle;

  const ThemesPage({super.key, required this.phaseId, required this.phaseTitle});

  @override
  State<ThemesPage> createState() => _ThemesPageState();
}

class _ThemesPageState extends State<ThemesPage> with SingleTickerProviderStateMixin {
  bool loading = true;
  List<dynamic> themes = [];
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _loadThemes();
  }

  Future<void> _loadThemes() async {
    setState(() => loading = true);
    try {
      themes = await ApiService.getThemesByPhase(widget.phaseId);
      _controller.forward();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Impossible de charger les thèmes")));
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> _addOrEditTheme({Map<String, dynamic>? theme}) async {
    final titleController = TextEditingController(text: theme?['title'] ?? '');
    final descController = TextEditingController(text: theme?['description'] ?? '');
    final isEdit = theme != null;

    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isEdit ? "Modifier le thème" : "Ajouter un thème"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(labelText: "Titre")),
            TextField(controller: descController, decoration: const InputDecoration(labelText: "Description")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Annuler")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text("Valider")),
        ],
      ),
    );

    if (result == true) {
      try {
        if (isEdit) {
          await ApiService.updateTheme(theme!['id'], {
            'title': titleController.text,
            'description': descController.text,
            'phase_id': widget.phaseId
          });
        } else {
          await ApiService.createTheme({
            'title': titleController.text,
            'description': descController.text,
            'phase_id': widget.phaseId
          });
        }
        _loadThemes();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Erreur: $e")));
      }
    }
  }

  Future<void> _deleteTheme(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Supprimer le thème ?"),
        content: const Text("Cette action est irréversible."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Annuler")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text("Supprimer")),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await ApiService.deleteTheme(id);
        _loadThemes();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Erreur: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Thèmes de ${widget.phaseTitle}"),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _addOrEditTheme(),
            tooltip: "Ajouter un thème",
          )
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : FadeTransition(
              opacity: _animation,
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: themes.length,
                itemBuilder: (context, index) {
                  final theme = themes[index];
                  return Card(
                    child: ListTile(
                      title: Text(theme['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(theme['description'] ?? ''),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => _addOrEditTheme(theme: theme),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteTheme(theme['id']),
                          ),
                          const Icon(Icons.arrow_forward),
                        ],
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => QuestionsPage(themeId: theme['id'], themeTitle: theme['title']),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
    );
  }
}
