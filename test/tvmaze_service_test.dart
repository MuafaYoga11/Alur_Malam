import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:uts/model/film.dart';
import 'package:uts/service/tvmaze_service.dart';

void main() {
  test('Model menangani genre, gambar, negara, dan rating kosong', () {
    final film = Film.fromJson({'id': 1, 'name': 'Contoh'});
    expect(film.genre, 'Tidak tersedia');
    expect(film.posterUrl, isNull);
    expect(film.flag, '🌐');
    expect(film.rating, isNull);
  });
  test('API memetakan data dan membatasi lima serial', () async {
    final client = MockClient(
      (_) async => http.Response(
        '[${List.generate(7, (i) => '{"id":$i,"name":"Serial $i"}').join(',')}]',
        200,
      ),
    );
    addTearDown(client.close);
    final films = await const TvMazeService().getShows(client: client);
    expect(films.length, 5);
  });
  test('HTTP gagal diteruskan ke halaman retry', () async {
    final client = MockClient((_) async => http.Response('error', 500));
    addTearDown(client.close);
    await expectLater(
      const TvMazeService().getShows(client: client),
      throwsException,
    );
  });
}
