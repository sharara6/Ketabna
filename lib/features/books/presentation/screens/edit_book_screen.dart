import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ketabna/core/constants/app_constants.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/theme/app_theme.dart';
import 'package:ketabna/core/utils/image_compression.dart';
import 'package:ketabna/core/widgets/detail_screen_app_bar.dart';
import 'package:ketabna/core/widgets/form_field_label.dart';
import 'package:ketabna/core/widgets/form_image_upload_slot.dart';
import 'package:ketabna/core/widgets/form_section_header.dart';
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
      backgroundColor: AppTheme.backgroundColor,
      appBar: buildDetailScreenAppBar(
        context,
        title: t.edit,
        onBackPressed: _isLoading ? null : () => context.pop(),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24.0),
          children: [
            LabeledFormField(
              label: t.addBookSectionBookCover,
              isRequired: true,
              child: Center(
                child: FormImageUploadSlot(
                  onTap: _pickNewCover,
                  enabled: !_isLoading,
                  image: _newCoverFile != null
                      ? Image.file(
                          _newCoverFile!,
                          fit: BoxFit.cover,
                          width: FormImageUploadSlot.defaultWidth,
                          height: FormImageUploadSlot.defaultHeight,
                        )
                      : widget.book.coverImageURL.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: widget.book.coverImageURL,
                              fit: BoxFit.cover,
                              width: FormImageUploadSlot.defaultWidth,
                              height: FormImageUploadSlot.defaultHeight,
                              placeholder: (_, __) => const Center(
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                              errorWidget: (_, __, ___) => const Center(
                                child: Icon(Icons.broken_image_outlined, size: 40),
                              ),
                            )
                          : null,
                ),
              ),
            ),
            FormSectionHeader(title: t.addBookSectionBookDetails),
            // Title
            LabeledFormField(
              label: t.bookTitle,
              isRequired: true,
              child: TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? t.addBookTitleRequired : null,
                textCapitalization: TextCapitalization.words,
              ),
            ),
            const SizedBox(height: 16),

            // Author
            LabeledFormField(
              label: t.author,
              isRequired: true,
              child: TextFormField(
                controller: _authorController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? t.addBookAuthorRequired : null,
                textCapitalization: TextCapitalization.words,
              ),
            ),
            FormSectionHeader(title: t.addBookSectionClassification),
            // Genre
            LabeledFormField(
              label: t.genres,
              isRequired: true,
              child: DropdownButtonFormField<String>(
                value: _selectedGenre,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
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
            ),
            const SizedBox(height: 16),

            // Language
            LabeledFormField(
              label: t.bookLanguageLabel,
              isRequired: true,
              child: DropdownButtonFormField<String>(
                value: _selectedLanguage,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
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
            ),
            const SizedBox(height: 16),

            // Condition
            LabeledFormField(
              label: t.conditionLabel,
              isRequired: true,
              child: DropdownButtonFormField<String>(
                value: _selectedCondition,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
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
            ),
            FormSectionHeader(title: t.addBookSectionDescription),
            // Description
            LabeledFormField(
              label: t.descriptionOptional,
              child: TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
              ),
            ),
            const SizedBox(height: 32),

            // Save button
            ElevatedButton(
              onPressed: _isLoading ? null : _save,
              child: _isLoading
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(t.save),
            ),
          ],
        ),
      ),
    );
  }
}
