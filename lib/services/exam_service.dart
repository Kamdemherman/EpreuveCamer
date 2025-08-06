import 'package:epreuvecamer/supabase/supabase_config.dart';
import 'package:epreuvecamer/models/exam_paper_model.dart';

class ExamService {
  static Future<List<ExamPaperModel>> getExamPapers({
    String? system,
    String? educationLevel,
    String? specialty,
    String? subjectId,
    int? year,
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      var query = SupabaseConfig.from('exam_papers')
          .select('*, subjects(*)');

      if (system != null) query = query.eq('system', system);
      if (educationLevel != null) query = query.eq('education_level', educationLevel);
      if (specialty != null) query = query.eq('specialty', specialty);
      if (subjectId != null) query = query.eq('subject_id', subjectId);
      if (year != null) query = query.eq('year', year);

      final response = await query
          .order('year', ascending: false)
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);
      return (response as List)
          .map((json) => ExamPaperModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Erreur lors du chargement des épreuves');
    }
  }

  static Future<List<SubjectModel>> getSubjects({String? system}) async {
    try {
      var query = SupabaseConfig.from('subjects')
          .select();

      if (system != null) query = query.eq('system', system);

      final response = await query.order('name');
      return (response as List)
          .map((json) => SubjectModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Erreur lors du chargement des matières');
    }
  }

  static Future<ExamPaperModel> getExamPaper(String id) async {
    try {
      final response = await SupabaseConfig.from('exam_papers')
          .select('*, subjects(*)')
          .eq('id', id)
          .single();

      return ExamPaperModel.fromJson(response);
    } catch (e) {
      throw Exception('Épreuve non trouvée');
    }
  }

  static Future<List<ExamPaperModel>> searchExamPapers(String query) async {
    try {
      final response = await SupabaseConfig.from('exam_papers')
          .select('*, subjects(*)')
          .textSearch('title', query)
          .order('year', ascending: false)
          .limit(20);

      return (response as List)
          .map((json) => ExamPaperModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Erreur lors de la recherche');
    }
  }

  static Future<void> addToFavorites(String examPaperId) async {
    try {
      final userId = SupabaseConfig.currentUserId;
      if (userId == null) throw Exception('Utilisateur non connecté');

      await SupabaseConfig.from('user_favorites').insert({
        'user_id': userId,
        'exam_paper_id': examPaperId,
      });
    } catch (e) {
      throw Exception('Erreur lors de l\'ajout aux favoris');
    }
  }

  static Future<void> removeFromFavorites(String examPaperId) async {
    try {
      final userId = SupabaseConfig.currentUserId;
      if (userId == null) throw Exception('Utilisateur non connecté');

      await SupabaseConfig.from('user_favorites')
          .delete()
          .eq('user_id', userId)
          .eq('exam_paper_id', examPaperId);
    } catch (e) {
      throw Exception('Erreur lors de la suppression des favoris');
    }
  }

  static Future<List<ExamPaperModel>> getFavorites() async {
    try {
      final userId = SupabaseConfig.currentUserId;
      if (userId == null) return [];

      final response = await SupabaseConfig.from('user_favorites')
          .select('exam_papers(*, subjects(*))')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((item) => ExamPaperModel.fromJson(item['exam_papers']))
          .toList();
    } catch (e) {
      throw Exception('Erreur lors du chargement des favoris');
    }
  }

  static Future<void> addToHistory(String examPaperId) async {
    try {
      final userId = SupabaseConfig.currentUserId;
      if (userId == null) return;

      await SupabaseConfig.from('user_history').upsert({
        'user_id': userId,
        'exam_paper_id': examPaperId,
        'viewed_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      // Ignore history errors
    }
  }

  static Future<List<ExamPaperModel>> getHistory() async {
    try {
      final userId = SupabaseConfig.currentUserId;
      if (userId == null) return [];

      final response = await SupabaseConfig.from('user_history')
          .select('exam_papers(*, subjects(*))')
          .eq('user_id', userId)
          .order('viewed_at', ascending: false)
          .limit(50);

      return (response as List)
          .map((item) => ExamPaperModel.fromJson(item['exam_papers']))
          .toList();
    } catch (e) {
      throw Exception('Erreur lors du chargement de l\'historique');
    }
  }

  static Future<bool> isFavorite(String examPaperId) async {
    try {
      final userId = SupabaseConfig.currentUserId;
      if (userId == null) return false;

      final response = await SupabaseConfig.from('user_favorites')
          .select('id')
          .eq('user_id', userId)
          .eq('exam_paper_id', examPaperId)
          .limit(1);

      return (response as List).isNotEmpty;
    } catch (e) {
      return false;
    }
  }
}