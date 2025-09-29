import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'answers_page.dart';

class QuestionsPage extends StatefulWidget {
  final int themeId;
  final String themeTitle;

  const QuestionsPage({super.key, required this.themeId, required this.themeTitle});

  @override
  State<QuestionsPage> createState() => _QuestionsPageState();
}

class _QuestionsPageState extends State<QuestionsPage> {
  bool loading = true;
  List<dynamic> questions = [];

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    setState(() => loading = true);
    try {
      questions = await ApiService.getQuestionsByTheme(widget.themeId);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Impossible de charger les questions")));
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Questions de ${widget.themeTitle}"), backgroundColor: Colors.deepPurple),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: questions.length,
              itemBuilder: (context, index) {
                final q = questions[index];
                return Card(
                  child: ListTile(
                    title: Text(q['text']),
                    trailing: const Icon(Icons.arrow_forward),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AnswersPage(questionId: q['id'], questionText: q['text']),
                        ),
                      );
                    },
                  ),
                );
              }),
    );
  }
}
