import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:epreuvecamer/models/exam_paper_model.dart';
import 'package:epreuvecamer/supabase/supabase_config.dart';

class OfflineService {
  static const String _downloadedPapersKey = 'downloaded_papers';
  static final Dio _dio = Dio();

  // Vérifier les permissions de stockage
  static Future<bool> checkStoragePermission() async {
    if (Platform.isAndroid) {
      final status = await Permission.storage.status;
      if (status.isDenied) {
        final result = await Permission.storage.request();
        return result.isGranted;
      }
      return status.isGranted;
    }
    return true; // iOS gère automatiquement les permissions
  }

  // Obtenir le répertoire de téléchargement
  static Future<Directory> getDownloadDirectory() async {
    if (Platform.isAndroid) {
      final directory = await getExternalStorageDirectory();
      final downloadDir = Directory('${directory!.path}/EpreuveCamer');
      if (!await downloadDir.exists()) {
        await downloadDir.create(recursive: true);
      }
      return downloadDir;
    } else {
      return await getApplicationDocumentsDirectory();
    }
  }

  // Télécharger un PDF
  static Future<String?> downloadPDF({
    required ExamPaperModel examPaper,
    required Function(int, int) onProgress,
  }) async {
    try {
      // Vérifier les permissions
      if (!await checkStoragePermission()) {
        throw Exception('Permission de stockage refusée');
      }

      final downloadDir = await getDownloadDirectory();
      final fileName = '${examPaper.id}_${examPaper.title.replaceAll(RegExp(r'[^\w\s-]'), '')}.pdf';
      final filePath = '${downloadDir.path}/$fileName';

      // Vérifier si le fichier existe déjà
      if (await File(filePath).exists()) {
        return filePath;
      }

      // Simuler le téléchargement (remplacez par l'URL réelle du PDF)
      final pdfUrl = examPaper.pdfUrl ?? 'https://example.com/sample.pdf';
      
      await _dio.download(
        pdfUrl,
        filePath,
        onReceiveProgress: onProgress,
      );

      // Enregistrer dans les préférences
      await _saveDownloadedPaper(examPaper.id, filePath);
      
      // Marquer comme téléchargé dans la base de données
      await _markAsDownloaded(examPaper.id);

      return filePath;
    } catch (e) {
      throw Exception('Erreur lors du téléchargement: $e');
    }
  }

  // Télécharger les réponses PDF
  static Future<String?> downloadAnswersPDF({
    required ExamPaperModel examPaper,
    required Function(int, int) onProgress,
  }) async {
    try {
      if (examPaper.answersPdfUrl == null) return null;

      if (!await checkStoragePermission()) {
        throw Exception('Permission de stockage refusée');
      }

      final downloadDir = await getDownloadDirectory();
      final fileName = '${examPaper.id}_${examPaper.title.replaceAll(RegExp(r'[^\w\s-]'), '')}_answers.pdf';
      final filePath = '${downloadDir.path}/$fileName';

      if (await File(filePath).exists()) {
        return filePath;
      }

      await _dio.download(
        examPaper.answersPdfUrl!,
        filePath,
        onReceiveProgress: onProgress,
      );

      return filePath;
    } catch (e) {
      throw Exception('Erreur lors du téléchargement des réponses: $e');
    }
  }

  // Sauvegarder l'info de téléchargement
  static Future<void> _saveDownloadedPaper(String paperId, String filePath) async {
    final prefs = await SharedPreferences.getInstance();
    final downloaded = prefs.getStringList(_downloadedPapersKey) ?? [];
    final entry = '$paperId:$filePath:${DateTime.now().millisecondsSinceEpoch}';
    
    downloaded.removeWhere((item) => item.startsWith('$paperId:'));
    downloaded.add(entry);
    
    await prefs.setStringList(_downloadedPapersKey, downloaded);
  }

