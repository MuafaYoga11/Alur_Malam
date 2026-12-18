import 'package:flutter/material.dart';

import '../service/profile_store.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.profile});
  final ProfileStore profile;
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final _name = TextEditingController(text: widget.profile.name);
  bool _busy = false;
  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _perform(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Perubahan gagal disimpan. Silakan coba lagi.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Nama wajib diisi.')));
      return;
    }
    await widget.profile.rename(_name.text);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.profile,
    builder: (context, child) => Scaffold(
      backgroundColor: burgundy,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      BackCircle(),
                      SizedBox(width: 8),
                      Text(
                        'Setting',
                        style: TextStyle(
                          color: gold,
                          fontSize: 30,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'Photo Profil',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: Semantics(
                      button: true,
                      label: 'Ganti foto profil',
                      child: GestureDetector(
                        onTap: _busy
                            ? null
                            : () => _perform(widget.profile.choosePhoto),
                        child: Container(
                          width: 318,
                          height: 318,
                          decoration: BoxDecoration(
                            color: placeholder,
                            borderRadius: BorderRadius.circular(40),
                          ),
                          alignment: Alignment.center,
                          child: ProfileAvatar(
                            profile: widget.profile,
                            size: 202,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Nama',
                    style: TextStyle(color: Colors.white, fontSize: 23),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _name,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _perform(_save),
                    onTapOutside: (_) {
                      FocusScope.of(context).unfocus();
                      _perform(_save);
                    },
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: placeholder,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(40),
                        borderSide: BorderSide.none,
                      ),
                      suffixIcon: IconButton(
                        tooltip: 'Simpan nama',
                        onPressed: _busy ? null : () => _perform(_save),
                        icon: const Icon(Icons.check, color: purple),
                      ),
                    ),
                  ),
                  const SizedBox(height: 64),
                  Glass(
                    child: SizedBox(
                      width: double.infinity,
                      height: 73,
                      child: TextButton.icon(
                        onPressed: _busy
                            ? null
                            : () => _perform(() async {
                                await widget.profile.logout();
                                if (context.mounted) {
                                  Navigator.of(context)
                                      .popUntil((route) => route.isFirst);
                                }
                              }),
                        icon: const Icon(
                          Icons.logout,
                          color: Colors.white,
                          size: 30,
                        ),
                        label: const Text(
                          'Logout',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
