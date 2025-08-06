import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:crypto/crypto.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:epreuvecamer/supabase/supabase_config.dart';
import 'package:epreuvecamer/models/payment_model.dart';

class PaymentService {
  static const String _cinetPayApiUrl = 'https://api-checkout.cinetpay.com/v2/payment';
  static const String _cinetPaySiteId = 'YOUR_CINETPAY_SITE_ID'; // Remplacez par votre site ID
  static const String _cinetPayApiKey = 'YOUR_CINETPAY_API_KEY'; // Remplacez par votre API key
  
  static const String _stripePublicKey = 'YOUR_STRIPE_PUBLIC_KEY'; // Remplacez par votre clé publique
  static const String _stripeApiUrl = 'https://api.stripe.com/v1';

  static final Dio _dio = Dio();

  // Vérifier le statut d'abonnement de l'utilisateur
  static Future<SubscriptionModel?> getUserSubscription() async {
    try {
      final userId = SupabaseConfig.currentUserId;
      if (userId == null) return null;

      final response = await SupabaseConfig.from('subscriptions')
          .select()
          .eq('user_id', userId)
          .eq('status', 'active')
          .gte('end_date', DateTime.now().toIso8601String())
          .maybeSingle();

      return response != null ? SubscriptionModel.fromJson(response) : null;
    } catch (e) {
      return null;
    }
  }

  // Vérifier les crédits utilisateur
  static Future<UserCreditModel?> getUserCredits() async {
    try {
      final userId = SupabaseConfig.currentUserId;
      if (userId == null) return null;

      final response = await SupabaseConfig.from('user_credits')
          .select()
          .eq('user_id', userId)
          .maybeSingle();

      return response != null ? UserCreditModel.fromJson(response) : null;
    } catch (e) {
      return null;
    }
  }

  // Vérifier si l'utilisateur peut accéder à une épreuve
  static Future<bool> canAccessExam(String examPaperId) async {
    try {
      final userId = SupabaseConfig.currentUserId;
      if (userId == null) return false;

      // Vérifier l'abonnement actif
      final subscription = await getUserSubscription();
      if (subscription?.isActive == true) return true;

      // Vérifier les achats individuels
      final response = await SupabaseConfig.from('payments')
          .select()
          .eq('user_id', userId)
          .eq('exam_paper_id', examPaperId)
          .eq('status', 'completed')
          .limit(1);

      if ((response as List).isNotEmpty) return true;

      // Vérifier les crédits
      final credits = await getUserCredits();
      return credits?.hasCredits == true;
    } catch (e) {
      return false;
    }
  }

  // Initier un paiement CinetPay
  static Future<Map<String, dynamic>?> initiateCinetPayPayment({
    required String type,
    required int amount,
    String? examPaperId,
    required String description,
  }) async {
    try {
      final userId = SupabaseConfig.currentUserId;
      if (userId == null) throw Exception('User not authenticated');

      // Créer l'enregistrement de paiement
      final paymentId = DateTime.now().millisecondsSinceEpoch.toString();
      
      await SupabaseConfig.from('payments').insert({
        'id': paymentId,
        'user_id': userId,
        'exam_paper_id': examPaperId,
        'type': type,
        'amount': amount,
        'currency': 'XAF',
        'status': 'pending',
        'payment_method': 'cinetpay',
        'created_at': DateTime.now().toIso8601String(),
      });

      // Préparer les données pour CinetPay
      final transactionId = 'EP_$paymentId';
      final returnUrl = 'https://yourdomain.com/payment/return';
      final notifyUrl = 'https://yourdomain.com/payment/notify';

      final paymentData = {
        'apikey': _cinetPayApiKey,
        'site_id': _cinetPaySiteId,
        'transaction_id': transactionId,
        'amount': amount,
        'currency': 'XAF',
        'description': description,
        'return_url': returnUrl,
        'notify_url': notifyUrl,
        'customer_name': 'User',
        'customer_surname': userId,
        'customer_email': SupabaseConfig.currentUser?.email ?? '',
        'customer_phone_number': '',
        'customer_address': '',
        'customer_city': 'Yaoundé',
        'customer_country': 'CM',
        'customer_state': 'Centre',
        'customer_zip_code': '00000',
      };

      final response = await _dio.post(_cinetPayApiUrl, data: paymentData);
      
      if (response.statusCode == 200 && response.data['code'] == '201') {
        // Mettre à jour avec l'ID de transaction
        await SupabaseConfig.from('payments')
            .update({'transaction_id': transactionId})
            .eq('id', paymentId);

        return {
          'success': true,
          'payment_url': response.data['data']['payment_url'],
          'payment_id': paymentId,
        };
      }

      throw Exception('CinetPay payment initiation failed');
    } catch (e) {
      throw Exception('Erreur lors de l\'initiation du paiement: $e');
    }
  }

