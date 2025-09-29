import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AnswersPage extends StatefulWidget {
  final int questionId;
  final String questionText;

  const AnswersPage({super.key, required this.questionId, required this.questionText});

  @override
  State<AnswersPage> createState() => _AnswersPageState();
}

class _AnswersPageState extends State<AnswersPage> {
  bool loading = true;
  List<dynamic> answers = [];

  @override
  void initState() {
    super.initState();
    _loadAnswers();
  }

  Future<void> _loadAnswers() async {
    setState(() => loading = true);
    try {
      answers = await ApiService.getAnswersByQuestion(widget.questionId);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Impossible de charger les réponses")));
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Réponses : ${widget.questionText}"), backgroundColor: Colors.deepPurple),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: answers.length,
              itemBuilder: (context, index) {
                final a = answers[index];
                final bool correct = (a['is_correct'] == true);
                return Card(
                  child: ListTile(
                    title: Text(a['text']),
                    leading: CircleAvatar(backgroundColor: correct ? Colors.green : Colors.red, child: Icon(correct ? Icons.check : Icons.close, color: Colors.white)),
                  ),
                );
              }),
    );
  }
}
