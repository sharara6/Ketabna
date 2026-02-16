import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ketabna/core/constants/app_constants.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/utils/image_compression.dart';
import 'package:ketabna/core/widgets/language_switcher.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  // Controllers
  final _bioController = TextEditingController();
  final _customNeighborhoodController = TextEditingController();

  // State
  File? _pickedImage;
  bool _isLoading = false;
  bool _initialLoadDone = false;
  final _picker = ImagePicker();

  // Profile fields
  String? _selectedCity;
  String? _selectedNeighborhood;
  String? _customCityName;
  String? _customNeighborhoodName;
  final List<String> _selectedGenres = [];
  final List<String> _selectedLanguages = [];

  List<String> get _neighborhoods =>
      AppConstants.neighborhoodsForCity(_selectedCity);

  /// City as stored: custom name when "Other", else selected.
  String? get _cityToSave {
    if (_selectedCity == 'Other' &&
        _customCityName != null &&
        _customCityName!.trim().isNotEmpty) {
      return _customCityName!.trim();
    }
    return _selectedCity;
  }

  /// Neighborhood as stored: custom name when "Other", else selected.
  String? get _neighborhoodToSave {
    if (_selectedNeighborhood == 'Other' &&
        _customNeighborhoodName != null &&
        _customNeighborhoodName!.trim().isNotEmpty) {
      return _customNeighborhoodName!.trim();
    }
    return _selectedNeighborhood;
  }

  @override
  void dispose() {
    _bioController.dispose();
    _customNeighborhoodController.dispose();
    super.dispose();
  }

  Future<void> _loadExistingProfile() async {
    final user = ref.read(currentUserProvider);
    if (user == null || _initialLoadDone) return;
    try {
      final authRepository = ref.read(authRepositoryProvider);
      final userData = await authRepository.getUserData(user.uid);
      if (userData != null && mounted) {
        _bioController.text = userData.bio ?? '';
        if (AppConstants.egyptianCities.contains(userData.city)) {
          _selectedCity = userData.city;
        } else {
          _selectedCity = AppConstants.egyptianCities.contains('Other') ? 'Other' : null;
          if (userData.city != null && userData.city!.isNotEmpty) {
            _customCityName = userData.city;
          }
        }
        final neighborhoods = AppConstants.neighborhoodsForCity(_selectedCity);
        if (neighborhoods.contains(userData.neighborhood)) {
          _selectedNeighborhood = userData.neighborhood;
        } else {
          _selectedNeighborhood = neighborhoods.contains('Other') ? 'Other' : null;
          if (userData.neighborhood != null && userData.neighborhood!.isNotEmpty) {
            _customNeighborhoodName = userData.neighborhood;
          }
        }
        _selectedGenres.addAll(userData.favoriteGenres);
        _selectedLanguages.addAll(userData.languages);
        setState(() => _initialLoadDone = true);
      } else {
        setState(() => _initialLoadDone = true);
      }
    } catch (_) {
      setState(() => _initialLoadDone = true);
    }
  }

  Future<void> _pickImage() async {
    final xFile = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    if (xFile != null && mounted) {
      setState(() => _pickedImage = File(xFile.path));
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
            decoration: const InputDecoration(
              labelText: 'City name',
              hintText: 'e.g. Aswan, Port Said',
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
      setState(() {
        _customCityName = name.isEmpty ? null : name;
        _selectedNeighborhood = null;
        _customNeighborhoodName = null;
      });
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

  Future<void> _handleSave() async {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      if (mounted) {
        final t = AppStrings.get(ref.read(localeProvider));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.pleaseSignInAgain)),
        );
      }
      context.go(AppRoutes.login);
      return;
    }

    setState(() => _isLoading = true);
    final t = AppStrings.get(ref.read(localeProvider));

    try {
      final authRepository = ref.read(authRepositoryProvider);
      String? photoUrl;

      if (_pickedImage != null) {
        final compressed = await compressImageUnder1MB(_pickedImage!);
        final fileToUpload = compressed ?? _pickedImage!;
        photoUrl = await authRepository.uploadProfilePhoto(
          uid: user.uid,
          file: fileToUpload,
        );
        if (compressed != null && compressed.path != _pickedImage!.path) {
          try {
            await compressed.delete();
          } catch (_) {}
        }
      }

      final bioText = _bioController.text.trim();

      await authRepository.updateUserProfile(
        uid: user.uid,
        photoUrl: photoUrl,
        bio: bioText.isEmpty ? null : bioText,
        city: _cityToSave,
        neighborhood: _neighborhoodToSave,
        favoriteGenres: _selectedGenres,
        languages: _selectedLanguages,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t.saveSuccess),
            backgroundColor: Theme.of(context).colorScheme.tertiary,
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
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);
    final userDataAsync = ref.watch(currentUserDataProvider);

    ref.listen(currentUserDataProvider, (_, __) {
      if (!_initialLoadDone) _loadExistingProfile();
    });
    if (!_initialLoadDone && userDataAsync.valueOrNull != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_initialLoadDone) _loadExistingProfile();
      });
    }

    final existingPhotoUrl = userDataAsync.valueOrNull?.photoUrl;
    final hasPhoto = _pickedImage != null ||
        (existingPhotoUrl != null && existingPhotoUrl.isNotEmpty);

    return Scaffold(
      appBar: AppBar(
        title: Text(t.editProfile),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: const [LanguageSwitcher()],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Photo Section
              Text(
                t.uploadPhotoOptional,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Center(
                child: GestureDetector(
                  onTap: _isLoading ? null : _pickImage,
                  child: CircleAvatar(
                    radius: 56,
                    backgroundColor:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                    backgroundImage: _pickedImage != null
                        ? FileImage(_pickedImage!) as ImageProvider
                        : (existingPhotoUrl != null &&
                                existingPhotoUrl.isNotEmpty
                            ? CachedNetworkImageProvider(existingPhotoUrl)
                            : null),
                    child: hasPhoto
                        ? null
                        : Icon(
                            Icons.add_a_photo,
                            size: 48,
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // City Section
              Text(
                t.city,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              DropdownButton<String>(
                isExpanded: true,
                value: _selectedCity != null &&
                        AppConstants.egyptianCities.contains(_selectedCity)
                    ? _selectedCity
                    : null,
                hint: Text(t.city),
                items: AppConstants.egyptianCities.map((city) {
                  return DropdownMenuItem(
                    value: city,
                    child: Text(t.cityOptionLabel(city)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCity = value;
                    _selectedNeighborhood = null;
                    _customNeighborhoodName = null;
                    if (value != 'Other') _customCityName = null;
                  });
                  if (value == 'Other') _promptCustomCity();
                },
              ),
              if (_selectedCity == 'Other' &&
                  _customCityName != null &&
                  _customCityName!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    '${t.city}: $_customCityName',
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.primary),
                  ),
                ),
              const SizedBox(height: 24),

              // Neighborhood Section
              if (_selectedCity != null && _selectedCity!.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      t.neighborhood,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    DropdownButton<String>(
                      isExpanded: true,
                      value: _neighborhoods.contains(_selectedNeighborhood)
                          ? _selectedNeighborhood
                          : null,
                      hint: Text(t.neighborhood),
                      items: _neighborhoods.map((neighborhood) {
                        return DropdownMenuItem(
                          value: neighborhood,
                          child: Text(neighborhood),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() => _selectedNeighborhood = value);
                        if (value == 'Other') {
                          _promptCustomNeighborhood();
                        }
                      },
                    ),
                    if (_selectedNeighborhood == 'Other' &&
                        _customNeighborhoodName != null &&
                        _customNeighborhoodName!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          'Custom: $_customNeighborhoodName',
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.primary),
                        ),
                      ),
                    const SizedBox(height: 24),
                  ],
                ),

              // Genres Section
              Text(
                t.genres,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8.0,
                children: AppConstants.bookGenres.map((genre) {
                  final isSelected = _selectedGenres.contains(genre);
                  return FilterChip(
                    label: Text(t.genreOptionLabel(genre)),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedGenres.add(genre);
                        } else {
                          _selectedGenres.remove(genre);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Languages Section
              Text(
                t.languages,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8.0,
                children: AppConstants.languages.map((language) {
                  final isSelected = _selectedLanguages.contains(language);
                  return FilterChip(
                    label: Text(t.languageOptionLabel(language)),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedLanguages.add(language);
                        } else {
                          _selectedLanguages.remove(language);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Bio Section
              Text(
                t.bio,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _bioController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: t.bio,
                  border: const OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 32),

              // Save Button
              ElevatedButton(
                onPressed: _isLoading ? null : _handleSave,
                child: _isLoading
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                              Theme.of(context).colorScheme.onPrimary),
                        ),
                      )
                    : Text(t.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
