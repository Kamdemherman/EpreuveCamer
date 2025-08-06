import 'package:flutter/material.dart';
import 'package:epreuvecamer/services/auth_service.dart';
import 'package:epreuvecamer/screens/home_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  final bool isNewUser;

  const ProfileSetupScreen({
    super.key,
    this.isNewUser = false,
  });

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  bool _isLoading = false;

  String? _selectedEducationLevel;
  String? _selectedSpecialty;
  String _selectedSystemPreference = 'francophone';

  final List<String> _educationLevels = [
    'Primaire',
    'Secondaire premier cycle (6e à 3e)',
    'Secondaire second cycle (2nde à Tle)',
    'Supérieur',
    'Autre',
  ];

  final Map<String, List<String>> _specialties = {
    'francophone': [
      'Scientifique (C, D, E)',
      'Littéraire (A, B)',
      'Technique (F, G, Ti)',
      'Autre',
    ],
    'anglophone': [
      'Sciences (Biology, Chemistry, Physics, Mathematics)',
      'Arts (Literature, History, Geography)',
      'Commercial (Accounting, Economics)',
      'Technical (Technical Drawing, Workshop Technology)',
      'Autre',
    ],
  };

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await AuthService.updateUserProfile(
        fullName: _nameController.text.trim(),
        educationLevel: _selectedEducationLevel,
        specialty: _selectedSpecialty,
        systemPreference: _selectedSystemPreference,
      );

      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isNewUser ? 'Finaliser votre profil' : 'Configurer le profil'),
        centerTitle: true,
        automaticallyImplyLeading: !widget.isNewUser,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.isNewUser) ...[
                  Icon(
                    Icons.person_add,
                    size: 80,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Bienvenue !',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Complétez votre profil pour une expérience personnalisée',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                ],
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nom complet',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return 'Veuillez saisir votre nom complet';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                Text(
                  'Système d\'enseignement',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text('Francophone'),
                        value: 'francophone',
                        groupValue: _selectedSystemPreference,
                        onChanged: (value) {
                          setState(() {
                            _selectedSystemPreference = value!;
                            _selectedSpecialty = null; // Reset specialty
                          });
                        },
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text('Anglophone'),
                        value: 'anglophone',
                        groupValue: _selectedSystemPreference,
                        onChanged: (value) {
                          setState(() {
                            _selectedSystemPreference = value!;
                            _selectedSpecialty = null; // Reset specialty
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                DropdownButtonFormField<String>(
                  value: _selectedEducationLevel,
                  decoration: const InputDecoration(
                    labelText: 'Niveau d\'études',
                    prefixIcon: Icon(Icons.school_outlined),
                    border: OutlineInputBorder(),
                  ),
                  items: _educationLevels.map((level) {
                    return DropdownMenuItem(
                      value: level,
                      child: Text(level),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedEducationLevel = value);
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Veuillez sélectionner votre niveau d\'études';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                DropdownButtonFormField<String>(
                  value: _selectedSpecialty,
                  decoration: const InputDecoration(
                    labelText: 'Filière/Spécialité',
                    prefixIcon: Icon(Icons.category_outlined),
                    border: OutlineInputBorder(),
                  ),
                  items: _specialties[_selectedSystemPreference]?.map((specialty) {
                    return DropdownMenuItem(
                      value: specialty,
                      child: Text(specialty),
                    );
                  }).toList() ?? [],
                  onChanged: (value) {
                    setState(() => _selectedSpecialty = value);
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Veuillez sélectionner votre filière';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                FilledButton(
                  onPressed: _isLoading ? null : _saveProfile,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(widget.isNewUser ? 'Commencer' : 'Enregistrer'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}