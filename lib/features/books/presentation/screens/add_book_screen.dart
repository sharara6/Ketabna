import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ketabna/core/constants/app_constants.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/services/premium_trial_service.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
import 'package:ketabna/core/utils/image_compression.dart';
import 'package:ketabna/core/widgets/language_switcher.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/books/data/services/google_books_service.dart';
import 'package:ketabna/features/books/domain/models/book_model.dart';
import 'package:ketabna/features/books/presentation/providers/books_provider.dart';

class AddBookScreen extends ConsumerStatefulWidget {
  const AddBookScreen({super.key});

  @override
  ConsumerState<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends ConsumerState<AddBookScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _googleSearchController = TextEditingController();
  final _googleBooksService = GoogleBooksService();
  final _picker = ImagePicker();

  File? _coverFile;
  String? _coverUrlFromGoogle;
  String? _selectedGenre;
  String? _selectedLanguage;
  String? _selectedCondition;
  String? _selectedCity;
  String? _selectedNeighborhood;
  String? _customCityName;
  String? _customNeighborhoodName;
  String? _customGenreName;
  String? _customLanguageName;
  bool _isLoading = false;
  bool _isSearchingGoogle = false;
  List<GoogleBookResult> _googleResults = [];

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _descriptionController.dispose();
    _googleSearchController.dispose();
    super.dispose();
  }

  bool get _hasCover => _coverFile != null || (_coverUrlFromGoogle != null && _coverUrlFromGoogle!.isNotEmpty);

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

  void _loadUserLocation() {
    final userData = ref.read(currentUserDataProvider).valueOrNull;
    if (userData != null && _selectedCity == null) {
      setState(() {
        _selectedCity = userData.city ?? AppConstants.egyptianCities.first;
        _selectedNeighborhood = userData.neighborhood;
        if (_selectedNeighborhood != null &&
            !AppConstants.neighborhoodsForCity(_selectedCity).contains(_selectedNeighborhood)) {
          _selectedNeighborhood = null;
        }
      });
    }
  }

  Future<void> _promptCustomCity() async {
    final t = AppStrings.get(ref.read(localeProvider));
    final name = await showDialog<String>(
      context: context,
      builder: (context) {
        final controller = TextEditingController(text: _customCityName);
        return AlertDialog(
          title: Text(t.city),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              labelText: t.addBookCityNameLabel,
              hintText: t.addBookCityNameHint,
            ),
            autofocus: true,
            textCapitalization: TextCapitalization.words,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t.cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: Text(t.ok),
            ),
          ],
        );
      },
    );
    if (name != null && mounted) {
      setState(() => _customCityName = name.isEmpty ? null : name);
    }
  }

  Future<void> _promptCustomNeighborhood() async {
    final t = AppStrings.get(ref.read(localeProvider));
    final name = await showDialog<String>(
      context: context,
      builder: (context) {
        final controller = TextEditingController(text: _customNeighborhoodName);
        return AlertDialog(
          title: Text(t.yourNeighborhood),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              labelText: t.neighborhoodName,
              hintText: t.neighborhoodHint,
            ),
            autofocus: true,
            textCapitalization: TextCapitalization.words,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t.cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: Text(t.ok),
            ),
          ],
        );
      },
    );
    if (name != null && mounted) {
      setState(() => _customNeighborhoodName = name.isEmpty ? null : name);
    }
  }

  Future<void> _promptCustomGenre() async {
    final t = AppStrings.get(ref.read(localeProvider));
    final name = await showDialog<String>(
      context: context,
      builder: (context) {
        final controller = TextEditingController(text: _customGenreName);
        return AlertDialog(
          title: Text(t.genres),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              labelText: t.addBookGenreNameLabel,
              hintText: t.addBookGenreNameHint,
            ),
            autofocus: true,
            textCapitalization: TextCapitalization.words,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t.cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: Text(t.ok),
            ),
          ],
        );
      },
    );
    if (name != null && mounted) {
      setState(() => _customGenreName = name.isEmpty ? null : name);
    }
  }

  Future<void> _promptCustomLanguage() async {
    final t = AppStrings.get(ref.read(localeProvider));
    final name = await showDialog<String>(
      context: context,
      builder: (context) {
        final controller = TextEditingController(text: _customLanguageName);
        return AlertDialog(
          title: Text(t.bookLanguageLabel),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              labelText: t.addBookLanguageNameLabel,
              hintText: t.addBookLanguageNameHint,
            ),
            autofocus: true,
            textCapitalization: TextCapitalization.words,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t.cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: Text(t.ok),
            ),
          ],
        );
      },
    );
    if (name != null && mounted) {
      setState(() => _customLanguageName = name.isEmpty ? null : name);
    }
  }

  Future<void> _pickCoverImage() async {
    final t = AppStrings.get(ref.read(localeProvider));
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
              title: Text(t.imagePickerGallery),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: Text(t.imagePickerCamera),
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
        _coverFile = File(xFile.path);
        _coverUrlFromGoogle = null;
      });
    }
  }

  Future<void> _searchGoogleBooks() async {
    final query = _googleSearchController.text.trim();
    if (query.isEmpty) return;
    setState(() => _isSearchingGoogle = true);
    try {
      final results = await _googleBooksService.search(query);
      if (mounted) {
        setState(() {
          _googleResults = results;
          _isSearchingGoogle = false;
        });
        _showGoogleBooksResults();
      }
    } catch (_) {
      if (mounted) setState(() => _isSearchingGoogle = false);
    }
  }

  void _showGoogleBooksResults() {
    final t = AppStrings.get(ref.read(localeProvider));
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Padding(
              padding: AppSpacing.screenPage,
              child: Text(
                t.searchGoogleBooks,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Expanded(
              child: _googleResults.isEmpty
                  ? Center(
                      child: Text(
                        t.googleBooksNoResults,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: scrollController,
                      itemCount: _googleResults.length,
                      itemBuilder: (context, index) {
                        final r = _googleResults[index];
                        return ListTile(
                          leading: r.thumbnailUrl != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: CachedNetworkImage(
                                    imageUrl: r.thumbnailUrl!,
                                    width: 40,
                                    height: 60,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : const SizedBox(
                                  width: 40,
                                  height: 60,
                                  child: Icon(Icons.menu_book),
                                ),
                          title: Text(
                            r.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            r.author,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () {
                            setState(() {
                              _titleController.text = r.title;
                              _authorController.text = r.author;
                              _coverUrlFromGoogle = r.thumbnailUrl;
                              _coverFile = null;
                            });
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_hasCover) {
      final t = AppStrings.get(ref.read(localeProvider));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t.bookPhotoRequired),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    final user = ref.read(currentUserProvider);
    final userData = ref.read(currentUserDataProvider).valueOrNull;
    if (user == null || userData == null) {
      final t = AppStrings.get(ref.read(localeProvider));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.pleaseSignInAgain)),
      );
      context.go(AppRoutes.phoneVerification);
      return;
    }

    setState(() => _isLoading = true);
    final t = AppStrings.get(ref.read(localeProvider));

    try {
      final firestore = FirebaseFirestore.instance;
      final docRef = firestore.collection('books').doc();
      final bookId = docRef.id;

      String coverImageURL;
      if (_coverFile != null) {
        final compressed = await compressImageForUpload(_coverFile!);
        if (compressed == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(t.imageUploadFailedRetry),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
          setState(() => _isLoading = false);
          return;
        }
        try {
          final bytes = await compressed.readAsBytes();
          final repo = ref.read(booksRepositoryProvider);
          coverImageURL = await repo.uploadBookCoverBytes(
            ownerId: user.uid,
            bookId: bookId,
            bytes: bytes,
          );
        } finally {
          if (compressed.path != _coverFile!.path) {
            try {
              await compressed.delete();
            } catch (_) {}
          }
        }
      } else {
        coverImageURL = _coverUrlFromGoogle!;
      }

      String city;
      if (_selectedCity == 'Other' &&
          _customCityName != null &&
          _customCityName!.trim().isNotEmpty) {
        city = _customCityName!.trim();
      } else {
        city = _selectedCity ?? '';
      }

      String neighborhood;
      if (_selectedNeighborhood == 'Other' &&
          _customNeighborhoodName != null &&
          _customNeighborhoodName!.trim().isNotEmpty) {
        neighborhood = _customNeighborhoodName!.trim();
      } else {
        neighborhood = _selectedNeighborhood ?? '';
      }

      String genre;
      if (_selectedGenre == 'Other' &&
          _customGenreName != null &&
          _customGenreName!.trim().isNotEmpty) {
        genre = _customGenreName!.trim();
      } else {
        genre = _selectedGenre ?? AppConstants.bookGenres.first;
      }

      String language;
      if (_selectedLanguage == 'Other' &&
          _customLanguageName != null &&
          _customLanguageName!.trim().isNotEmpty) {
        language = _customLanguageName!.trim();
      } else {
        language = _selectedLanguage ?? AppConstants.bookLanguages.first;
      }

      final book = BookModel(
        id: bookId,
        ownerId: user.uid,
        ownerName: userData.displayName ?? user.phoneNumber ?? 'User',
        ownerPhotoURL: userData.photoUrl,
        title: _titleController.text.trim(),
        author: _authorController.text.trim(),
        coverImageURL: coverImageURL,
        condition: _selectedCondition ?? AppConstants.bookConditions.first,
        language: language,
        genre: genre,
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        location: BookLocation(city: city, neighborhood: neighborhood),
        isAvailable: true,
        createdAt: DateTime.now(),
        ownerIsPremium: userData.isPremium,
      );

      final repo = ref.read(booksRepositoryProvider);
      await repo.addBook(book);
      await repo.incrementUserBooksCount(user.uid);
      if (userData.isTrial && userData.trialActivatedAt != null) {
        await ref.read(premiumTrialServiceProvider).logTrialFeatureUsed(
              feature: 'unlimited_books',
              activatedAt: userData.trialActivatedAt!,
            );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t.addBookSuccess),
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          ),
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
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);
    final userDataAsync = ref.watch(currentUserDataProvider);

    ref.listen(currentUserDataProvider, (_, __) {
      _loadUserLocation();
    });
    if (_selectedCity == null && userDataAsync.valueOrNull != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadUserLocation());
    }

    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.addBook),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _isLoading ? null : () => context.pop(),
        ),
        actions: const [LanguageSwitcher()],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Book Cover section
                _buildSectionHeader(
                  context,
                  t.addBookSectionBookCover,
                  Icons.image_outlined,
                ),
                Text(
                  t.bookPhotoRequired,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: _isLoading ? null : _pickCoverImage,
                  child: Container(
                    height: 160,
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _hasCover
                            ? colorScheme.primary
                            : colorScheme.outline.withValues(alpha: 0.5),
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _coverFile != null
                        ? Image.file(
                            _coverFile!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                          )
                        : (_coverUrlFromGoogle != null &&
                                _coverUrlFromGoogle!.isNotEmpty)
                            ? CachedNetworkImage(
                                imageUrl: _coverUrlFromGoogle!,
                                fit: BoxFit.cover,
                                width: double.infinity,
                              )
                            : Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.add_photo_alternate_outlined,
                                      size: 48,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      t.addBookTapToAddPhoto,
                                      style: TextStyle(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                  ),
                ),
                const SizedBox(height: 16),

                // Book Details section
                _buildSectionHeader(
                  context,
                  t.addBookSectionBookDetails,
                  Icons.menu_book_outlined,
                ),
                // Optional: Search Google Books
                TextField(
                  controller: _googleSearchController,
                  decoration: InputDecoration(
                    labelText: t.searchGoogleBooks,
                    hintText: t.addBookGoogleSearchHint,
                    suffixIcon: IconButton(
                      icon: _isSearchingGoogle
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.search),
                      onPressed: _isSearchingGoogle ? null : _searchGoogleBooks,
                    ),
                  ),
                  onSubmitted: (_) => _searchGoogleBooks(),
                ),
                const SizedBox(height: 24),

                // Title
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: t.bookTitle,
                    hintText: t.addBookTitleHint,
                  ),
                  textCapitalization: TextCapitalization.words,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? t.addBookTitleRequired
                      : null,
                ),
                const SizedBox(height: 16),

                // Author
                TextFormField(
                  controller: _authorController,
                  decoration: InputDecoration(
                    labelText: t.author,
                    hintText: t.addBookAuthorHint,
                  ),
                  textCapitalization: TextCapitalization.words,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? t.addBookAuthorRequired
                      : null,
                ),
                const SizedBox(height: 16),

                // Classification section
                _buildSectionHeader(
                  context,
                  t.addBookSectionClassification,
                  Icons.category_outlined,
                ),
                // Genre
                DropdownButtonFormField<String>(
                  value: _selectedGenre,
                  decoration: InputDecoration(
                    labelText: t.genres,
                  ),
                  items: AppConstants.bookGenres.map((g) {
                    return DropdownMenuItem(
                      value: g,
                      child: Text(t.genreOptionLabel(g)),
                    );
                  }).toList(),
                  onChanged: (v) async {
                    if (v == 'Other') {
                      await _promptCustomGenre();
                      if (_customGenreName != null && _customGenreName!.trim().isNotEmpty) {
                        setState(() => _selectedGenre = v);
                      } else {
                        // User cancelled or entered empty, don't change selection
                        return;
                      }
                    } else {
                      setState(() {
                        _selectedGenre = v;
                        _customGenreName = null;
                      });
                    }
                  },
                  validator: (v) {
                    if (v == null) return t.addBookGenreRequired;
                    if (v == 'Other' && (_customGenreName == null || _customGenreName!.trim().isEmpty)) {
                      return t.addBookPleaseEnterGenreName;
                    }
                    return null;
                  },
                ),
                if (_selectedGenre == 'Other' && _customGenreName != null && _customGenreName!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      t.addBookGenreSummary(_customGenreName!),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                const SizedBox(height: 16),

                // Language (book)
                DropdownButtonFormField<String>(
                  value: _selectedLanguage,
                  decoration: InputDecoration(
                    labelText: t.bookLanguageLabel,
                  ),
                  items: AppConstants.bookLanguages.map((lang) {
                    return DropdownMenuItem(
                      value: lang,
                      child: Text(t.bookLanguageOptionLabel(lang)),
                    );
                  }).toList(),
                  onChanged: (v) async {
                    if (v == 'Other') {
                      await _promptCustomLanguage();
                      if (_customLanguageName != null && _customLanguageName!.trim().isNotEmpty) {
                        setState(() => _selectedLanguage = v);
                      } else {
                        // User cancelled or entered empty, don't change selection
                        return;
                      }
                    } else {
                      setState(() {
                        _selectedLanguage = v;
                        _customLanguageName = null;
                      });
                    }
                  },
                  validator: (v) {
                    if (v == null) return t.addBookBookLanguageRequired;
                    if (v == 'Other' && (_customLanguageName == null || _customLanguageName!.trim().isEmpty)) {
                      return t.addBookPleaseEnterLanguageName;
                    }
                    return null;
                  },
                ),
                if (_selectedLanguage == 'Other' && _customLanguageName != null && _customLanguageName!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      t.addBookLanguageSummary(_customLanguageName!),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                const SizedBox(height: 16),

                // Condition
                DropdownButtonFormField<String>(
                  value: _selectedCondition,
                  decoration: InputDecoration(
                    labelText: t.conditionLabel,
                  ),
                  items: AppConstants.bookConditions.map((c) {
                    return DropdownMenuItem(
                      value: c,
                      child: Text(t.bookConditionOptionLabel(c)),
                    );
                  }).toList(),
                  onChanged: (v) => setState(() => _selectedCondition = v),
                  validator: (v) =>
                      v == null ? t.addBookConditionRequired : null,
                ),
                const SizedBox(height: 16),

                // Description section
                _buildSectionHeader(
                  context,
                  t.addBookSectionDescription,
                  Icons.description_outlined,
                ),
                // Description (optional)
                TextFormField(
                  controller: _descriptionController,
                  decoration: InputDecoration(
                    labelText: t.descriptionOptional,
                    hintText: t.addBookDescriptionHint,
                  ),
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: 16),

                // Location section
                _buildSectionHeader(
                  context,
                  t.addBookSectionLocation,
                  Icons.location_on_outlined,
                ),
                // City
                DropdownButtonFormField<String>(
                  value: _selectedCity,
                  decoration: InputDecoration(
                    labelText: t.city,
                  ),
                  items: AppConstants.egyptianCities.map((city) {
                    return DropdownMenuItem(
                      value: city,
                      child: Text(t.cityOptionLabel(city)),
                    );
                  }).toList(),
                  onChanged: (v) async {
                    if (v == 'Other') {
                      await _promptCustomCity();
                      if (_customCityName != null && _customCityName!.trim().isNotEmpty) {
                        setState(() {
                          _selectedCity = v;
                          _selectedNeighborhood = null;
                          _customNeighborhoodName = null;
                        });
                      } else {
                        // User cancelled or entered empty, don't change selection
                        return;
                      }
                    } else {
                      setState(() {
                        _selectedCity = v;
                        _selectedNeighborhood = null;
                        _customCityName = null;
                      });
                    }
                  },
                  validator: (v) {
                    if (v == null) return t.addBookCityRequired;
                    if (v == 'Other' && (_customCityName == null || _customCityName!.trim().isEmpty)) {
                      return t.addBookPleaseEnterCityName;
                    }
                    return null;
                  },
                ),
                if (_selectedCity == 'Other' && _customCityName != null && _customCityName!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      t.addBookCitySummary(_customCityName!),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                const SizedBox(height: 16),

                // Neighborhood
                if (_selectedCity != null && _selectedCity!.isNotEmpty)
                  DropdownButtonFormField<String>(
                    value: _selectedNeighborhood,
                    decoration: InputDecoration(
                      labelText: t.neighborhood,
                    ),
                    items: AppConstants.neighborhoodsForCity(_selectedCity)
                        .map((n) {
                      return DropdownMenuItem(
                        value: n,
                        child: Text(t.neighborhoodOptionLabel(n)),
                      );
                    }).toList(),
                    onChanged: (v) async {
                      if (v == 'Other') {
                        await _promptCustomNeighborhood();
                        if (_customNeighborhoodName != null && _customNeighborhoodName!.trim().isNotEmpty) {
                          setState(() => _selectedNeighborhood = v);
                        } else {
                          // User cancelled or entered empty, don't change selection
                          return;
                        }
                      } else {
                        setState(() {
                          _selectedNeighborhood = v;
                          _customNeighborhoodName = null;
                        });
                      }
                    },
                    validator: (v) {
                      if (v == null) return t.addBookNeighborhoodRequired;
                      if (v == 'Other' && (_customNeighborhoodName == null || _customNeighborhoodName!.trim().isEmpty)) {
                        return t.addBookPleaseEnterNeighborhoodName;
                      }
                      return null;
                    },
                  ),
                if (_selectedNeighborhood == 'Other' && _customNeighborhoodName != null && _customNeighborhoodName!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      t.addBookNeighborhoodSummary(_customNeighborhoodName!),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                const SizedBox(height: 32),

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
        ),
      ),
    );
  }
}