  // Marquer comme téléchargé dans la base de données
  static Future<void> _markAsDownloaded(String paperId) async {
    try {
      final userId = SupabaseConfig.currentUserId;
      if (userId == null) return;

      await SupabaseConfig.from('user_downloads').upsert({
        'user_id': userId,
        'exam_paper_id': paperId,
        'downloaded_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      // Ignorer les erreurs de synchronisation
    }
  }

  // Obtenir la liste des téléchargements
  static Future<List<Map<String, dynamic>>> getDownloadedPapers() async {
    final prefs = await SharedPreferences.getInstance();
    final downloaded = prefs.getStringList(_downloadedPapersKey) ?? [];
    
    return downloaded.map((entry) {
      final parts = entry.split(':');
      return {
        'paperId': parts[0],
        'filePath': parts[1],
        'downloadedAt': DateTime.fromMillisecondsSinceEpoch(int.parse(parts[2])),
      };
    }).toList();
  }

  // Vérifier si un paper est téléchargé
  static Future<bool> isPaperDownloaded(String paperId) async {
    final downloaded = await getDownloadedPapers();
    final paper = downloaded.where((p) => p['paperId'] == paperId).firstOrNull;
    
    if (paper == null) return false;
    
    // Vérifier si le fichier existe toujours
    final file = File(paper['filePath']);
    return await file.exists();
  }

  // Obtenir le chemin local d'un paper téléchargé
  static Future<String?> getLocalPaperPath(String paperId) async {
    final downloaded = await getDownloadedPapers();
    final paper = downloaded.where((p) => p['paperId'] == paperId).firstOrNull;
    
    if (paper == null) return null;
    
    final file = File(paper['filePath']);
    return await file.exists() ? paper['filePath'] : null;
  }

  // Supprimer un téléchargement
  static Future<bool> deletePaper(String paperId) async {
    try {
      final downloaded = await getDownloadedPapers();
      final paper = downloaded.where((p) => p['paperId'] == paperId).firstOrNull;
      
      if (paper != null) {
        // Supprimer le fichier
        final file = File(paper['filePath']);
        if (await file.exists()) {
          await file.delete();
        }
        
        // Supprimer des préférences
        final prefs = await SharedPreferences.getInstance();
        final downloadedList = prefs.getStringList(_downloadedPapersKey) ?? [];
        downloadedList.removeWhere((item) => item.startsWith('$paperId:'));
        await prefs.setStringList(_downloadedPapersKey, downloadedList);
        
        // Supprimer de la base de données
        final userId = SupabaseConfig.currentUserId;
        if (userId != null) {
          await SupabaseConfig.from('user_downloads')
              .delete()
              .eq('user_id', userId)
              .eq('exam_paper_id', paperId);
        }
      }
      
      return true;
    } catch (e) {
      return false;
    }
  }

  // Nettoyer les téléchargements (supprimer les fichiers orphelins)
  static Future<void> cleanupDownloads() async {
    try {
      final downloadDir = await getDownloadDirectory();
      final files = downloadDir.listSync();
      final downloaded = await getDownloadedPapers();
      final validPaths = downloaded.map((p) => p['filePath']).toSet();
      
      for (final file in files) {
        if (file is File && !validPaths.contains(file.path)) {
          await file.delete();
        }
      }
    } catch (e) {
      // Ignorer les erreurs de nettoyage
    }
  }

  // Calculer l'espace utilisé par les téléchargements
  static Future<int> getDownloadedSize() async {
    try {
      final downloaded = await getDownloadedPapers();
      int totalSize = 0;
      
      for (final paper in downloaded) {
        final file = File(paper['filePath']);
        if (await file.exists()) {
          final stat = await file.stat();
          totalSize += stat.size;
        }
      }
      
      return totalSize;
    } catch (e) {
      return 0;
    }
  }

  // Formater la taille en octets
  static String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
    return '${(bytes / 1024 / 1024 / 1024).toStringAsFixed(1)} GB';
  }

  // Synchroniser les téléchargements avec le serveur
  static Future<void> syncDownloads() async {
    try {
      final userId = SupabaseConfig.currentUserId;
      if (userId == null) return;

      final localDownloads = await getDownloadedPapers();
      final serverDownloads = await SupabaseConfig.from('user_downloads')
          .select()
          .eq('user_id', userId);

      final serverPaperIds = (serverDownloads as List)
          .map((d) => d['exam_paper_id'] as String)
          .toSet();

      // Synchroniser les téléchargements locaux vers le serveur
      for (final download in localDownloads) {
        if (!serverPaperIds.contains(download['paperId'])) {
          await _markAsDownloaded(download['paperId']);
        }
      }
    } catch (e) {
      // Ignorer les erreurs de synchronisation
    }
  }
}