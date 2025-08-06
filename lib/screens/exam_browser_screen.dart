import 'package:flutter/material.dart';
import 'package:epreuvecamer/services/exam_service.dart';
import 'package:epreuvecamer/models/exam_paper_model.dart';
import 'package:epreuvecamer/widgets/exam_card.dart';

class ExamBrowserScreen extends StatefulWidget {
  final String? initialSystem;

  const ExamBrowserScreen({super.key, this.initialSystem});

  @override
  State<ExamBrowserScreen> createState() => _ExamBrowserScreenState();
}

class _ExamBrowserScreenState extends State<ExamBrowserScreen> {
  final _searchController = TextEditingController();
  List<ExamPaperModel> _examPapers = [];
  List<SubjectModel> _subjects = [];
  bool _isLoading = true;
  bool _isSearching = false;

  String? _selectedSystem;
  String? _selectedEducationLevel;
  String? _selectedSubject;
  int? _selectedYear;

  final Map<String, String> _educationLevels = {
    'bepc': 'BEPC',
    'probatoire': 'Probatoire',
    'bac': 'BAC',
    'gce_o_level': 'GCE O Level',
    'gce_a_level': 'GCE A Level',
  };

  @override
  void initState() {
    super.initState();
    _selectedSystem = widget.initialSystem;
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final papers = await ExamService.getExamPapers(
        system: _selectedSystem,
        educationLevel: _selectedEducationLevel,
        subjectId: _selectedSubject,
        year: _selectedYear,
      );
      final subjects = await ExamService.getSubjects(system: _selectedSystem);

      setState(() {
        _examPapers = papers;
        _subjects = subjects;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  Future<void> _search() async {
    if (_searchController.text.trim().isEmpty) {
      _loadData();
      return;
    }

    setState(() => _isSearching = true);
    try {
      final results = await ExamService.searchExamPapers(_searchController.text.trim());
      setState(() {
        _examPapers = results;
        _isSearching = false;
      });
    } catch (e) {
      setState(() => _isSearching = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  void _clearFilters() {
    setState(() {
      _selectedSystem = null;
      _selectedEducationLevel = null;
      _selectedSubject = null;
      _selectedYear = null;
      _searchController.clear();
    });
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Épreuves'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SearchBar(
              controller: _searchController,
              hintText: 'Rechercher une épreuve...',
              leading: const Icon(Icons.search),
              trailing: [
                if (_searchController.text.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      _loadData();
                    },
                  ),
              ],
              onSubmitted: (_) => _search(),
            ),
          ),
          if (_hasActiveFilters()) _buildActiveFilters(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _examPapers.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text('Aucune épreuve trouvée'),
                            SizedBox(height: 8),
                            Text(
                              'Essayez de modifier vos critères de recherche',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadData,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16.0),
                          itemCount: _examPapers.length,
                          itemBuilder: (context, index) => Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: ExamCard(examPaper: _examPapers[index]),
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  bool _hasActiveFilters() {
    return _selectedSystem != null ||
        _selectedEducationLevel != null ||
        _selectedSubject != null ||
        _selectedYear != null;
  }

  Widget _buildActiveFilters() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      height: 40,
      child: Row(
        children: [
          const Text('Filtres: '),
          Expanded(
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                if (_selectedSystem != null)
                  _FilterChip(
                    label: _selectedSystem == 'francophone' ? 'Francophone' : 'Anglophone',
                    onDeleted: () => setState(() => _selectedSystem = null),
                  ),
                if (_selectedEducationLevel != null)
                  _FilterChip(
                    label: _educationLevels[_selectedEducationLevel]!,
                    onDeleted: () => setState(() => _selectedEducationLevel = null),
                  ),
                if (_selectedSubject != null)
                  _FilterChip(
                    label: _subjects.firstWhere((s) => s.id == _selectedSubject).name,
                    onDeleted: () => setState(() => _selectedSubject = null),
                  ),
                if (_selectedYear != null)
                  _FilterChip(
                    label: _selectedYear.toString(),
                    onDeleted: () => setState(() => _selectedYear = null),
                  ),
              ],
            ),
          ),
          TextButton(
            onPressed: _clearFilters,
            child: const Text('Effacer'),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: _FilterBottomSheet(
          selectedSystem: _selectedSystem,
          selectedEducationLevel: _selectedEducationLevel,
          selectedSubject: _selectedSubject,
          selectedYear: _selectedYear,
          subjects: _subjects,
          onFiltersChanged: (system, level, subject, year) {
            setState(() {
              _selectedSystem = system;
              _selectedEducationLevel = level;
              _selectedSubject = subject;
              _selectedYear = year;
            });
            _loadData();
          },
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final VoidCallback onDeleted;

  const _FilterChip({required this.label, required this.onDeleted});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: Chip(
        label: Text(label),
        deleteIcon: const Icon(Icons.close, size: 16),
        onDeleted: onDeleted,
      ),
    );
  }
}

class _FilterBottomSheet extends StatefulWidget {
  final String? selectedSystem;
  final String? selectedEducationLevel;
  final String? selectedSubject;
  final int? selectedYear;
  final List<SubjectModel> subjects;
  final Function(String?, String?, String?, int?) onFiltersChanged;

  const _FilterBottomSheet({
    required this.selectedSystem,
    required this.selectedEducationLevel,
    required this.selectedSubject,
    required this.selectedYear,
    required this.subjects,
    required this.onFiltersChanged,
  });

  @override
  State<_FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<_FilterBottomSheet> {
  String? _system;
  String? _educationLevel;
  String? _subject;
  int? _year;

  final Map<String, String> _educationLevels = {
    'bepc': 'BEPC',
    'probatoire': 'Probatoire',
    'bac': 'BAC',
    'gce_o_level': 'GCE O Level',
    'gce_a_level': 'GCE A Level',
  };

  @override
  void initState() {
    super.initState();
    _system = widget.selectedSystem;
    _educationLevel = widget.selectedEducationLevel;
    _subject = widget.selectedSubject;
    _year = widget.selectedYear;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Filtres', style: Theme.of(context).textTheme.titleLarge),
              TextButton(
                onPressed: () {
                  setState(() {
                    _system = null;
                    _educationLevel = null;
                    _subject = null;
                    _year = null;
                  });
                },
                child: const Text('Réinitialiser'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _system,
            decoration: const InputDecoration(
              labelText: 'Système éducatif',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: 'francophone', child: Text('Francophone')),
              DropdownMenuItem(value: 'anglophone', child: Text('Anglophone')),
            ],
            onChanged: (value) => setState(() => _system = value),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _educationLevel,
            decoration: const InputDecoration(
              labelText: 'Niveau d\'étude',
              border: OutlineInputBorder(),
            ),
            items: _educationLevels.entries
                .where((entry) => _system == null ||
                    (_system == 'francophone' ? !entry.key.startsWith('gce') : entry.key.startsWith('gce')))
                .map((entry) => DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value),
                    ))
                .toList(),
            onChanged: (value) => setState(() => _educationLevel = value),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _subject,
            decoration: const InputDecoration(
              labelText: 'Matière',
              border: OutlineInputBorder(),
            ),
            items: widget.subjects
                .where((subject) => _system == null || subject.system == _system)
                .map((subject) => DropdownMenuItem(
                      value: subject.id,
                      child: Text(subject.name),
                    ))
                .toList(),
            onChanged: (value) => setState(() => _subject = value),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            value: _year,
            decoration: const InputDecoration(
              labelText: 'Année',
              border: OutlineInputBorder(),
            ),
            items: List.generate(15, (index) => 2024 - index)
                .map((year) => DropdownMenuItem(
                      value: year,
                      child: Text(year.toString()),
                    ))
                .toList(),
            onChanged: (value) => setState(() => _year = value),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                widget.onFiltersChanged(_system, _educationLevel, _subject, _year);
                Navigator.of(context).pop();
              },
              child: const Text('Appliquer les filtres'),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}