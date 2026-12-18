import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../model/film.dart';
import '../service/profile_store.dart';
import '../theme/app_theme.dart';

class Glass extends StatelessWidget {
  const Glass({super.key, required this.child, this.radius = 40});
  final Widget child;
  final double radius;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: Colors.white.withValues(alpha: .4)),
        ),
        child: child,
      ),
    ),
  );
}

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.profile, this.size = 80});
  final ProfileStore profile;
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: ClipOval(
      child: profile.photoPath == null
          ? Icon(Icons.person_outline, color: Colors.white, size: size * .78)
          : Image.file(
              File(profile.photoPath!),
              fit: BoxFit.cover,
              errorBuilder: (_, error, stack) => Icon(
                Icons.person_outline,
                color: Colors.white,
                size: size * .78,
              ),
            ),
    ),
  );
}

class BackCircle extends StatelessWidget {
  const BackCircle({super.key});
  @override
  Widget build(BuildContext context) => IconButton.filled(
    tooltip: 'Kembali',
    style: IconButton.styleFrom(
      backgroundColor: purple,
      foregroundColor: Colors.white,
    ),
    onPressed: () => Navigator.pop(context),
    icon: const Icon(Icons.arrow_back),
  );
}

class Poster extends StatelessWidget {
  const Poster({
    super.key,
    required this.film,
    required this.selected,
    required this.onToggle,
    this.onOpen,
    this.width = 160,
  });
  final Film film;
  final bool selected;
  final VoidCallback onToggle;
  final VoidCallback? onOpen;
  final double width;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: width * 1.46,
    child: Stack(
      children: [
        Positioned.fill(
          bottom: width * .13,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: gold,
              borderRadius: BorderRadius.circular(28),
            ),
          ),
        ),
        Positioned(
          top: width * .24,
          left: 0,
          right: 0,
          bottom: 0,
          child: Semantics(
            button: onOpen != null,
            label: 'Detail ${film.title}',
            child: GestureDetector(
              onTap: onOpen,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: ColoredBox(
                  color: placeholder,
                  child: film.posterUrl == null
                      ? const SizedBox.expand()
                      : Image.network(
                          film.posterUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, error, stack) =>
                              const SizedBox.expand(),
                        ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          right: 0,
          top: 0,
          child: IconButton(
            tooltip: selected ? 'Batalkan pilihan' : 'Pilih serial',
            visualDensity: VisualDensity.compact,
            onPressed: onToggle,
            icon: Icon(selected ? Icons.check : Icons.add, size: 20),
          ),
        ),
      ],
    ),
  );
}
