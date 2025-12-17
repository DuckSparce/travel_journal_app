import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:travel_journal/core/theme/app_theme.dart';
import 'package:travel_journal/core/widgets/custom_text_field.dart';
import 'package:travel_journal/core/widgets/primary_button.dart';
import 'package:travel_journal/features/home/models/checkpoint.dart';
import 'package:travel_journal/features/home/repositories/trip_repository.dart';
import 'package:travel_journal/features/home/screens/map_location_picker_screen.dart';
import 'package:travel_journal/core/utils/view_utils.dart';

class AddEditCheckpointScreen extends StatefulWidget {
  final String tripId;
  final Checkpoint? checkpoint;

  const AddEditCheckpointScreen({
    super.key,
    required this.tripId,
    this.checkpoint,
  });

  @override
  State<AddEditCheckpointScreen> createState() =>
      _AddEditCheckpointScreenState();
}

class _AddEditCheckpointScreenState extends State<AddEditCheckpointScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _noteController;

  LatLng? _selectedLocation;

  List<String> _existingPhotoUrls = [];
  final List<String> _newImagePaths = [];
  final List<String> _photosToDelete = [];

  bool _isLoading = false;

  final TripRepository _repository = TripRepository();
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.checkpoint?.title ?? '',
    );
    _noteController = TextEditingController(
      text: widget.checkpoint?.note ?? '',
    );

    if (widget.checkpoint != null) {
      _existingPhotoUrls = List.from(widget.checkpoint!.photos);
      if (widget.checkpoint!.coordinates != null) {
        _selectedLocation = LatLng(
          widget.checkpoint!.coordinates!.latitude,
          widget.checkpoint!.coordinates!.longitude,
        );
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  bool get _isEditing => widget.checkpoint != null;

  Future<void> _pickLocation() async {
    final result = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(builder: (context) => const MapLocationPickerScreen()),
    );

    if (result != null) {
      setState(() {
        _selectedLocation = result;
      });
    }
  }

  Future<void> _pickImages() async {
    final List<XFile> images = await _picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        _newImagePaths.addAll(images.map((e) => e.path));
      });
    }
  }

  void _removeNewPhoto(int index) {
    setState(() {
      _newImagePaths.removeAt(index);
    });
  }

  void _removeExistingPhoto(int index) {
    setState(() {
      final url = _existingPhotoUrls[index];
      _existingPhotoUrls.removeAt(index);
      _photosToDelete.add(url);
    });
  }

  Future<void> _saveCheckpoint() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      List<String> uploadedNewUrls = [];
      for (String path in _newImagePaths) {
        final url = await _repository.uploadImage(path, user.uid);
        uploadedNewUrls.add(url);
      }

      final finalPhotoList = [..._existingPhotoUrls, ...uploadedNewUrls];

      final newCheckpoint = Checkpoint(
        id: widget.checkpoint?.id,
        tripId: widget.tripId,
        title: _titleController.text.trim(),
        note: _noteController.text.trim(),
        coordinates: _selectedLocation != null
            ? GeoPoint(
                _selectedLocation!.latitude,
                _selectedLocation!.longitude,
              )
            : null,
        photos: finalPhotoList,
      );

      if (mounted) {
        Navigator.pop(context, newCheckpoint);
      }
    } catch (e) {
      if (mounted) ViewUtils.showSnackBar(context, 'Невідома помилка: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Видалити чекпойнт?'),
        content: const Text('Цю дію неможливо скасувати.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Скасувати'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context, 'delete');
            },
            child: const Text('Видалити', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing
              ? (widget.checkpoint?.title ?? 'Редагування')
              : 'Новий чекпойнт',
        ),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.white),
              onPressed: _confirmDelete,
            ),
        ],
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
                    CustomTextField(
                      controller: _titleController,
                      hintText: 'Назва місця (напр. Озеро)',
                      icon: Icons.place,
                      validator: (v) => v!.isEmpty ? 'Введіть назву' : null,
                    ),
                    const SizedBox(height: 16),

                    InkWell(
                      onTap: _pickLocation,
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 20,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.lightGray,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.map,
                              color: AppColors.primaryPurpleDark,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _selectedLocation == null
                                    ? 'Обрати на карті'
                                    : '${_selectedLocation!.latitude.toStringAsFixed(4)}, ${_selectedLocation!.longitude.toStringAsFixed(4)}',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: _selectedLocation == null
                                      ? AppColors.secondaryText
                                      : AppColors.primaryText,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: AppColors.secondaryText,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _noteController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Нотатки...',
                        hintStyle: const TextStyle(
                          color: AppColors.secondaryText,
                        ),
                        filled: true,
                        fillColor: AppColors.lightGray,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    Row(
                      children: [
                        const Text(
                          'Фотографії:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: _pickImages,
                          icon: const Icon(Icons.add_a_photo),
                        ),
                      ],
                    ),

                    if (_existingPhotoUrls.isNotEmpty ||
                        _newImagePaths.isNotEmpty)
                      SizedBox(
                        height: 110,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            ..._existingPhotoUrls.asMap().entries.map((entry) {
                              return _buildPhotoItem(
                                imageProvider: NetworkImage(entry.value),
                                onDelete: () => _removeExistingPhoto(entry.key),
                              );
                            }),
                            ..._newImagePaths.asMap().entries.map((entry) {
                              return _buildPhotoItem(
                                imageProvider: FileImage(File(entry.value)),
                                onDelete: () => _removeNewPhoto(entry.key),
                              );
                            }),
                          ],
                        ),
                      ),

                    const SizedBox(height: 32),
                    PrimaryButton(
                      text: _isEditing ? 'Зберегти зміни' : 'Додати',
                      onPressed: _saveCheckpoint,
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildPhotoItem({
    required ImageProvider imageProvider,
    required VoidCallback onDelete,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 12.0, top: 8.0),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image(
              image: imageProvider,
              width: 100,
              height: 100,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: -8,
            right: -8,
            child: GestureDetector(
              onTap: onDelete,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, size: 14, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