  // Initier un paiement Stripe (simplifié)
  static Future<Map<String, dynamic>?> initiateStripePayment({
    required String type,
    required int amount,
    String? examPaperId,
    required String description,
  }) async {
    try {
      final userId = SupabaseConfig.currentUserId;
      if (userId == null) throw Exception('User not authenticated');

      // Pour une implémentation complète, utilisez stripe_flutter
      // Ici nous créons juste l'enregistrement de paiement
      final paymentId = DateTime.now().millisecondsSinceEpoch.toString();
      
      await SupabaseConfig.from('payments').insert({
        'id': paymentId,
        'user_id': userId,
        'exam_paper_id': examPaperId,
        'type': type,
        'amount': amount,
        'currency': 'XAF',
        'status': 'pending',
        'payment_method': 'stripe',
        'created_at': DateTime.now().toIso8601String(),
      });

      // Simuler une URL de paiement Stripe
      return {
        'success': true,
        'payment_url': 'https://checkout.stripe.com/session/stripe_$paymentId',
        'payment_id': paymentId,
      };
    } catch (e) {
      throw Exception('Erreur lors de l\'initiation du paiement Stripe: $e');
    }
  }

  // Confirmer un paiement
  static Future<bool> confirmPayment(String paymentId) async {
    try {
      await SupabaseConfig.from('payments')
          .update({
            'status': 'completed',
            'completed_at': DateTime.now().toIso8601String(),
          })
          .eq('id', paymentId);

      // Mettre à jour les crédits ou abonnement selon le type
      final payment = await SupabaseConfig.from('payments')
          .select()
          .eq('id', paymentId)
          .single();

      await _updateUserAccess(PaymentModel.fromJson(payment));
      return true;
    } catch (e) {
      return false;
    }
  }

  // Mettre à jour l'accès utilisateur après paiement
  static Future<void> _updateUserAccess(PaymentModel payment) async {
    final userId = payment.userId;

    switch (payment.type) {
      case 'monthly_subscription':
        // Créer ou étendre l'abonnement
        final endDate = DateTime.now().add(const Duration(days: 30));
        await SupabaseConfig.from('subscriptions').upsert({
          'user_id': userId,
          'type': 'monthly',
          'status': 'active',
          'start_date': DateTime.now().toIso8601String(),
          'end_date': endDate.toIso8601String(),
          'remaining_credits': -1, // Illimité
        });
        break;

      case 'package_10':
      case 'package_50':
        // Ajouter des crédits
        final credits = payment.type == 'package_10' ? 10 : 50;
        await _addUserCredits(userId, credits);
        break;

      case 'per_answer':
        // Marquer l'épreuve comme accessible
        if (payment.examPaperId != null) {
          await SupabaseConfig.from('user_purchases').insert({
            'user_id': userId,
            'exam_paper_id': payment.examPaperId,
            'purchase_date': DateTime.now().toIso8601String(),
          });
        }
        break;
    }
  }

  // Ajouter des crédits utilisateur
  static Future<void> _addUserCredits(String userId, int credits) async {
    final existing = await SupabaseConfig.from('user_credits')
        .select()
        .eq('user_id', userId)
        .maybeSingle();

    if (existing != null) {
      final currentCredits = existing['remaining_credits'] ?? 0;
      await SupabaseConfig.from('user_credits')
          .update({
            'total_credits': (existing['total_credits'] ?? 0) + credits,
            'remaining_credits': currentCredits + credits,
            'last_updated': DateTime.now().toIso8601String(),
          })
          .eq('user_id', userId);
    } else {
      await SupabaseConfig.from('user_credits').insert({
        'user_id': userId,
        'total_credits': credits,
        'used_credits': 0,
        'remaining_credits': credits,
        'last_updated': DateTime.now().toIso8601String(),
      });
    }
  }

  // Utiliser un crédit pour accéder à une épreuve
  static Future<bool> useCredit(String examPaperId) async {
    try {
      final userId = SupabaseConfig.currentUserId;
      if (userId == null) return false;

      final credits = await getUserCredits();
      if (credits == null || !credits.hasCredits) return false;

      // Décrémenter les crédits
      await SupabaseConfig.from('user_credits')
          .update({
            'used_credits': credits.usedCredits + 1,
            'remaining_credits': credits.remainingCredits - 1,
            'last_updated': DateTime.now().toIso8601String(),
          })
          .eq('user_id', userId);

      // Enregistrer l'accès
      await SupabaseConfig.from('user_purchases').insert({
        'user_id': userId,
        'exam_paper_id': examPaperId,
        'purchase_date': DateTime.now().toIso8601String(),
        'method': 'credit',
      });

      return true;
    } catch (e) {
      return false;
    }
  }

  // Ouvrir une URL de paiement
  static Future<void> openPaymentUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw Exception('Could not launch payment URL');
    }
  }

  // Obtenir l'historique des paiements
  static Future<List<PaymentModel>> getPaymentHistory() async {
    try {
      final userId = SupabaseConfig.currentUserId;
      if (userId == null) return [];

      final response = await SupabaseConfig.from('payments')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(50);

      return (response as List)
          .map((json) => PaymentModel.fromJson(json))
          .toList();
    } catch (e) {
      return [];
    }
  }
}