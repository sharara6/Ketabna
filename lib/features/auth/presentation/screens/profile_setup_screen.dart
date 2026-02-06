import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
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
  final _bioController = TextEditingController();
  File? _pickedImage;
  bool _isLoading = false;
  bool _initialLoadDone = false;
  final _picker = ImagePicker();

  @override
  void dispose() {
    _bioController.dispose();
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
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t.saveSuccess),
            backgroundColor: Colors.green,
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
        title: Text(t.profileSetup),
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
              Text(
                t.bioOptional,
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
