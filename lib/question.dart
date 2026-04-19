import 'package:html_unescape/html_unescape.dart';

class Question {
  final String question;
  final String correctAnswer;
  final List<String> options;

  Question({
    required this.question,
    required this.correctAnswer,
    required this.options,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    final unescape = HtmlUnescape();

    List<String> allOptions = List<String>.from(json['incorrect_answers']);
    allOptions.add(json['correct_answer']);
    allOptions.shuffle(); // So correct answer isn't always first!

    return Question(
      question: unescape.convert(json['question']),
      correctAnswer: unescape.convert(json['correct_answer']),
      options: allOptions.map((o) => unescape.convert(o)).toList(),
    );
  }
}