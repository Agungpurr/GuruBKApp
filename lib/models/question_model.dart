class QuestionModel {
  final int id;
  final String type;
  final String code;
  final String question;

  QuestionModel({
    required this.id,
    required this.type,
    required this.code,
    required this.question,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
        id: json['id'],
        type: json['type'],
        code: json['code'],
        question: json['question']);
  }

  Map<String, dynamic> toJson() {
    return {'type': type, 'code': code, 'question': question};
  }
}
