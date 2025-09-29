import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'themes_page.dart';

class PhasesPage extends StatefulWidget {
  const PhasesPage({super.key});

  @override
  State<PhasesPage> createState() => _PhasesPageState();
}

class _PhasesPageState extends State<PhasesPage> with SingleTickerProviderStateMixin {
  bool loading = true;
  List<dynamic> phases = [];
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _loadPhases();
  }

  Future<void> _loadPhases() async {
    setState(() => loading = true);
    try {
      phases = await ApiService.getPhases();
      _controller.forward();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Impossible de charger les phases")));
    } finally {
      setState(() => loading = false);
    }
  }

  // ==================== FORMULAIRE CREATE / UPDATE ====================
  Future<void> _showPhaseForm({Map<String, dynamic>? phase}) async {
    final titleController = TextEditingController(text: phase?['title'] ?? '');
    final descController = TextEditingController(text: phase?['description'] ?? '');
    final isEditing = phase != null;

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isEditing ? "Modifier Phase" : "Nouvelle Phase"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: titleController, decoration: const InputDecoration(labelText: "Titre")),
              const SizedBox(height: 8),
              TextField(controller: descController, decoration: const InputDecoration(labelText: "Description")),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Annuler")
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
            onPressed: () async {
              final data = {
                'title': titleController.text.trim(),
                'description': descController.text.trim(),
              };
              try {
                if (isEditing) {
                  await ApiService.updatePhase(phase!['id'], data);
                } else {
                  await ApiService.createPhase(data);
                }
                Navigator.pop(context);
                _loadPhases();
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Erreur lors de l'enregistrement"))
                );
              }
            },
            child: Text(isEditing ? "Modifier" : "Créer"),
          ),
        ],
      ),
    );
  }

  // ==================== SUPPRESSION ====================
  Future<void> _deletePhase(int id) async {
    try {
      await ApiService.deletePhase(id);
      _loadPhases();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Erreur lors de la suppression"))
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Phases"),
        backgroundColor: Colors.deepPurple,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : FadeTransition(
              opacity: _animation,
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: phases.length,
                itemBuilder: (context, index) {
                  final phase = phases[index];
                  return Card(
                    child: ListTile(
                      title: Text(phase['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(phase['description'] ?? ''),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => _showPhaseForm(phase: phase),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deletePhase(phase['id']),
                          ),
                          const Icon(Icons.arrow_forward),
                        ],
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ThemesPage(
                              phaseId: phase['id'],
                              phaseTitle: phase['title'],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showPhaseForm(),
        child: const Icon(Icons.add),
        backgroundColor: Colors.deepPurple,
        tooltip: "Ajouter Phase",
      ),
    );
  }
}
