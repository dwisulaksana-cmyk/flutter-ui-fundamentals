// Nama: Made Dwi Sulaksana
// NIM: 2415051047

class Course {
  final int? id;
  final String code;
  final String title;
  final int credits;
  final String status;

  const Course({
    this.id,
    required this.code,
    required this.title,
    required this.credits,
    this.status = 'planned',
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as int?;
    return Course(
      id: id,
      code: (json['code'] as String?) ?? 'CRS-${id ?? 0}',
      title: (json['title'] as String?) ?? 'Untitled Course',
      credits: (json['credits'] as int?) ?? 3,
      status: (json['status'] as String?) ?? 'planned',
    );
  }

  Map<String, dynamic> toJson() => {
    'code': code,
    'title': title,
    'credits': credits,
    'status': status,
  };
}
