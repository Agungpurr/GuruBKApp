class CounselingModel {
  final int id;
  final String code;
  final String name;
  final String recommendation;
  final String involvedParties;

  CounselingModel({
    required this.id,
    required this.code,
    required this.name,
    required this.recommendation,
    required this.involvedParties,
  });

  factory CounselingModel.fromJson(Map<String, dynamic> json) {
    return CounselingModel(
      id: json['id'],
      code: json['code'],
      name: json['name'],
      recommendation: json['recommendation'],
      involvedParties: json['involved_parties'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'recommendation': recommendation,
      'involved_parties': involvedParties,
    };
  }
}
