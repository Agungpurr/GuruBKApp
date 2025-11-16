class MBTIModel {
  final int id;
  final String code;
  final String name;
  final String description;
  final String advice;
  final List<String> careers;
  final List<String> majors;

  MBTIModel({
    required this.id,
    required this.code,
    required this.name,
    required this.description,
    required this.advice,
    required this.careers,
    required this.majors,
  });

  factory MBTIModel.fromJson(Map<String, dynamic> json) {
    return MBTIModel(
      id: json['id'],
      code: json['code'],
      name: json['name'],
      description: json['description'],
      advice: json['advice'],
      careers: (json['careers'] as String).contains('[')
          ? List<String>.from((json['careers'] as String)
              .replaceAll('[', '')
              .replaceAll(']', '')
              .replaceAll('"', '')
              .split(',')
              .map((e) => e.trim()))
          : [],
      majors: (json['majors'] as String).contains('[')
          ? List<String>.from((json['majors'] as String)
              .replaceAll('[', '')
              .replaceAll(']', '')
              .replaceAll('"', '')
              .split(',')
              .map((e) => e.trim()))
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'description': description,
      'advice': advice,
      'careers': careers,
      'majors': majors,
    };
  }
}
