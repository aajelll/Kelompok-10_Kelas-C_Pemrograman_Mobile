import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../auth/providers/auth_provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  final _currentPasswordCtrl = TextEditingController();
  final _newPasswordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  late String _initialName;
  late String _initialEmail;
  Uint8List? _pickedPhotoBytes;

  bool _hideCurrent = true;
  bool _hideNew = true;
  bool _hideConfirm = true;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    _initialName = auth.displayName;
    _initialEmail = auth.email;
    _nameCtrl = TextEditingController(text: _initialName);
    _emailCtrl = TextEditingController(text: _initialEmail);

    _nameCtrl.addListener(_onChanged);
    _emailCtrl.addListener(_onChanged);
    _currentPasswordCtrl.addListener(_onChanged);
    _newPasswordCtrl.addListener(_onChanged);
    _confirmPasswordCtrl.addListener(_onChanged);
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  bool get _nameChanged => _nameCtrl.text.trim() != _initialName.trim();
  bool get _emailChanged => _emailCtrl.text.trim() != _initialEmail.trim();
  bool get _passwordChanged => _newPasswordCtrl.text.isNotEmpty;
  bool get _photoChanged => _pickedPhotoBytes != null;

  bool get _hasChanges =>
      _nameChanged || _emailChanged || _passwordChanged || _photoChanged;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _currentPasswordCtrl.dispose();
    _newPasswordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhotoFromGallery() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 400,
      maxHeight: 400,
      imageQuality: 70,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() => _pickedPhotoBytes = bytes);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final messenger = ScaffoldMessenger.of(context);

    var ok = true;

    if (_photoChanged) {
      ok = await auth.updateProfilePhoto(_pickedPhotoBytes!);
      if (!ok) {
        if (!mounted) return;
        messenger.showSnackBar(
          SnackBar(content: Text(auth.errorMessage ?? 'Gagal menyimpan foto.')),
        );
        return;
      }
    }

    if (_nameChanged) {
      ok = await auth.updateDisplayName(_nameCtrl.text);
      if (!ok) {
        if (!mounted) return;
        messenger.showSnackBar(
          SnackBar(content: Text(auth.errorMessage ?? 'Gagal memperbarui nama.')),
        );
        return;
      }
      _initialName = _nameCtrl.text.trim();
    }

    if (_emailChanged) {
      ok = await auth.updateEmail(
        _emailCtrl.text,
        _currentPasswordCtrl.text,
      );
      if (!ok) {
        if (!mounted) return;
        messenger.showSnackBar(
          SnackBar(
              content: Text(auth.errorMessage ?? 'Gagal memperbarui email.')),
        );
        return;
      }
      _initialEmail = _emailCtrl.text.trim();
    }

    if (_passwordChanged) {
      ok = await auth.updatePassword(
        _currentPasswordCtrl.text,
        _newPasswordCtrl.text,
      );
      if (!ok) {
        if (!mounted) return;
        messenger.showSnackBar(
          SnackBar(
              content: Text(auth.errorMessage ?? 'Gagal memperbarui sandi.')),
        );
        return;
      }
    }

    if (!mounted) return;
    setState(() {
      _pickedPhotoBytes = null;
      _currentPasswordCtrl.clear();
      _newPasswordCtrl.clear();
      _confirmPasswordCtrl.clear();
    });

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          _emailChanged
              ? 'Profil diperbarui. Cek email baru untuk verifikasi.'
              : 'Profil berhasil diperbarui.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final text = Theme.of(context).textTheme;
    final name = auth.displayName;
    final initial = name.isEmpty ? '?' : name[0].toUpperCase();
    final photo = _pickedPhotoBytes ?? auth.photoBytes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profil'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Header Foto Profil ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(AppRadius.xl)),
              ),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: auth.isLoading ? null : _pickPhotoFromGallery,
                    child: Stack(
                      children: [
                        Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.25),
                            border: Border.all(color: Colors.white, width: 2.5),
                          ),
                          child: photo != null
                              ? ClipOval(
                                  child: Image.memory(
                                    photo,
                                    width: 88,
                                    height: 88,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : Center(
                                  child: Text(
                                    initial,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 36,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.photo_library_rounded,
                              size: 18,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Ketuk foto untuk pilih dari galeri',
                    style: text.bodySmall
                        ?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                  ),
                ],
              ),
            ),

            // ── Form Gabungan (Nama, Email, Sandi) ──
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nama Tampilan',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Nama wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Email wajib diisi';
                        }
                        if (!v.contains('@')) return 'Format email tidak valid';
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _currentPasswordCtrl,
                      obscureText: _hideCurrent,
                      decoration: InputDecoration(
                        labelText: 'Kata Sandi Saat Ini',
                        helperText: 'Diisi jika mengubah email atau sandi',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(_hideCurrent
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined),
                          onPressed: () =>
                              setState(() => _hideCurrent = !_hideCurrent),
                        ),
                      ),
                      validator: (v) {
                        if ((_emailChanged || _passwordChanged) &&
                            (v == null || v.isEmpty)) {
                          return 'Masukkan kata sandi saat ini untuk konfirmasi';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _newPasswordCtrl,
                      obscureText: _hideNew,
                      decoration: InputDecoration(
                        labelText: 'Kata Sandi Baru (opsional)',
                        prefixIcon: const Icon(Icons.lock_reset_outlined),
                        suffixIcon: IconButton(
                          icon: Icon(_hideNew
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined),
                          onPressed: () => setState(() => _hideNew = !_hideNew),
                        ),
                      ),
                      validator: (v) {
                        if (v != null && v.isNotEmpty && v.length < 6) {
                          return 'Kata sandi baru minimal 6 karakter';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _confirmPasswordCtrl,
                      obscureText: _hideConfirm,
                      decoration: InputDecoration(
                        labelText: 'Konfirmasi Sandi Baru',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(_hideConfirm
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined),
                          onPressed: () =>
                              setState(() => _hideConfirm = !_hideConfirm),
                        ),
                      ),
                      validator: (v) {
                        if (_passwordChanged && v != _newPasswordCtrl.text) {
                          return 'Konfirmasi kata sandi tidak cocok';
                        }
                        return null;
                      },
                    ),
                    if (_hasChanges) ...[
                      const SizedBox(height: AppSpacing.xl),
                      ElevatedButton(
                        onPressed: auth.isLoading ? null : _save,
                        child: auth.isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : const Text('Simpan'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
