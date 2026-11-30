import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../auth/providers/auth_provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final text = Theme.of(context).textTheme;
    final name = auth.displayName;
    final initial = name.isEmpty ? '?' : name[0].toUpperCase();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.gradientPrimary,
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.25),
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Center(
                          child: Text(
                            initial,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(name.isEmpty ? 'Pengguna' : name,
                          style: text.titleMedium
                              ?.copyWith(color: Colors.white)),
                      Text(auth.email,
                          style: text.bodySmall?.copyWith(
                              color: Colors.white.withOpacity(0.8))),
                    ],
                  ),
                ),
              ),
            ),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            bottom: TabBar(
              controller: _tab,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white.withOpacity(0.6),
              indicatorColor: Colors.white,
              tabs: const [
                Tab(text: 'Nama'),
                Tab(text: 'Email'),
                Tab(text: 'Sandi'),
              ],
            ),
          ),
          SliverFillRemaining(
            child: TabBarView(
              controller: _tab,
              children: const [
                _NameTab(),
                _EmailTab(),
                _PasswordTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NameTab extends StatefulWidget {
  const _NameTab();
  @override
  State<_NameTab> createState() => _NameTabState();
}

class _NameTabState extends State<_NameTab> {
  final _ctrl = TextEditingController();
  final _form = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    _ctrl.text = auth.displayName;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Form(
        key: _form,
        child: Column(
          children: [
            AppCard(
              child: TextFormField(
                controller: _ctrl,
                decoration: const InputDecoration(
                  labelText: 'Nama Tampilan',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                  border: InputBorder.none,
                ),
                validator: (v) =>
                    (v?.trim().isEmpty ?? true) ? 'Nama tidak boleh kosong' : null,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton(
              onPressed: auth.isLoading
                  ? null
                  : () async {
                      if (!_form.currentState!.validate()) return;
                      final ok = await auth.updateDisplayName(_ctrl.text);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(ok
                              ? 'Nama berhasil diperbarui!'
                              : auth.errorMessage ?? 'Gagal.'),
                        ));
                      }
                    },
              child: auth.isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('Simpan Nama'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmailTab extends StatefulWidget {
  const _EmailTab();
  @override
  State<_EmailTab> createState() => _EmailTabState();
}

class _EmailTabState extends State<_EmailTab> {
  final _email = TextEditingController();
  final _pwd = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _pwd.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Form(
        key: _form,
        child: Column(
          children: [
            AppCard(
              child: Column(
                children: [
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email Baru',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: InputBorder.none,
                    ),
                    validator: (v) =>
                        (v?.contains('@') ?? false) ? null : 'Email tidak valid',
                  ),
                  const Divider(),
                  TextFormField(
                    controller: _pwd,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      labelText: 'Kata Sandi Saat Ini',
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: InputBorder.none,
                      suffixIcon: IconButton(
                        icon: Icon(_obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: (v) => (v?.length ?? 0) < 6
                        ? 'Minimal 6 karakter'
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Link verifikasi akan dikirim ke email baru.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton(
              onPressed: auth.isLoading
                  ? null
                  : () async {
                      if (!_form.currentState!.validate()) return;
                      final ok = await auth.updateEmail(
                          _email.text, _pwd.text);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(ok
                              ? 'Link verifikasi dikirim!'
                              : auth.errorMessage ?? 'Gagal.'),
                        ));
                      }
                    },
              child: const Text('Perbarui Email'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PasswordTab extends StatefulWidget {
  const _PasswordTab();
  @override
  State<_PasswordTab> createState() => _PasswordTabState();
}

class _PasswordTabState extends State<_PasswordTab> {
  final _curr = TextEditingController();
  final _newPwd = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _obscure1 = true;
  bool _obscure2 = true;

  @override
  void dispose() {
    _curr.dispose();
    _newPwd.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Form(
        key: _form,
        child: Column(
          children: [
            AppCard(
              child: Column(
                children: [
                  TextFormField(
                    controller: _curr,
                    obscureText: _obscure1,
                    decoration: InputDecoration(
                      labelText: 'Kata Sandi Saat Ini',
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: InputBorder.none,
                      suffixIcon: IconButton(
                        icon: Icon(_obscure1
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined),
                        onPressed: () =>
                            setState(() => _obscure1 = !_obscure1),
                      ),
                    ),
                    validator: (v) =>
                        (v?.length ?? 0) < 6 ? 'Minimal 6 karakter' : null,
                  ),
                  const Divider(),
                  TextFormField(
                    controller: _newPwd,
                    obscureText: _obscure2,
                    decoration: InputDecoration(
                      labelText: 'Kata Sandi Baru',
                      prefixIcon:
                          const Icon(Icons.lock_reset_outlined),
                      border: InputBorder.none,
                      suffixIcon: IconButton(
                        icon: Icon(_obscure2
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined),
                        onPressed: () =>
                            setState(() => _obscure2 = !_obscure2),
                      ),
                    ),
                    validator: (v) =>
                        (v?.length ?? 0) < 6 ? 'Minimal 6 karakter' : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton(
              onPressed: auth.isLoading
                  ? null
                  : () async {
                      if (!_form.currentState!.validate()) return;
                      final ok = await auth.updatePassword(
                          _curr.text, _newPwd.text);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(ok
                              ? 'Kata sandi berhasil diperbarui!'
                              : auth.errorMessage ?? 'Gagal.'),
                        ));
                        if (ok) {
                          _curr.clear();
                          _newPwd.clear();
                        }
                      }
                    },
              child: const Text('Perbarui Kata Sandi'),
            ),
          ],
        ),
      ),
    );
  }
}
