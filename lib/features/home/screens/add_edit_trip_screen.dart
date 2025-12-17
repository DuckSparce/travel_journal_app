import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:travel_journal/core/theme/app_theme.dart';
import 'package:travel_journal/core/widgets/custom_text_field.dart';
import 'package:travel_journal/core/widgets/primary_button.dart';
import 'package:travel_journal/features/home/models/trip.dart';
import 'package:travel_journal/features/home/providers/trip_provider.dart';
import 'package:travel_journal/features/home/repositories/trip_repository.dart';

class AddEditTripScreen extends StatefulWidget {
  final Trip? trip;

  const AddEditTripScreen({super.key, this.trip});

  @override
  State<AddEditTripScreen> createState() => _AddEditTripScreenState();
}

class _AddEditTripScreenState extends State<AddEditTripScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;
  final _customTagController = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  bool _isLoading = false;
  late List<String> _selectedTags;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.trip?.title ?? '');
    _descController = TextEditingController(text: widget.trip?.description ?? '');
    _startDate = widget.trip?.startDate;
    _endDate = widget.trip?.endDate;
    _selectedTags = List.from(widget.trip?.tags ?? []);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _customTagController.dispose();
    super.dispose();
  }

  bool get _isEditing => widget.trip != null;

  Future<void> _pickDateRange() async {
    final initialDateRange = (_startDate != null && _endDate != null)
        ? DateTimeRange(start: _startDate!, end: _endDate!)
        : null;

    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: initialDateRange,
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: AppColors.primaryPurpleDark,
            colorScheme: const ColorScheme.light(primary: AppColors.primaryPurpleDark),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  void _addTag(String tag) {
    if (tag.isNotEmpty && !_selectedTags.contains(tag)) {
      setState(() {
        _selectedTags.add(tag);
      });
    }
    _customTagController.clear();
  }

  void _removeTag(String tag) {
    setState(() {
      _selectedTags.remove(tag);
    });
  }

  Future<void> _saveTrip() async {
    if (!_formKey.currentState!.validate()) return;
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Оберіть дати подорожі')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final provider = context.read<TripProvider>();

      if (_isEditing) {
        final updatedTrip = Trip(
          id: widget.trip!.id,
          userId: user.uid,
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          startDate: _startDate!,
          endDate: _endDate!,
          tags: _selectedTags,
          checkpoints: widget.trip!.checkpoints, 
        );
        await provider.updateTrip(updatedTrip);
      } else {
        final newTrip = Trip(
          userId: user.uid,
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          startDate: _startDate!,
          endDate: _endDate!,
          tags: _selectedTags,
          checkpoints: [],
        );
        
        await TripRepository().addTrip(newTrip); 
      }

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Помилка: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    String dateText = 'Оберіть дати';
    if (_startDate != null && _endDate != null) {
      dateText =
          '${DateFormat('dd/MM').format(_startDate!)} - ${DateFormat('dd/MM/yyyy').format(_endDate!)}';
    }

    final existingTags = context.read<TripProvider>().allUserTags;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Редагувати подорож' : 'Нова подорож'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primaryPurpleLight,
                AppColors.primaryPurpleDark
              ],
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isEditing ? 'Змініть деталі' : 'Створіть нову історію',
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 24),
                    CustomTextField(
                      controller: _titleController,
                      hintText: 'Назва подорожі (напр. Карпати)',
                      icon: Icons.map,
                      validator: (v) => v!.isEmpty ? 'Введіть назву' : null,
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: _pickDateRange,
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 18),
                        decoration: BoxDecoration(
                          color: AppColors.lightGray,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today,
                                color: AppColors.secondaryText),
                            const SizedBox(width: 12),
                            Text(
                              dateText,
                              style: TextStyle(
                                color: _startDate == null
                                    ? AppColors.secondaryText
                                    : AppColors.primaryText,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: 'Опис подорожі (необов\'язково)...',
                        hintStyle:
                            const TextStyle(color: AppColors.secondaryText),
                        filled: true,
                        fillColor: AppColors.lightGray,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Теги:',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    if (_selectedTags.isNotEmpty)
                      Wrap(
                        spacing: 8.0,
                        runSpacing: 4.0,
                        children: _selectedTags.map((tag) {
                          return Chip(
                            label: Text(tag),
                            backgroundColor: AppColors.accentYellowLight,
                            deleteIcon: const Icon(Icons.close, size: 18),
                            onDeleted: () => _removeTag(tag),
                          );
                        }).toList(),
                      ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: _customTagController,
                            hintText: 'Додати свій тег...',
                            icon: Icons.tag,
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () =>
                              _addTag(_customTagController.text.trim()),
                          icon: const Icon(Icons.add_circle,
                              color: AppColors.primaryPurpleDark, size: 32),
                        ),
                      ],
                    ),
                    if (existingTags.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      const Text(
                        'Ваші попередні теги:',
                        style: TextStyle(
                            color: AppColors.secondaryText, fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8.0,
                        runSpacing: 4.0,
                        children: existingTags
                            .where((tag) => !_selectedTags.contains(tag))
                            .map((tag) {
                          return ActionChip(
                            label: Text(tag),
                            onPressed: () => _addTag(tag),
                            backgroundColor: AppColors.lightGray,
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 32),
                    PrimaryButton(
                      text: _isEditing ? 'Зберегти зміни' : 'Створити',
                      onPressed: _saveTrip,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}