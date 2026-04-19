import 'package:flutter/material.dart';
import 'question.dart';
import 'api_service.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  // === STATE VARIABLES ===
  List<Question> _questions = [];
  int _currentQuestionIndex = 0;
  int _score = 0;
  bool _answered = false;
  String? _selectedAnswer;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  // === FETCH DATA ===
  Future<void> _loadQuestions() async {
    try {
      final questions = await ApiService().fetchQuestions();
      setState(() {
        _questions = questions;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  // === HANDLE ANSWER TAP ===
  void _handleAnswer(String selected) {
    if (_answered) return;

    final correct = _questions[_currentQuestionIndex].correctAnswer;

    setState(() {
      _answered = true;
      _selectedAnswer = selected;
      if (selected == correct) _score++;
    });
  }

  // === NEXT QUESTION ===
  void _nextQuestion() {
    setState(() {
      _currentQuestionIndex++;
      _answered = false;
      _selectedAnswer = null;
    });
  }

  // === RESTART QUIZ ===
  void _restartQuiz() {
    setState(() {
      _isLoading = true;
      _currentQuestionIndex = 0;
      _score = 0;
      _answered = false;
      _selectedAnswer = null;
      _questions = [];
    });
    _loadQuestions();
  }

  // === BUTTON COLOR LOGIC ===
  Color _buttonColor(String option) {
    if (!_answered) return Colors.indigo.shade600;
    final correct = _questions[_currentQuestionIndex].correctAnswer;
    if (option == correct) return Colors.green.shade600;
    if (option == _selectedAnswer) return Colors.red.shade600;
    return Colors.grey.shade400;
  }

  @override
  Widget build(BuildContext context) {
    // Loading state
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Error state
    if (_errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.wifi_off, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text('Failed to load questions.'),
              TextButton(onPressed: _restartQuiz, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    // Results screen
    if (_currentQuestionIndex >= _questions.length) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🎉 Quiz Complete!',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Text('Score: $_score / ${_questions.length}',
                  style: const TextStyle(fontSize: 22)),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _restartQuiz,
                child: const Text('Play Again'),
              ),
            ],
          ),
        ),
      );
    }

    // Quiz screen
    final question = _questions[_currentQuestionIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('Question ${_currentQuestionIndex + 1} / ${_questions.length}'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Score indicator
            Text('Score: $_score',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 20),

            // Question card
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  question.question,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Answer buttons
            ...question.options.map((option) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _buttonColor(option),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  // KEY FIX: keeps green/red color even when button is disabled
                  disabledBackgroundColor: _buttonColor(option),
                  disabledForegroundColor: Colors.white,
                ),
                onPressed: _answered ? null : () => _handleAnswer(option),
                child: Text(option, style: const TextStyle(fontSize: 16)),
              ),
            )),

            const Spacer(),

            // Next button (only shown after answering)
            if (_answered)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: _nextQuestion,
                child: Text(
                  _currentQuestionIndex + 1 < _questions.length
                      ? 'Next Question →'
                      : 'See Results',
                ),
              ),
          ],
        ),
      ),
    );
  }
}