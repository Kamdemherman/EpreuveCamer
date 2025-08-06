class ExamPaperModel {
  final String id;
  final String title;
  final String subjectId;
  final String educationLevel;
  final String? specialty;
  final int year;
  final String system;
  final String examType;
  final String? session;
  final String? pdfUrl;
  final String? answersPdfUrl;
  final bool isPremium;
  final int downloadCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // Related data
  final SubjectModel? subject;

  ExamPaperModel({
    required this.id,
    required this.title,
    required this.subjectId,
    required this.educationLevel,
    this.specialty,
    required this.year,
    required this.system,
    required this.examType,
    this.session,
    this.pdfUrl,
    this.answersPdfUrl,
    this.isPremium = false,
    this.downloadCount = 0,
    required this.createdAt,
    required this.updatedAt,
    this.subject,
  });

  factory ExamPaperModel.fromJson(Map<String, dynamic> json) {
    return ExamPaperModel(
      id: json['id'],
      title: json['title'],
      subjectId: json['subject_id'],
      educationLevel: json['education_level'],
      specialty: json['specialty'],
      year: json['year'],
      system: json['system'],
      examType: json['exam_type'],
      session: json['session'],
      pdfUrl: json['pdf_url'],
      answersPdfUrl: json['answers_pdf_url'],
      isPremium: json['is_premium'] ?? false,
      downloadCount: json['download_count'] ?? 0,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      subject: json['subjects'] != null ? SubjectModel.fromJson(json['subjects']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subject_id': subjectId,
      'education_level': educationLevel,
      'specialty': specialty,
      'year': year,
      'system': system,
      'exam_type': examType,
      'session': session,
      'pdf_url': pdfUrl,
      'answers_pdf_url': answersPdfUrl,
      'is_premium': isPremium,
      'download_count': downloadCount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  String get displayTitle {
    final parts = <String>[title];
    parts.add('($year)');
    return parts.join(' ');
  }

  String get educationLevelDisplay {
    switch (educationLevel) {
      case 'bepc':
        return 'BEPC';
      case 'probatoire':
        return 'Probatoire';
      case 'bac':
        return 'BAC';
      case 'gce_o_level':
        return 'GCE O Level';
      case 'gce_a_level':
        return 'GCE A Level';
      default:
        return educationLevel.toUpperCase();
    }
  }

  String get specialtyDisplay {
    if (specialty == null) return '';
    switch (specialty!) {
      case 'scientifique':
        return 'Série C';
      case 'litteraire':
        return 'Série A';
      case 'technique':
        return 'Série F';
      case 'arts':
        return 'Arts';
      case 'science':
        return 'Science';
      case 'arts_and_humanities':
        return 'Arts & Humanities';
      default:
        return specialty!;
    }
  }
}

class SubjectModel {
  final String id;
  final String name;
  final String code;
  final String system;
  final List<String> educationLevels;
  final DateTime createdAt;

  SubjectModel({
    required this.id,
    required this.name,
    required this.code,
    required this.system,
    required this.educationLevels,
    required this.createdAt,
  });

  factory SubjectModel.fromJson(Map<String, dynamic> json) {
    return SubjectModel(
      id: json['id'],
      name: json['name'],
      code: json['code'],
      system: json['system'],
      educationLevels: List<String>.from(json['education_levels'] ?? []),
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'system': system,
      'education_levels': educationLevels,
      'created_at': createdAt.toIso8601String(),
    };
  }
}