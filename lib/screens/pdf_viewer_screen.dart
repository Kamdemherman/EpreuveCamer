import 'package:flutter/material.dart';
import 'package:epreuvecamer/models/exam_paper_model.dart';
import 'package:epreuvecamer/services/payment_service.dart';
import 'package:epreuvecamer/services/offline_service.dart';
import 'package:epreuvecamer/services/exam_service.dart';

class PDFViewerScreen extends StatefulWidget {
  final ExamPaperModel examPaper;

  const PDFViewerScreen({super.key, required this.examPaper});

  @override
  State<PDFViewerScreen> createState() => _PDFViewerScreenState();
}

class _PDFViewerScreenState extends State<PDFViewerScreen> {
  bool _showAnswers = false;
  bool _canAccess = false;
  bool _isDownloaded = false;
  bool _isFavorite = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkAccess();
    _loadData();
  }

  Future<void> _checkAccess() async {
    final canAccess = await PaymentService.canAccessExam(widget.examPaper.id);
    final isDownloaded = await OfflineService.isPaperDownloaded(widget.examPaper.id);
    final isFavorite = await ExamService.isFavorite(widget.examPaper.id);
    
    setState(() {
      _canAccess = canAccess;
      _isDownloaded = isDownloaded;
      _isFavorite = isFavorite;
      _isLoading = false;
    });
  }

  Future<void> _loadData() async {
    // Add to history
    await ExamService.addToHistory(widget.examPaper.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.examPaper.title,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (widget.examPaper.answersPdfUrl != null)
            IconButton(
              icon: Icon(_showAnswers ? Icons.quiz : Icons.quiz_outlined),
              onPressed: () => setState(() => _showAnswers = !_showAnswers),
              tooltip: _showAnswers ? 'Voir l\'épreuve' : 'Voir les réponses',
            ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: _downloadPDF,
            tooltip: 'Télécharger',
          ),
        ],
      ),
      body: Column(
        children: [
          if (widget.examPaper.answersPdfUrl != null)
            Container(
              padding: const EdgeInsets.all(8.0),
              child: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Épreuve')),
                  ButtonSegment(value: true, label: Text('Réponses')),
                ],
                selected: {_showAnswers},
                onSelectionChanged: (value) => setState(() => _showAnswers = value.first),
              ),
            ),
          Expanded(
            child: _buildPDFViewer(),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildPDFViewer() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (widget.examPaper.isPremium && !_canAccess) {
      return _buildPremiumContent();
    }

    // For demo purposes, show placeholder since we don't have actual PDF URLs
    return Container(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.picture_as_pdf,
            size: 80,
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            _showAnswers ? 'Réponses' : 'Épreuve',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            widget.examPaper.title,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            'Le contenu PDF serait affiché ici avec flutter_pdfview',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => _showPaymentDialog(),
            icon: const Icon(Icons.lock_open),
            label: const Text('Débloquer avec Premium'),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumContent() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.workspace_premium,
            size: 80,
            color: Colors.amber,
          ),
          const SizedBox(height: 16),
          Text(
            'Contenu Premium',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.amber[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Cette épreuve nécessite un abonnement Premium ou des crédits',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: () => _processPaymentType('per_answer', 100),
                child: const Text('Acheter (100 FCFA)'),
              ),
              FilledButton(
                onPressed: () => _showPaymentDialog(),
                child: const Text('Voir toutes les options'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.examPaper.subject?.name ?? 'Matière inconnue',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                Text(
                  '${widget.examPaper.educationLevelDisplay} ${widget.examPaper.year}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _sharePDF,
            tooltip: 'Partager',
          ),
          IconButton(
            icon: Icon(_isFavorite ? Icons.favorite : Icons.favorite_outline),
            onPressed: _toggleFavorite,
            tooltip: _isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
          ),
        ],
      ),
    );
  }

  void _downloadPDF() async {
    if (!_canAccess) {
      _showPaymentDialog();
      return;
    }

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Téléchargement en cours...'),
            ],
          ),
        ),
      );

      await OfflineService.downloadPDF(
        examPaper: widget.examPaper,
        onProgress: (received, total) {
          // Update progress if needed
        },
      );

      Navigator.of(context, rootNavigator: true).pop();
      
      setState(() => _isDownloaded = true);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PDF téléchargé avec succès'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      Navigator.of(context, rootNavigator: true).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  void _sharePDF() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fonctionnalité de partage en cours de développement'),
      ),
    );
  }

  void _toggleFavorite() async {
    try {
      if (_isFavorite) {
        await ExamService.removeFromFavorites(widget.examPaper.id);
        setState(() => _isFavorite = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Retiré des favoris')),
        );
      } else {
        await ExamService.addToFavorites(widget.examPaper.id);
        setState(() => _isFavorite = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ajouté aux favoris'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  void _showPaymentDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Options de paiement'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Choisissez votre option:'),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.payment, color: Colors.orange),
                title: const Text('100 FCFA'),
                subtitle: const Text('Accès à cette épreuve uniquement'),
                onTap: () {
                  Navigator.of(context).pop();
                  _processPaymentType('per_answer', 100);
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.card_giftcard, color: Colors.blue),
                title: const Text('400 FCFA'),
                subtitle: const Text('Pack 10 épreuves'),
                onTap: () {
                  Navigator.of(context).pop();
                  _processPaymentType('package_10', 400);
                },
              ),
              ListTile(
                leading: const Icon(Icons.card_giftcard, color: Colors.green),
                title: const Text('1500 FCFA'),
                subtitle: const Text('Pack 50 épreuves'),
                onTap: () {
                  Navigator.of(context).pop();
                  _processPaymentType('package_50', 1500);
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.card_membership, color: Colors.purple),
                title: const Text('2500 FCFA'),
                subtitle: const Text('Abonnement mensuel illimité'),
                onTap: () {
                  Navigator.of(context).pop();
                  _processPaymentType('monthly_subscription', 2500);
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
  }

  void _processPaymentType(String type, int amount) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Méthode de paiement'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.phone_android, color: Colors.orange),
              title: const Text('CinetPay'),
              subtitle: const Text('Mobile Money (MTN, Orange, etc.)'),
              onTap: () {
                Navigator.of(context).pop();
                _processPayment('cinetpay', type, amount);
              },
            ),
            ListTile(
              leading: const Icon(Icons.credit_card, color: Colors.blue),
              title: const Text('Stripe'),
              subtitle: const Text('Carte bancaire internationale'),
              onTap: () {
                Navigator.of(context).pop();
                _processPayment('stripe', type, amount);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
  }

  void _processPayment(String paymentMethod, String type, int amount) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Initialisation du paiement...'),
            ],
          ),
        ),
      );

      Map<String, dynamic>? result;
      String description = 'Accès épreuve ${widget.examPaper.title}';
      
      if (paymentMethod == 'cinetpay') {
        result = await PaymentService.initiateCinetPayPayment(
          type: type,
          amount: amount,
          examPaperId: type == 'per_answer' ? widget.examPaper.id : null,
          description: description,
        );
      } else {
        result = await PaymentService.initiateStripePayment(
          type: type,
          amount: amount,
          examPaperId: type == 'per_answer' ? widget.examPaper.id : null,
          description: description,
        );
      }

      Navigator.of(context, rootNavigator: true).pop();

      if (result != null && result['success'] == true) {
        await PaymentService.openPaymentUrl(result['payment_url']);
        
        // Simuler la confirmation (dans un vrai cas, ce serait fait par webhook)
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Paiement'),
            content: const Text('Votre paiement est en cours de traitement. Vous recevrez une confirmation sous peu.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _checkAccess(); // Recheck access
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur lors de l\'initialisation du paiement')),
        );
      }
    } catch (e) {
      Navigator.of(context, rootNavigator: true).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

}