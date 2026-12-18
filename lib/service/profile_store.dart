import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class ProfileStore extends ChangeNotifier {
  static const _channel = MethodChannel('alur_malam/profile');
  String name = 'ADMIN';
  String? photoPath;
  bool loggedIn = false;
  final Set<int> selected = {};
  bool get _native =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> restore() async {
    if (!_native) return;
    try {
      final data = await _channel.invokeMapMethod<String, dynamic>('load');
      name = data?['name'] as String? ?? 'ADMIN';
      photoPath = data?['photo'] as String?;
      loggedIn = data?['loggedIn'] as bool? ?? false;
      selected.addAll(
        (data?['selected'] as List? ?? []).map((e) => int.parse(e as String)),
      );
    } on PlatformException {
      /* Keep defaults if storage is unavailable. */
    }
    notifyListeners();
  }

  Future<void> _persist() async {
    if (!_native) return;
    await _channel.invokeMethod<void>('save', {
      'name': name,
      'loggedIn': loggedIn,
      'selected': selected.map((e) => '$e').toList(),
    });
  }

  Future<void> login(String username) async {
    name = username.trim();
    loggedIn = true;
    await _persist();
    notifyListeners();
  }

  Future<void> rename(String value) async {
    if (value.trim().isEmpty) return;
    name = value.trim();
    await _persist();
    notifyListeners();
  }

  Future<void> logout() async {
    loggedIn = false;
    await _persist();
    notifyListeners();
  }

  Future<void> toggle(int id) async {
    if (!selected.add(id)) selected.remove(id);
    notifyListeners();
    await _persist();
  }

  Future<void> choosePhoto() async {
    if (!_native) {
      throw PlatformException(
        code: 'android_only',
        message: 'Pemilihan foto tersedia di Android.',
      );
    }
    final path = await _channel.invokeMethod<String>('pickPhoto');
    if (path != null) {
      photoPath = path;
      notifyListeners();
    }
  }
}
