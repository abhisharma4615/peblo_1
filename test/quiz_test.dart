import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:peblo_story/models/quiz_model.dart';

void main() {
  group('Quiz Engine JSON Parsing Tests', () {
    test('Successfully parses standard 4-option quiz JSON', () {
      const String jsonRaw = '''
      {
        "question": "What colour was Pip the Robot's lost gear?",
        "options": ["Red", "Green", "Blue", "Yellow"],
        "answer": "Blue"
      }
      ''';

      final Map<String, dynamic> parsed = jsonDecode(jsonRaw);
      final quiz = QuizModel.fromJson(parsed);

      expect(quiz.question, equals("What colour was Pip the Robot's lost gear?"));
      expect(quiz.options.length, equals(4));
      expect(quiz.options[0], equals("Red"));
      expect(quiz.options[2], equals("Blue"));
      expect(quiz.answer, equals("Blue"));
    });

    test('Successfully parses a 3-option quiz JSON (handles varying sizes)', () {
      const String jsonRaw = '''
      {
        "question": "Where did Pip lose his gear?",
        "options": ["Whispering Woods", "Shiny Mountain", "Copper River"],
        "answer": "Whispering Woods"
      }
      ''';

      final Map<String, dynamic> parsed = jsonDecode(jsonRaw);
      final quiz = QuizModel.fromJson(parsed);

      expect(quiz.question, equals("Where did Pip lose his gear?"));
      expect(quiz.options.length, equals(3));
      expect(quiz.options, containsAllInOrder(["Whispering Woods", "Shiny Mountain", "Copper River"]));
      expect(quiz.answer, equals("Whispering Woods"));
    });

    test('Successfully parses a 5-option quiz JSON (handles larger sizes)', () {
      const String jsonRaw = '''
      {
        "question": "Which of these is a robot friend of Pip?",
        "options": ["Spark", "Bolt", "Geary", "Chip", "Rusty"],
        "answer": "Chip"
      }
      ''';

      final Map<String, dynamic> parsed = jsonDecode(jsonRaw);
      final quiz = QuizModel.fromJson(parsed);

      expect(quiz.question, equals("Which of these is a robot friend of Pip?"));
      expect(quiz.options.length, equals(5));
      expect(quiz.answer, equals("Chip"));
    });

    test('Gracefully handles missing or empty options', () {
      const String jsonRaw = '''
      {
        "question": "Who is Pip?",
        "options": [],
        "answer": "A robot"
      }
      ''';

      final Map<String, dynamic> parsed = jsonDecode(jsonRaw);
      final quiz = QuizModel.fromJson(parsed);

      expect(quiz.question, equals("Who is Pip?"));
      expect(quiz.options, isEmpty);
      expect(quiz.answer, equals("A robot"));
    });
  });
}
