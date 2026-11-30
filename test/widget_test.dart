import 'package:flutter_test/flutter_test.dart';
import 'package:watar_sakeena/data/library_catalog.dart';
import 'package:watar_sakeena/models/audio_models.dart';

void main() {
  test('LibraryCatalog contains all 24 requested folders across 5 categories', () {
    expect(LibraryCatalog.allFolders.length, 24);
    expect(
      LibraryCatalog.allFolders.where((f) => f.category == MediaCategory.quran).length,
      11,
    );
    expect(
      LibraryCatalog.allFolders.where((f) => f.category == MediaCategory.tawasheeh).length,
      2,
    );
    expect(
      LibraryCatalog.allFolders.where((f) => f.category == MediaCategory.anasheed).length,
      5,
    );
    expect(
      LibraryCatalog.allFolders.where((f) => f.category == MediaCategory.songs).length,
      5,
    );
    expect(
      LibraryCatalog.allFolders.where((f) => f.category == MediaCategory.music).length,
      1,
    );
  });

  test('Smart ZIP auto-sort matches Arabic & English folder names', () {
    expect(LibraryCatalog.matchFolderByText('ام كلثوم/انت عمري.mp3')?.id, 'umm_kulthum');
    expect(LibraryCatalog.matchFolderByText('النقشبندي/مولاي.mp3')?.id, 'naqshbandi');
    expect(LibraryCatalog.matchFolderByText('Maher Zain/Ya Nabi.mp3')?.id, 'maher_zain');
    expect(LibraryCatalog.matchFolderByText('عبدالحليم/اهواك.mp3')?.id, 'abdel_halim');
    expect(LibraryCatalog.matchFolderByText('Kenny G/Lonely Shepherd.mp3')?.id, 'calm_music');
  });
}
