/// Immutable model representing the educational quiz question card.
class QuizModel {
  final String question;
  final List<String> options;
  final String answer;

  const QuizModel({
    required this.question,
    required this.options,
    required this.answer,
  });

  int get correctAnswerIndex => options.indexOf(answer);

  /// Factory constructor to parse question data from JSON payload arrays.
  factory QuizModel.fromJson(Map<String, dynamic> json) {
    final options = List<String>.from(json['options'] as List);
    final answer = json['answer'] as String;

    if (!options.contains(answer)) {
      throw FormatException(
        'Quiz answer must match one of the options: $answer',
      );
    }

    return QuizModel(
      question: json['question'] as String,
      options: options,
      answer: answer,
    );
  }

  bool isCorrectOption(int index) {
    if (index < 0 || index >= options.length) {
      return false;
    }
    return options[index] == answer;
  }

  /// Serialization output.
  Map<String, dynamic> toJson() {
    return {'question': question, 'options': options, 'answer': answer};
  }
}
