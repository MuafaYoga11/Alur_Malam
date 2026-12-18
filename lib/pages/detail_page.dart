import 'package:flutter/material.dart';

import '../model/film.dart';
import '../service/profile_store.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';

class DetailPage extends StatelessWidget {
  const DetailPage({super.key, required this.film, required this.profile});
  final Film film;
  final ProfileStore profile;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: profile,
    builder: (context, child) => Scaffold(
      backgroundColor: burgundy,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, size) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: size.maxHeight),
              child: Stack(
                children: [
                  Positioned(
                    top: 215,
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: ivory,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(40),
                        ),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: BackCircle(),
                      ),
                      Center(
                        child: Poster(
                          film: film,
                          selected: profile.selected.contains(film.id),
                          onToggle: () => profile.toggle(film.id),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(32, 28, 32, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              film.title,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'Genre : ${film.genre}',
                              style: const TextStyle(fontSize: 18),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              'Premier : ${film.premiered ?? 'Tidak tersedia'}',
                              style: const TextStyle(fontSize: 18),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              'Ended : ${film.ended ?? 'Belum tersedia'}',
                              style: const TextStyle(fontSize: 18),
                            ),
                            const SizedBox(height: 38),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: _metric(
                                    'COUNTRY',
                                    Text(
                                      film.flag,
                                      style: const TextStyle(fontSize: 32),
                                    ),
                                    film.countryName ?? 'Negara tidak tersedia',
                                  ),
                                ),
                                const SizedBox(width: 26),
                                Expanded(
                                  child: _metric(
                                    'RATING',
                                    Text(
                                      film.rating?.toStringAsFixed(1) ?? '—',
                                      style: const TextStyle(fontSize: 25),
                                    ),
                                    'Rating TVMaze',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 170),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  Widget _metric(String label, Widget content, String tooltip) => Column(
    children: [
      FittedBox(
        child: Text(
          label,
          style: const TextStyle(
            fontFamily: 'Cinzel',
            fontSize: 23,
            color: burgundy,
          ),
        ),
      ),
      const SizedBox(height: 12),
      Tooltip(
        message: tooltip,
        child: Container(
          height: 77,
          width: 166,
          decoration: BoxDecoration(
            color: badge,
            borderRadius: BorderRadius.circular(40),
          ),
          alignment: Alignment.center,
          child: content,
        ),
      ),
    ],
  );
}
