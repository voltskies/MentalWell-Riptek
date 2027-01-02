import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_colors.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const _nameKey = 'profile_name';
  static const _descriptionKey = 'profile_description';
  static const _photoPathKey = 'profile_photo_path';

  String _name = 'Rossa';
  String _description = 'Your wellness journey';
  String? _photoPath;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final preferences = await SharedPreferences.getInstance();
    final photoPath = preferences.getString(_photoPathKey);
    final photoExists = photoPath != null && await File(photoPath).exists();

    if (!mounted) return;
    setState(() {
      _name = preferences.getString(_nameKey) ?? _name;
      _description = preferences.getString(_descriptionKey) ?? _description;
      _photoPath = photoExists ? photoPath : null;
    });

    if (photoPath != null && !photoExists) {
      await preferences.remove(_photoPathKey);
    }
  }

  Future<void> _editProfile() async {
    final nameController = TextEditingController(text: _name);
    final descriptionController = TextEditingController(text: _description);
    final formKey = GlobalKey<FormState>();

    final details = await showDialog<_ProfileDetails>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit profile'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                autofocus: true,
                maxLength: 40,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter your name'
                    : null,
              ),
              TextFormField(
                controller: descriptionController,
                maxLength: 80,
                decoration: const InputDecoration(labelText: 'About me'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(
                context,
                _ProfileDetails(
                  name: nameController.text.trim(),
                  description: descriptionController.text.trim(),
                ),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    nameController.dispose();
    descriptionController.dispose();

    if (!mounted || details == null) return;
    setState(() {
      _name = details.name;
      _description = details.description;
    });

    final preferences = await SharedPreferences.getInstance();
    final nameSaved = await preferences.setString(_nameKey, details.name);
    final descriptionSaved = await preferences.setString(
      _descriptionKey,
      details.description,
    );
    if ((!nameSaved || !descriptionSaved) && mounted) {
      _showMessage('Could not save profile changes.');
    }
  }

  Future<void> _pickProfilePhoto() async {
    try {
      final selectedPhoto = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
      );
      if (selectedPhoto == null) return;

      final appDirectory = await getApplicationDocumentsDirectory();
      final photosDirectory = Directory(
        '${appDirectory.path}${Platform.pathSeparator}profile_photos',
      );
      await photosDirectory.create(recursive: true);

      final extension = selectedPhoto.path.contains('.')
          ? selectedPhoto.path.substring(selectedPhoto.path.lastIndexOf('.'))
          : '';
      final savedPhoto = File(
        '${photosDirectory.path}${Platform.pathSeparator}'
        'profile_${DateTime.now().microsecondsSinceEpoch}$extension',
      );
      await File(selectedPhoto.path).copy(savedPhoto.path);

      final preferences = await SharedPreferences.getInstance();
      final photoSaved = await preferences.setString(
        _photoPathKey,
        savedPhoto.path,
      );
      if (!photoSaved) {
        if (mounted) _showMessage('Could not save the selected photo.');
        return;
      }

      if (!mounted) return;
      setState(() => _photoPath = savedPhoto.path);
    } on PlatformException {
      _showMessage('Could not open the photo gallery.');
    } on FileSystemException {
      _showMessage('Could not save the selected photo.');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.backgroundTop, AppColors.background],
          stops: [0, 0.42],
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            const Text(
              'My Profile',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: AppColors.primaryLight,
                        backgroundImage: _photoPath == null
                            ? null
                            : FileImage(File(_photoPath!)),
                        child: _photoPath == null
                            ? const Icon(
                                Icons.person_rounded,
                                color: AppColors.primary,
                                size: 32,
                              )
                            : null,
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            tooltip: 'Change profile photo',
                            onPressed: _pickProfilePhoto,
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(
                              Icons.camera_alt_rounded,
                              size: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _description.isEmpty ? ' ' : _description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Edit profile',
                    onPressed: _editProfile,
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0F1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.favorite_border_rounded,
                    color: Color(0xFFE56D7A),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Your wellbeing matters',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'If things feel difficult, consider reaching out to someone you trust.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                        TextButton(
                          onPressed: () => showDialog<void>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('You deserve support'),
                              content: const Text(
                                'Consider contacting someone you trust or a local mental health professional.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Close'),
                                ),
                              ],
                            ),
                          ),
                          child: const Text('View support options'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Preferences',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _ProfileOption(
              icon: Icons.notifications_none_rounded,
              title: 'Reminders',
              subtitle: 'Make time for a daily check-in',
            ),
            _ProfileOption(
              icon: Icons.lock_outline_rounded,
              title: 'Privacy',
              subtitle: 'Your reflections are personal',
            ),
            _ProfileOption(
              icon: Icons.help_outline_rounded,
              title: 'Help and support',
              subtitle: 'Find answers and support',
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileDetails {
  const _ProfileDetails({required this.name, required this.description});

  final String name;
  final String description;
}

class _ProfileOption extends StatelessWidget {
  const _ProfileOption({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
      ),
    );
  }
}
