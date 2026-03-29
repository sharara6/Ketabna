import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/constants/app_constants.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/widgets/language_switcher.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _nameController = TextEditingController();
  String? _selectedCity;
  String? _selectedNeighborhood;
  String? _customCityName; // when "Other" is selected
  String? _customNeighborhoodName; // when "Other" is selected
  final List<String> _selectedGenres = [];
  final List<String> _selectedLanguages = [];
  bool _isLoading = false;

  List<String> get _neighborhoods =>
      AppConstants.neighborhoodsForCity(_selectedCity);

  /// Effective city to save: custom name if "Other", else selected.
  String? get _cityToSave {
    if (_selectedCity == 'Other' &&
        _customCityName != null &&
        _customCityName!.trim().isNotEmpty) {
      return _customCityName!.trim();
    }
    return _selectedCity;
  }

  /// Effective neighborhood to save: custom name if "Other", else selected.
  /// User-typed text (e.g. Arabic) is saved as-is; Firestore stores UTF-8.
  String? get _neighborhoodToSave {
    if (_selectedNeighborhood == 'Other' &&
        _customNeighborhoodName != null &&
        _customNeighborhoodName!.trim().isNotEmpty) {
      return _customNeighborhoodName!.trim();
    }
    return _selectedNeighborhood;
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
              labelText: t.city,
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
        // Reset neighborhood when city changes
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

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _handleFinish() async {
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

    final t = AppStrings.get(ref.read(localeProvider));
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t.nameRequired),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
      return;
    }
    if (_selectedGenres.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t.selectAtLeastOneGenre),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
      return;
    }
    if (_selectedLanguages.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t.selectAtLeastOneLanguage),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authRepository = ref.read(authRepositoryProvider);
      await authRepository.updateUserOnboarding(
        uid: user.uid,
        displayName: name,
        city: _cityToSave,
        neighborhood: _neighborhoodToSave,
        favoriteGenres: _selectedGenres,
        languages: _selectedLanguages,
      );

      if (mounted) {
        context.go(AppRoutes.home);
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

  int get _filledCount {
    int count = 0;
    if (_nameController.text.trim().isNotEmpty) count++;
    if (_cityToSave != null && _cityToSave!.isNotEmpty) count++;
    if (_selectedGenres.isNotEmpty) count++;
    if (_selectedLanguages.isNotEmpty) count++;
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.setUpProfile),
        automaticallyImplyLeading: false,
        actions: const [LanguageSwitcher()],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: _filledCount / 4.0,
                  minHeight: 4,
                  backgroundColor: colorScheme.surfaceContainerHighest,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                t.tellUsAboutYou,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 24),
              // Card 1: Name
              Row(
                children: [
                  Icon(Icons.person_outline, size: 20, color: colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    t.fullName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: colorScheme.primary,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: colorScheme.outline.withValues(alpha: 0.2),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: t.fullName,
                      hintText: t.fullName,
                      prefixIcon: const Icon(Icons.person_outline),
                      border: InputBorder.none,
                    ),
                    textCapitalization: TextCapitalization.words,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Card 2: City + Neighborhood
              Row(
                children: [
                  Icon(Icons.location_city_outlined,
                      size: 20, color: colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    '${t.city} & ${t.neighborhood}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: colorScheme.primary,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: colorScheme.outline.withValues(alpha: 0.2),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        t.cityNeighborhoodNote,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontStyle: FontStyle.italic,
                            ),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                value: _selectedCity,
                decoration: InputDecoration(
                  labelText: t.cityOptional,
                  prefixIcon: const Icon(Icons.location_city_outlined),
                  suffixIcon: _selectedCity == 'Other' && _customCityName != null
                      ? Icon(Icons.check_circle,
                          color: colorScheme.primary)
                      : null,
                ),
                items: AppConstants.egyptianCities
                    .map((c) => DropdownMenuItem(
                          value: c,
                          child: Text(t.cityOptionLabel(c)),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCity = value;
                    _selectedNeighborhood = null;
                    _customNeighborhoodName = null;
                    if (value != 'Other') _customCityName = null;
                  });
                  if (value == 'Other') {
                    _promptCustomCity();
                  }
                },
              ),
              if (_selectedCity == 'Other' && _customCityName != null) ...[
                const SizedBox(height: 8),
                Text(
                  '${t.city}: $_customCityName',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: _selectedNeighborhood != null &&
                        _neighborhoods.contains(_selectedNeighborhood)
                    ? _selectedNeighborhood
                    : null,
                decoration: InputDecoration(
                  labelText: t.neighborhoodOptional,
                  prefixIcon: const Icon(Icons.place_outlined),
                  suffixIcon: _selectedNeighborhood == 'Other' &&
                          _customNeighborhoodName != null
                      ? Icon(Icons.check_circle,
                          color: colorScheme.primary)
                      : null,
                ),
                items: _neighborhoods
                    .map((n) => DropdownMenuItem(
                          value: n,
                          child: Text(t.neighborhoodOptionLabel(n)),
                        ))
                    .toList(),
                onChanged: _neighborhoods.isEmpty
                    ? null
                    : (value) {
                        setState(() {
                          _selectedNeighborhood = value;
                          if (value != 'Other') _customNeighborhoodName = null;
                        });
                        if (value == 'Other') {
                          _promptCustomNeighborhood();
                        }
                      },
              ),
              if (_selectedNeighborhood == 'Other' &&
                  _customNeighborhoodName != null) ...[
                const SizedBox(height: 8),
                Text(
                  '${t.neighborhoodLabel}: $_customNeighborhoodName',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Card 3: Genres
              Row(
                children: [
                  Icon(Icons.menu_book_outlined,
                      size: 20, color: colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    t.favoriteGenresRequired,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: colorScheme.primary,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: colorScheme.outline.withValues(alpha: 0.2),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AppConstants.bookGenres.map((genre) {
                      final selected = _selectedGenres.contains(genre);
                      return FilterChip(
                        label: Text(t.genreOptionLabel(genre)),
                        selected: selected,
                        onSelected: (v) {
                          setState(() {
                            if (v) {
                              _selectedGenres.add(genre);
                            } else {
                              _selectedGenres.remove(genre);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Card 4: Languages
              Row(
                children: [
                  Icon(Icons.language, size: 20, color: colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    t.languagesRequired,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: colorScheme.primary,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: colorScheme.outline.withValues(alpha: 0.2),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AppConstants.languages.map((lang) {
                      final selected = _selectedLanguages.contains(lang);
                      return FilterChip(
                        label: Text(t.languageOptionLabel(lang)),
                        selected: selected,
                        onSelected: (v) {
                          setState(() {
                            if (v) {
                              _selectedLanguages.add(lang);
                            } else {
                              _selectedLanguages.remove(lang);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _handleFinish,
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
                    : Text(t.finish),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
