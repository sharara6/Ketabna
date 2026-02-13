import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ketabna/core/constants/app_constants.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/utils/image_compression.dart';
import 'package:ketabna/core/widgets/language_switcher.dart';
import 'package:ketabna/features/books/domain/models/book_model.dart';
import 'package:ketabna/features/books/presentation/providers/books_provider.dart';

class EditBookScreen extends ConsumerStatefulWidget {
  const EditBookScreen({super.key, required this.book});

  final BookModel book;

  @override
  ConsumerState<EditBookScreen> createState() => _EditBookScreenState();
}

class _EditBookScreenState extends ConsumerState<EditBookScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _authorController;
  late final TextEditingController _descriptionController;
  final _picker = ImagePicker();

  File? _newCoverFile;
  String? _selectedGenre;
  String? _selectedLanguage;
  String? _selectedCondition;
  bool _isLoading = false;
  bool _photoChanged = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill with existing book data
    _titleController = TextEditingController(text: widget.book.title);
    _authorController = TextEditingController(text: widget.book.author);
    _descriptionController = TextEditingController(text: widget.book.description ?? '');
    _selectedGenre = widget.book.genre;
    _selectedLanguage = widget.book.language;
    _selectedCondition = widget.book.condition;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickNewCover() async {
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
    final xFile = await _picker.pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    if (xFile != null && mounted) {
      setState(() {
        _newCoverFile = File(xFile.path);
        _photoChanged = true;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final t = AppStrings.get(ref.read(localeProvider));
    setState(() => _isLoading = true);

    try {
      final repo = ref.read(booksRepositoryProvider);
      String? newCoverUrl;

      // Upload new cover if changed
      if (_photoChanged && _newCoverFile != null) {
        final compressed = await compressImageForUpload(File(_newCoverFile!.path));
        if (compressed == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Could not process image. Try another photo.'),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
          setState(() => _isLoading = false);
          return;
        }
        try {
          final bytes = await compressed.readAsBytes();
          newCoverUrl = await repo.uploadBookCoverBytes(
            ownerId: widget.book.ownerId,
            bookId: widget.book.id,
            bytes: bytes,
          );
        } finally {
          if (compressed.path != File(_newCoverFile!.path).path) {
            try {
              await compressed.delete();
            } catch (_) {}
          }
        }
      }

      // Update book
      await repo.updateBook(
        bookId: widget.book.id,
        title: _titleController.text.trim(),
        author: _authorController.text.trim(),
        genre: _selectedGenre,
        language: _selectedLanguage,
        condition: _selectedCondition,
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        coverImageURL: newCoverUrl,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.saveSuccess)),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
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
        title: Text(t.edit),
        actions: const [LanguageSwitcher()],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24.0),
          children: [
            // Book Cover section
            _buildSectionHeader(context, 'Book Cover', Icons.image_outlined),
            // Cover photo
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 160,
                    height: 240,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: _newCoverFile != null
                          ? Image.file(_newCoverFile!, fit: BoxFit.cover)
                          : widget.book.coverImageURL.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: widget.book.coverImageURL,
                                  fit: BoxFit.cover,
                                  placeholder: (_, __) => const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                  errorWidget: (_, __, ___) => _coverPlaceholder(),
                                )
                              : _coverPlaceholder(),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: FloatingActionButton.small(
                      onPressed: _pickNewCover,
                      child: const Icon(Icons.camera_alt),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Book Details section
            _buildSectionHeader(context, 'Book Details', Icons.menu_book_outlined),
            // Title
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: t.bookTitle,
                prefixIcon: const Icon(Icons.book_outlined),
                border: const OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? t.bookTitle : null,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),

            // Author
            TextFormField(
              controller: _authorController,
              decoration: InputDecoration(
                labelText: t.author,
                prefixIcon: const Icon(Icons.person_outline),
                border: const OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? t.author : null,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),

            // Classification section
            _buildSectionHeader(context, 'Classification', Icons.category_outlined),
            // Genre
            DropdownButtonFormField<String>(
              value: _selectedGenre,
              decoration: InputDecoration(
                labelText: t.genres,
                prefixIcon: const Icon(Icons.category_outlined),
                border: const OutlineInputBorder(),
              ),
              items: AppConstants.bookGenres
                  .map((g) => DropdownMenuItem(
                        value: g,
                        child: Text(t.genreOptionLabel(g)),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _selectedGenre = v),
              validator: (v) => v == null ? t.genres : null,
            ),
            const SizedBox(height: 16),

            // Language
            DropdownButtonFormField<String>(
              value: _selectedLanguage,
              decoration: InputDecoration(
                labelText: t.bookLanguageLabel,
                prefixIcon: const Icon(Icons.language_outlined),
                border: const OutlineInputBorder(),
              ),
              items: AppConstants.bookLanguages
                  .map((l) => DropdownMenuItem(
                        value: l,
                        child: Text(t.bookLanguageOptionLabel(l)),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _selectedLanguage = v),
              validator: (v) => v == null ? t.bookLanguageLabel : null,
            ),
            const SizedBox(height: 16),

            // Condition
            DropdownButtonFormField<String>(
              value: _selectedCondition,
              decoration: InputDecoration(
                labelText: t.conditionLabel,
                prefixIcon: const Icon(Icons.star_outline),
                border: const OutlineInputBorder(),
              ),
              items: AppConstants.bookConditions
                  .map((c) => DropdownMenuItem(
                        value: c,
                        child: Text(t.bookConditionOptionLabel(c)),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _selectedCondition = v),
              validator: (v) => v == null ? t.conditionLabel : null,
            ),
            const SizedBox(height: 16),

            // Description section
            _buildSectionHeader(context, 'Description', Icons.description_outlined),
            // Description
            TextFormField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: t.descriptionOptional,
                prefixIcon: const Icon(Icons.notes_outlined),
                border: const OutlineInputBorder(),
              ),
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 32),

            // Save button
            ElevatedButton(
              onPressed: _isLoading ? null : _save,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(t.save),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String label,
    IconData icon,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Row(
          children: [
            Icon(icon, size: 20, color: colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              label,
              style: textTheme.titleMedium?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _coverPlaceholder() {
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.menu_book,
          size: 48,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
