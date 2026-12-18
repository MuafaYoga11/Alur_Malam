import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../model/film.dart';
import '../service/profile_store.dart';
import '../service/tvmaze_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'detail_page.dart';
import 'settings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.profile, this.loadShows});
  final ProfileStore profile;
  final Future<List<Film>> Function()? loadShows;
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Film>> _shows;
  final _extent = ValueNotifier<double>(.6);
  @override
  void initState() {
    super.initState();
    _shows = _load();
  }

  @override
  void dispose() {
    _extent.dispose();
    super.dispose();
  }

  Future<List<Film>> _load() =>
      (widget.loadShows ?? const TvMazeService().getShows)();
  Future<void> _refresh() async {
    final next = _load();
    setState(() {
      _shows = next;
    });
    try {
      await next;
    } catch (_) {
      /* FutureBuilder handles error. */
    }
  }

  void _open(Film film) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => DetailPage(film: film, profile: widget.profile),
    ),
  );

  Widget _avatar() => AnimatedBuilder(
    animation: _extent,
    builder: (context, child) {
      final hidden = _extent.value > .62;
      return IgnorePointer(
        ignoring: hidden,
        child: Opacity(
          opacity: hidden ? 0 : 1,
          child: Center(
            child: SizedBox(
              width: 132,
              height: 116,
              child: Stack(
                children: [
                  Center(
                    child: Glass(
                      radius: 60,
                      child: ProfileAvatar(profile: widget.profile, size: 116),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: IconButton.filled(
                      tooltip: 'Pengaturan',
                      style: IconButton.styleFrom(
                        backgroundColor: purple,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => SettingsPage(profile: widget.profile),
                        ),
                      ),
                      icon: const Icon(Icons.settings_outlined),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _catalog(ScrollController scroll, double width) => Container(
    decoration: const BoxDecoration(
      color: ivory,
      borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
    ),
    clipBehavior: Clip.antiAlias,
    child: FutureBuilder<List<Film>>(
      future: _shows,
      builder: (context, snapshot) {
        final films = snapshot.data ?? [];
        return RefreshIndicator(
          onRefresh: _refresh,
          color: burgundy,
          child: CustomScrollView(
            controller: scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 60,
                        height: 7,
                        margin: const EdgeInsets.only(top: 10, bottom: 20),
                        decoration: BoxDecoration(
                          color: placeholder,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(32, 0, 24, 24),
                      child: Text('SERIAL TV', style: heading),
                    ),
                  ],
                ),
              ),
              if (snapshot.connectionState == ConnectionState.waiting)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(color: burgundy),
                  ),
                )
              else if (snapshot.hasError || films.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            snapshot.hasError
                                ? 'Serial gagal dimuat. Periksa koneksi internet.'
                                : 'Belum ada serial.',
                            textAlign: TextAlign.center,
                          ),
                          TextButton(
                            onPressed: _refresh,
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    32,
                    0,
                    32,
                    24 + MediaQuery.viewPaddingOf(context).bottom,
                  ),
                  sliver: SliverList.separated(
                    itemCount: films.length,
                    separatorBuilder: (_, index) => const SizedBox(height: 18),
                    itemBuilder: (context, index) {
                      final film = films[index];
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Poster(
                            film: film,
                            width: (width * .39).clamp(100, 166),
                            selected: widget.profile.selected.contains(film.id),
                            onToggle: () => widget.profile.toggle(film.id),
                            onOpen: () => _open(film),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: InkWell(
                              onTap: () => _open(film),
                              child: Padding(
                                padding: const EdgeInsets.only(top: 10),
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
                                    const SizedBox(height: 8),
                                    Text(
                                      film.genre,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.profile,
    builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: burgundy,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: ivory,
        systemNavigationBarIconBrightness: Brightness.dark,
        systemNavigationBarDividerColor: ivory,
      ),
      child: Scaffold(
        backgroundColor: burgundy,
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, size) => Stack(
              children: [
                Positioned(
                  top: size.maxHeight * .11,
                  left: 20,
                  right: 20,
                  child: Column(
                    children: [
                      const FittedBox(
                        child: Text(
                          'Alur Malam',
                          style: TextStyle(
                            fontFamily: 'Cinzel',
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: gold,
                          ),
                        ),
                      ),
                      Text(
                        'WELCOME ${widget.profile.name.toUpperCase()}',
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Ndot57Caps',
                          fontSize: 24,
                          color: gold,
                        ),
                      ),
                    ],
                  ),
                ),
                NotificationListener<DraggableScrollableNotification>(
                  onNotification: (notification) {
                    _extent.value = notification.extent;
                    return false;
                  },
                  child: DraggableScrollableSheet(
                    initialChildSize: .6,
                    minChildSize: .6,
                    maxChildSize: .94,
                    snap: true,
                    snapSizes: const [.6, .94],
                    builder: (context, scroll) =>
                        _catalog(scroll, size.maxWidth),
                  ),
                ),
                Positioned(
                  top: size.maxHeight * .4 - 82,
                  left: 0,
                  right: 0,
                  child: _avatar(),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
