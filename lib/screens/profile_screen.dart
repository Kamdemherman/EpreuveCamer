import 'package:flutter/material.dart';
import 'package:epreuvecamer/services/auth_service.dart';
import 'package:epreuvecamer/services/payment_service.dart';
import 'package:epreuvecamer/services/offline_service.dart';
import 'package:epreuvecamer/services/exam_service.dart';
import 'package:epreuvecamer/models/user_model.dart';
import 'package:epreuvecamer/models/payment_model.dart';
import 'package:epreuvecamer/screens/auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserModel? _currentUser;
  SubscriptionModel? _subscription;
  UserCreditModel? _credits;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final results = await Future.wait([
        AuthService.getCurrentUser(),
        PaymentService.getUserSubscription(),
        PaymentService.getUserCredits(),
      ]);
      
      setState(() {
        _currentUser = results[0] as UserModel?;
        _subscription = results[1] as SubscriptionModel?;
        _credits = results[2] as UserCreditModel?;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _signOut() async {
    try {
      await AuthService.signOut();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_currentUser == null) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text('Erreur de chargement du profil'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _showEditProfileDialog,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadUserData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              _buildUserInfo(),
              const SizedBox(height: 24),
              _buildSubscriptionInfo(),
              const SizedBox(height: 24),
              _buildSettingsList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: Text(
                _currentUser!.fullName?.isNotEmpty == true
                    ? _currentUser!.fullName![0].toUpperCase()
                    : (_currentUser!.email?.isNotEmpty == true 
                        ? _currentUser!.email![0].toUpperCase()
                        : _currentUser!.phone?.isNotEmpty == true
                            ? _currentUser!.phone![0].toUpperCase()
                            : 'U'),
                style: const TextStyle(fontSize: 24, color: Colors.white),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _currentUser!.fullName ?? 'Nom non défini',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              _currentUser!.email ?? _currentUser!.phone ?? 'Contact non défini',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _InfoTile(
                  icon: Icons.school,
                  title: 'Niveau',
                  value: _getEducationLevelDisplay(_currentUser!),
                ),
                _InfoTile(
                  icon: Icons.class_,
                  title: 'Filière',
                  value: _currentUser!.specialtyDisplay ?? 'Non défini',
                ),
                _InfoTile(
                  icon: Icons.language,
                  title: 'Système',
                  value: _currentUser!.systemPreference == 'francophone' 
                      ? 'Francophone' 
                      : 'Anglophone',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubscriptionInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _subscription?.isActive == true ? Icons.workspace_premium : Icons.account_balance_wallet,
                  color: _subscription?.isActive == true ? Colors.amber : Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Abonnement',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                if (_subscription?.isActive != true)
                  FilledButton.tonalIcon(
                    onPressed: _showSubscriptionDialog,
                    icon: const Icon(Icons.upgrade, size: 16),
                    label: const Text('Upgrade'),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _InfoTile(
                    icon: Icons.card_membership,
                    title: 'Type',
                    value: _subscription?.isActive == true ? 'Premium' : 'Gratuit',
                  ),
                ),
                Expanded(
                  child: _InfoTile(
                    icon: Icons.account_balance_wallet,
                    title: 'Crédits',
                    value: '${_credits?.remainingCredits ?? 0}',
                  ),
                ),
              ],
            ),
            if (_subscription?.isActive == true) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Abonnement actif jusqu\'au ${_formatDate(_subscription!.endDate)}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.green[700],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsList() {
    return Column(
      children: [
        _SettingsTile(
          icon: Icons.history,
          title: 'Historique',
          subtitle: 'Épreuves consultées récemment',
          onTap: () => _showHistoryDialog(),
        ),
        _SettingsTile(
          icon: Icons.download,
          title: 'Téléchargements',
          subtitle: 'Épreuves téléchargées hors-ligne',
          onTap: () => _showDownloadsDialog(),
        ),
        _SettingsTile(
          icon: Icons.payment,
          title: 'Historique des paiements',
          subtitle: 'Vos transactions',
          onTap: () => _showPaymentHistoryDialog(),
        ),
        _SettingsTile(
          icon: Icons.settings,
          title: 'Paramètres',
          subtitle: 'Préférences de l\'application',
          onTap: () => _showSettingsDialog(),
        ),
        _SettingsTile(
          icon: Icons.help_outline,
          title: 'Aide & Support',
          subtitle: 'FAQ et contact',
          onTap: () => _showHelpDialog(),
        ),
        _SettingsTile(
          icon: Icons.logout,
          title: 'Déconnexion',
          subtitle: 'Se déconnecter de l\'application',
          onTap: _signOut,
          isDestructive: true,
        ),
      ],
    );
  }

  void _showEditProfileDialog() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fonctionnalité d\'édition en cours de développement')),
    );
  }

  void _showSubscriptionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Abonnement Premium'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Choisissez votre formule:'),
              const SizedBox(height: 16),
              _SubscriptionOption(
                icon: Icons.credit_card,
                title: '10 épreuves',
                price: '400 FCFA',
                description: 'Accès à 10 épreuves au choix',
                onTap: () {
                  Navigator.of(context).pop();
                  _processSubscriptionPayment('package_10', 400);
                },
              ),
              _SubscriptionOption(
                icon: Icons.card_giftcard,
                title: '50 épreuves',
                price: '1500 FCFA',
                description: 'Accès à 50 épreuves au choix',
                isPopular: true,
                onTap: () {
                  Navigator.of(context).pop();
                  _processSubscriptionPayment('package_50', 1500);
                },
              ),
              _SubscriptionOption(
                icon: Icons.workspace_premium,
                title: 'Mensuel illimité',
                price: '2500 FCFA',
                description: 'Accès illimité pendant 30 jours',
                onTap: () {
                  Navigator.of(context).pop();
                  _processSubscriptionPayment('monthly_subscription', 2500);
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

  void _processSubscriptionPayment(String type, int amount) {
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
                _initializePayment('cinetpay', type, amount);
              },
            ),
            ListTile(
              leading: const Icon(Icons.credit_card, color: Colors.blue),
              title: const Text('Stripe'),
              subtitle: const Text('Carte bancaire internationale'),
              onTap: () {
                Navigator.of(context).pop();
                _initializePayment('stripe', type, amount);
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

  void _initializePayment(String paymentMethod, String type, int amount) async {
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
      String description = 'Abonnement $type';
      
      if (paymentMethod == 'cinetpay') {
        result = await PaymentService.initiateCinetPayPayment(
          type: type,
          amount: amount,
          description: description,
        );
      } else {
        result = await PaymentService.initiateStripePayment(
          type: type,
          amount: amount,
          description: description,
        );
      }

      Navigator.of(context, rootNavigator: true).pop();

      if (result != null && result['success'] == true) {
        await PaymentService.openPaymentUrl(result['payment_url']);
        
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Paiement en cours'),
            content: const Text('Votre paiement est en cours de traitement. Vous recevrez une confirmation sous peu.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _loadUserData(); // Refresh data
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

  void _showHistoryDialog() async {
    try {
      final history = await ExamService.getHistory();
      if (!mounted) return;
      
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Historique récent'),
          content: SizedBox(
            width: double.maxFinite,
            child: history.isEmpty
                ? const Text('Aucun historique disponible')
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: history.take(10).length,
                    itemBuilder: (context, index) {
                      final paper = history[index];
                      return ListTile(
                        title: Text(paper.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                        subtitle: Text('${paper.subject?.name} • ${paper.year}'),
                        leading: const Icon(Icons.history),
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Fermer'),
            ),
          ],
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  void _showDownloadsDialog() async {
    try {
      final downloads = await OfflineService.getDownloadedPapers();
      final totalSize = await OfflineService.getDownloadedSize();
      if (!mounted) return;
      
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Row(
            children: [
              const Text('Téléchargements'),
              const Spacer(),
              Text(
                OfflineService.formatBytes(totalSize),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: downloads.isEmpty
                ? const Text('Aucun téléchargement disponible')
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: downloads.length,
                          itemBuilder: (context, index) {
                            final download = downloads[index];
                            return ListTile(
                              title: Text('Épreuve ${download['paperId']}'),
                              subtitle: Text('Téléchargé le ${_formatDate(download['downloadedAt'])}'),
                              leading: const Icon(Icons.download_done, color: Colors.green),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () async {
                                  await OfflineService.deletePaper(download['paperId']);
                                  Navigator.of(context).pop();
                                  _showDownloadsDialog(); // Refresh
                                },
                              ),
                            );
                          },
                        ),
                      ),
                      if (downloads.isNotEmpty) ...[
                        const Divider(),
                        TextButton.icon(
                          onPressed: () async {
                            await OfflineService.cleanupDownloads();
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Nettoyage effectué')),
                            );
                          },
                          icon: const Icon(Icons.cleaning_services),
                          label: const Text('Nettoyer les téléchargements'),
                        ),
                      ],
                    ],
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Fermer'),
            ),
          ],
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  void _showPaymentHistoryDialog() async {
    try {
      final payments = await PaymentService.getPaymentHistory();
      if (!mounted) return;
      
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Historique des paiements'),
          content: SizedBox(
            width: double.maxFinite,
            child: payments.isEmpty
                ? const Text('Aucun paiement effectué')
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: payments.length,
                    itemBuilder: (context, index) {
                      final payment = payments[index];
                      return ListTile(
                        title: Text(payment.displayType),
                        subtitle: Text('${payment.displayAmount} • ${_formatDate(payment.createdAt)}'),
                        leading: Icon(
                          payment.status == 'completed' ? Icons.check_circle : Icons.pending,
                          color: payment.status == 'completed' ? Colors.green : Colors.orange,
                        ),
                        trailing: Text(
                          payment.status == 'completed' ? 'Réussi' : 'En attente',
                          style: TextStyle(
                            color: payment.status == 'completed' ? Colors.green : Colors.orange,
                            fontSize: 12,
                          ),
                        ),
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Fermer'),
            ),
          ],
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  void _showSettingsDialog() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Paramètres en cours de développement')),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Aide & Support'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pour toute question ou assistance:'),
            SizedBox(height: 16),
            Text('📧 Email: support@epreuvecamer.com'),
            Text('📱 WhatsApp: +237 XXX XXX XXX'),
            Text('🌐 Site web: www.epreuvecamer.com'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _getEducationLevelDisplay(UserModel user) {
    switch (user.educationLevel) {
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
        return user.educationLevel?.toUpperCase() ?? 'Non défini';
    }
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 4),
        Text(
          title,
          style: Theme.of(context).textTheme.labelSmall,
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDestructive;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8.0),
      child: ListTile(
        leading: Icon(
          icon,
          color: isDestructive ? Colors.red : Theme.of(context).colorScheme.primary,
        ),
        title: Text(
          title,
          style: isDestructive 
              ? TextStyle(color: Colors.red[700])
              : null,
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class _SubscriptionOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String price;
  final String description;
  final bool isPopular;
  final VoidCallback onTap;

  const _SubscriptionOption({
    required this.icon,
    required this.title,
    required this.price,
    required this.description,
    this.isPopular = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8.0),
      child: Material(
        color: isPopular ? Theme.of(context).colorScheme.primaryContainer : null,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isPopular ? Theme.of(context).colorScheme.primary : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            title,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (isPopular) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primary,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'POPULAIRE',
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: Colors.white,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      Text(
                        description,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(
                  price,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

extension UserModelProfileExt on UserModel {
  String get subscriptionTypeDisplay {
    switch (subscriptionType) {
      case 'free':
        return 'Gratuit';
      case 'premium':
        return 'Premium';
      case 'unlimited':
        return 'Illimité';
      default:
        return subscriptionType;
    }
  }

  String? get specialtyDisplay {
    if (specialty == null) return null;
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