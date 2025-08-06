import 'package:flutter/material.dart';
import 'package:epreuvecamer/models/exam_paper_model.dart';
import 'package:epreuvecamer/services/exam_service.dart';
import 'package:epreuvecamer/services/offline_service.dart';
import 'package:epreuvecamer/widgets/exam_card.dart';
import 'package:epreuvecamer/screens/pdf_viewer_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  List<ExamPaperModel> _favorites = [];
  List<ExamPaperModel> _history = [];
  List<Map<String, dynamic>> _downloads = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      final results = await Future.wait([
        ExamService.getFavorites(),
        ExamService.getHistory(),
        OfflineService.getDownloadedPapers(),
      ]);
      
      setState(() {
        _favorites = results[0] as List<ExamPaperModel>;
        _history = results[1] as List<ExamPaperModel>;
        _downloads = results[2] as List<Map<String, dynamic>>;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors du chargement: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Épreuves'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              icon: const Icon(Icons.favorite),
              text: 'Favoris (${_favorites.length})',
            ),
            Tab(
              icon: const Icon(Icons.history),
              text: 'Historique (${_history.length})',
            ),
            Tab(
              icon: const Icon(Icons.download),
              text: 'Téléchargés (${_downloads.length})',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildFavoritesTab(),
          _buildHistoryTab(),
          _buildDownloadsTab(),
        ],
      ),
    );
  }

  Widget _buildFavoritesTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_favorites.isEmpty) {
      return _buildEmptyState(
        icon: Icons.favorite_border,
        title: 'Aucun favori',
        subtitle: 'Ajoutez des épreuves à vos favoris pour les retrouver facilement',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _favorites.length,
        itemBuilder: (context, index) {
          final examPaper = _favorites[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Stack(
              children: [
                ExamCard(examPaper: examPaper),
                Positioned(
                  top: 8,
                  right: 8,
                  child: PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'remove_favorite',
                        child: const Row(
                          children: [
                            Icon(Icons.favorite_border, size: 20),
                            SizedBox(width: 8),
                            Text('Retirer des favoris'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'download',
                        child: const Row(
                          children: [
                            Icon(Icons.download, size: 20),
                            SizedBox(width: 8),
                            Text('Télécharger'),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (value) => _handleFavoriteAction(value, examPaper),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHistoryTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_history.isEmpty) {
      return _buildEmptyState(
        icon: Icons.history,
        title: 'Aucun historique',
        subtitle: 'Votre historique de consultation apparaîtra ici',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _history.length,
        itemBuilder: (context, index) {
          final examPaper = _history[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Stack(
              children: [
                ExamCard(examPaper: examPaper),
                Positioned(
                  top: 8,
                  right: 8,
                  child: PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'add_favorite',
                        child: const Row(
                          children: [
                            Icon(Icons.favorite, size: 20),
                            SizedBox(width: 8),
                            Text('Ajouter aux favoris'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'download',
                        child: const Row(
                          children: [
                            Icon(Icons.download, size: 20),
                            SizedBox(width: 8),
                            Text('Télécharger'),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (value) => _handleHistoryAction(value, examPaper),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDownloadsTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_downloads.isEmpty) {
      return _buildEmptyState(
        icon: Icons.download,
        title: 'Aucun téléchargement',
        subtitle: 'Les épreuves téléchargées apparaîtront ici pour un accès hors-ligne',
      );
    }

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Expanded(
                child: FutureBuilder<int>(
                  future: OfflineService.getDownloadedSize(),
                  builder: (context, snapshot) {
                    final size = snapshot.data ?? 0;
                    return Text(
                      'Espace utilisé: ${OfflineService.formatBytes(size)}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    );
                  },
                ),
              ),
              TextButton.icon(
                onPressed: _cleanupDownloads,
                icon: const Icon(Icons.cleaning_services, size: 18),
                label: const Text('Nettoyer'),
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadData,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              itemCount: _downloads.length,
              itemBuilder: (context, index) {
                final download = _downloads[index];
                return FutureBuilder<ExamPaperModel?>(
                  future: _getExamPaperById(download['paperId']),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const SizedBox(height: 80, child: Center(child: CircularProgressIndicator()));
                    }

                    final examPaper = snapshot.data!;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: Card(
                        child: ListTile(
                          leading: const Icon(Icons.download_done, color: Colors.green),
                          title: Text(examPaper.title),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${examPaper.subject?.name} • ${examPaper.year}'),
                              Text(
                                'Téléchargé le ${_formatDate(download['downloadedAt'])}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                          trailing: PopupMenuButton(
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'open',
                                child: const Row(
                                  children: [
                                    Icon(Icons.open_in_new, size: 20),
                                    SizedBox(width: 8),
                                    Text('Ouvrir'),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: const Row(
                                  children: [
                                    Icon(Icons.delete, size: 20, color: Colors.red),
                                    SizedBox(width: 8),
                                    Text('Supprimer'),
                                  ],
                                ),
                              ),
                            ],
                            onSelected: (value) => _handleDownloadAction(value, examPaper, download),
                          ),
                          onTap: () => _navigateToViewer(examPaper),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 80,
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Future<ExamPaperModel?> _getExamPaperById(String paperId) async {
    try {
      return await ExamService.getExamPaper(paperId);
    } catch (e) {
      return null;
    }
  }

  void _navigateToViewer(ExamPaperModel examPaper) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PDFViewerScreen(examPaper: examPaper),
      ),
    );
  }

  void _handleFavoriteAction(String action, ExamPaperModel examPaper) async {
    switch (action) {
      case 'remove_favorite':
        try {
          await ExamService.removeFromFavorites(examPaper.id);
          _loadData();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Retiré des favoris')),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Erreur: $e')),
            );
          }
        }
        break;
      case 'download':
        _downloadExamPaper(examPaper);
        break;
    }
  }

  void _handleHistoryAction(String action, ExamPaperModel examPaper) async {
    switch (action) {
      case 'add_favorite':
        try {
          await ExamService.addToFavorites(examPaper.id);
          _loadData();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Ajouté aux favoris')),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Erreur: $e')),
            );
          }
        }
        break;
      case 'download':
        _downloadExamPaper(examPaper);
        break;
    }
  }

  void _handleDownloadAction(String action, ExamPaperModel examPaper, Map<String, dynamic> download) async {
    switch (action) {
      case 'open':
        _navigateToViewer(examPaper);
        break;
      case 'delete':
        try {
          await OfflineService.deletePaper(examPaper.id);
          _loadData();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Téléchargement supprimé')),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Erreur: $e')),
            );
          }
        }
        break;
    }
  }

  void _downloadExamPaper(ExamPaperModel examPaper) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Téléchargement'),
        content: const Text('Cette fonctionnalité sera disponible avec les URLs PDF réelles.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _cleanupDownloads() async {
    try {
      await OfflineService.cleanupDownloads();
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nettoyage effectué')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors du nettoyage: $e')),
        );
      }
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}