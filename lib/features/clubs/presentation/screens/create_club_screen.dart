import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ketabna/core/constants/app_constants.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/services/premium_trial_service.dart';
import 'package:ketabna/core/utils/image_compression.dart';
import 'package:ketabna/core/widgets/language_switcher.dart';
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
      appBar: AppBar(
        title: const Text('Create Book Club'),
        actions: const [LanguageSwitcher()],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24.0),
          children: [
            // Cover Image Section
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 160,
                    height: 200,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outline,
                        width: 2,
                      ),
                      image: _coverFile != null
                          ? DecorationImage(
                              image: FileImage(File(_coverFile!.path)),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: _coverFile == null
                        ? Icon(
                            Icons.groups,
                            size: 80,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          )
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        onPressed: _pickCoverImage,
                        icon: Icon(
                          _coverFile == null ? Icons.add_a_photo : Icons.edit,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                        tooltip: 'Add cover image',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Cover image (optional)',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 32),

            // Club Name
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Club Name *',
                hintText: 'e.g., Mystery Lovers Club',
                prefixIcon: const Icon(Icons.groups_outlined),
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
            const SizedBox(height: 16),

            // Description
            TextFormField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: 'Description *',
                hintText: 'Tell members what this club is about...',
                prefixIcon: const Icon(Icons.description_outlined),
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
            const SizedBox(height: 24),

            // Club Type Selection
            Text(
              'Club Focus',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilterChip(
                    label: const Text('Genre-based'),
                    selected: _clubType == 'genre',
                    onSelected: (selected) {
                      setState(() {
                        _clubType = 'genre';
                        _bookTitleController.clear();
                      });
                    },
                    showCheckmark: true,
                    avatar: _clubType == 'genre'
                        ? null
                        : const Icon(Icons.category_outlined, size: 18),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilterChip(
                    label: const Text('Book-specific'),
                    selected: _clubType == 'book',
                    onSelected: (selected) {
                      setState(() {
                        _clubType = 'book';
                        _selectedGenre = null;
                      });
                    },
                    showCheckmark: true,
                    avatar: _clubType == 'book'
                        ? null
                        : const Icon(Icons.menu_book_outlined, size: 18),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Conditional: Genre or Book Title
            if (_clubType == 'genre')
              DropdownButtonFormField<String>(
                value: _selectedGenre,
                decoration: InputDecoration(
                  labelText: t.genres,
                  prefixIcon: const Icon(Icons.category_outlined),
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
              )
            else
              TextFormField(
                controller: _bookTitleController,
                decoration: InputDecoration(
                  labelText: 'Book Title *',
                  hintText: 'e.g., Harry Potter',
                  prefixIcon: const Icon(Icons.menu_book_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                ),
                textCapitalization: TextCapitalization.words,
              ),
            const SizedBox(height: 16),

            // Language Selection
            DropdownButtonFormField<String>(
              value: _selectedLanguage,
              decoration: InputDecoration(
                labelText: t.clubLanguageFieldLabel,
                prefixIcon: const Icon(Icons.language_outlined),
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
            const SizedBox(height: 24),

            // Privacy Toggle
            Card(
              elevation: 0,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: SwitchListTile(
                title: const Text('Private Club'),
                subtitle: Text(
                  _isPrivate
                      ? 'Only invited members can join'
                      : 'Anyone can find and join this club',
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
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
              ),
              child: _isLoading
                  ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                    )
                  : const Text(
                      'Create Club',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
            const SizedBox(height: 16),
            Text(
              '* Required fields',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
