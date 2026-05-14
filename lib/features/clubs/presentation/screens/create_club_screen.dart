import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ketabna/core/constants/app_constants.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/services/premium_trial_service.dart';
import 'package:ketabna/core/theme/app_theme.dart';
import 'package:ketabna/core/utils/image_compression.dart';
import 'package:ketabna/core/widgets/detail_screen_app_bar.dart';
import 'package:ketabna/core/widgets/form_field_label.dart';
import 'package:ketabna/core/widgets/form_image_upload_slot.dart';
import 'package:ketabna/core/widgets/form_section_header.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/clubs/data/repositories/clubs_repository.dart';
import 'package:ketabna/features/clubs/presentation/providers/clubs_provider.dart';

class CreateClubScreen extends ConsumerStatefulWidget {
  const CreateClubScreen({super.key});

  @override
  ConsumerState<CreateClubScreen> createState() => _CreateClubScreenState();
}

class _CreateClubScreenState extends ConsumerState<CreateClubScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _bookTitleController = TextEditingController();

  XFile? _coverFile;
  String _clubType = 'genre'; // 'genre' or 'book'
  String? _selectedGenre;
  String _selectedLanguage = 'Both';
  bool _isPrivate = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _bookTitleController.dispose();
    super.dispose();
  }

  Future<void> _pickCoverImage() async {
    try {
      final picker = ImagePicker();
      final source = await showModalBottomSheet<ImageSource>(
        context: context,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (context) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Gallery'),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Camera'),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
            ],
          ),
        ),
      );

      if (source == null || !mounted) return;

      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _coverFile = image;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking image: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  Future<void> _handleCreateClub() async {
    if (!_formKey.currentState!.validate()) return;

    // Additional validation
    if (_clubType == 'genre' && _selectedGenre == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a genre')),
      );
      return;
    }

    if (_clubType == 'book' && _bookTitleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a book title')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = ref.read(currentUserProvider);
      if (user == null) throw Exception('User not authenticated');

      final repository = ref.read(clubsRepositoryProvider);

      // Create club first to get ID
      String? coverURL;
      
      // Upload cover if provided
      if (_coverFile != null) {
        final compressed = await compressImageForUpload(File(_coverFile!.path));
        if (compressed != null) {
          try {
            final bytes = await compressed.readAsBytes();
            // Create temporary club ID for storage path
            final tempId = DateTime.now().millisecondsSinceEpoch.toString();
            coverURL = await repository.uploadClubCover(
              clubId: tempId,
              bytes: bytes,
            );
          } finally {
            if (compressed.path != _coverFile!.path) {
              try {
                await compressed.delete();
              } catch (_) {}
            }
          }
        }
      }

      // Create the club
      await repository.createClub(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        coverImageURL: coverURL,
        creatorId: user.uid,
        bookTitle: _clubType == 'book' ? _bookTitleController.text.trim() : null,
        genre: _clubType == 'genre' ? _selectedGenre : null,
        language: _selectedLanguage,
        isPrivate: _isPrivate,
      );
      final userData = ref.read(currentUserDataProvider).valueOrNull;
      if (userData?.isTrial == true && userData?.trialActivatedAt != null) {
        await ref.read(premiumTrialServiceProvider).logTrialFeatureUsed(
              feature: 'create_club',
              activatedAt: userData!.trialActivatedAt!,
            );
      }

      if (mounted) {
        // Refresh clubs list
        ref.invalidate(publicClubsProvider);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Club created successfully!'),
            backgroundColor: Theme.of(context).colorScheme.tertiary,
          ),
        );
        // Go back to clubs list
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating club: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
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
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: buildDetailScreenAppBar(
        context,
        title: t.createClubScreenTitle,
        onBackPressed: _isLoading ? null : () => context.pop(),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24.0),
          children: [
            LabeledFormField(
              label: t.createClubCoverHelper,
              child: Center(
                child: FormImageUploadSlot(
                  onTap: _isLoading ? null : _pickCoverImage,
                  enabled: !_isLoading,
                  image: _coverFile != null
                      ? Image.file(
                          File(_coverFile!.path),
                          fit: BoxFit.cover,
                          width: FormImageUploadSlot.defaultWidth,
                          height: FormImageUploadSlot.defaultHeight,
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Club Name
            LabeledFormField(
              label: t.createClubFormClubNameLabel,
              isRequired: true,
              child: TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: t.createClubHintClubName,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Club name is required';
                  }
                  if (value.trim().length < 3) {
                    return 'Name must be at least 3 characters';
                  }
                  return null;
                },
                textCapitalization: TextCapitalization.words,
              ),
            ),
            const SizedBox(height: 16),

            // Description
            LabeledFormField(
              label: t.createClubFormDescriptionLabel,
              isRequired: true,
              child: TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  hintText: t.createClubHintDescription,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  alignLabelWithHint: true,
                ),
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Description is required';
                  }
                  if (value.trim().length < 10) {
                    return 'Description must be at least 10 characters';
                  }
                  return null;
                },
                textCapitalization: TextCapitalization.sentences,
              ),
            ),

            // Club Type Selection
            FormSectionHeader(title: t.createClubFormClubFocusLabel),
            Row(
              children: [
                Expanded(
                  child: FilterChip(
                    label: Text(t.createClubFocusGenreBased),
                    selected: _clubType == 'genre',
                    onSelected: (selected) {
                      setState(() {
                        _clubType = 'genre';
                        _bookTitleController.clear();
                      });
                    },
                    showCheckmark: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilterChip(
                    label: Text(t.createClubFocusBookSpecific),
                    selected: _clubType == 'book',
                    onSelected: (selected) {
                      setState(() {
                        _clubType = 'book';
                        _selectedGenre = null;
                      });
                    },
                    showCheckmark: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Conditional: Genre or Book Title
            if (_clubType == 'genre')
              LabeledFormField(
                label: t.genres,
                isRequired: true,
                child: DropdownButtonFormField<String>(
                  value: _selectedGenre,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                  ),
                  items: AppConstants.bookGenres.map(
                    (genre) => DropdownMenuItem(
                      value: genre,
                      child: Text(t.genreOptionLabel(genre)),
                    ),
                  ).toList(),
                  onChanged: (value) => setState(() => _selectedGenre = value),
                ),
              )
            else
              LabeledFormField(
                label: t.createClubFormBookTitleLabel,
                isRequired: true,
                child: TextFormField(
                  controller: _bookTitleController,
                  decoration: InputDecoration(
                    hintText: t.createClubHintBookTitle,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                  ),
                  textCapitalization: TextCapitalization.words,
                ),
              ),
            const SizedBox(height: 16),

            // Language Selection
            LabeledFormField(
              label: t.clubLanguageFieldLabel,
              isRequired: true,
              child: DropdownButtonFormField<String>(
                value: _selectedLanguage,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                ),
                items: AppConstants.clubLanguages.map(
                  (lang) => DropdownMenuItem(
                    value: lang,
                    child: Text(t.clubLanguageOptionLabel(lang)),
                  ),
                ).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedLanguage = value);
                  }
                },
              ),
            ),
            const SizedBox(height: 24),

            // Privacy Toggle
            Card(
              elevation: 0,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: SwitchListTile(
                title: Text(t.createClubPrivateLabel),
                subtitle: Text(
                  _isPrivate
                      ? t.createClubPrivateSubtitle
                      : t.createClubPublicSubtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                value: _isPrivate,
                onChanged: (value) => setState(() => _isPrivate = value),
                secondary: Icon(
                  _isPrivate ? Icons.lock_outlined : Icons.public_outlined,
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Create Button
            ElevatedButton(
              onPressed: _isLoading ? null : _handleCreateClub,
              child: _isLoading
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(t.createClubSubmitLabel),
            ),
          ],
        ),
      ),
    );
  }
}
