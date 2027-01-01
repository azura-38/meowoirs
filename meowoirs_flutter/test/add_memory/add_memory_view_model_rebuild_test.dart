import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/models/cat.dart';
import 'package:meowoirs/data/models/memory.dart';
import 'package:meowoirs/data/providers/database_provider.dart';
import 'package:meowoirs/data/repositories/drift_meowoirs_repository.dart';
import 'package:meowoirs/data/repositories/preferences_repository.dart';
import 'package:meowoirs/features/memories/add_memory_view_model.dart';

void main() {
  late MeowoirsDatabase database;
  late PreferencesRepository prefsRepo;
  late DriftMeowoirsRepository repository;
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    prefsRepo = PreferencesRepository(prefs);
    database = MeowoirsDatabase(NativeDatabase.memory());
    repository = DriftMeowoirsRepository(
      catDao: database.catDao,
      memoryDao: database.memoryDao,
      preferencesRepository: prefsRepo,
    );
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(database),
        repositoryProvider.overrideWithValue(repository),
        preferencesRepositoryProvider.overrideWithValue(prefsRepo),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await database.close();
    prefsRepo.dispose();
  });

  Future<void> flushStreams() async {
    for (var i = 0; i < 6; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }

  group('AddMemoryViewModel rebuild and invalidation safety', () {
    test(
      'create mode with explicit initialCatId survives repeated invalidations without LateInitializationError',
      () async {
        await repository.addCat(
          const Cat(id: 'c1', name: 'Mochi', type: CatType.home, createdAt: 100),
        );
        await repository.addCat(
          const Cat(id: 'c2', name: 'Pamuk', type: CatType.home, createdAt: 200),
        );

        final provider = addMemoryViewModelProvider((
          initialCatId: 'c2',
          memoryId: null,
        ));
        final sub = container.listen(provider, (_, __) {});
        addTearDown(sub.close);

        await flushStreams();
        expect(container.read(provider).selectedCatId, 'c2');
        expect(container.read(provider.notifier).initialCatId, 'c2');
        expect(container.read(provider.notifier).memoryId, isNull);

        container.invalidate(provider);
        await flushStreams();
        expect(container.read(provider).selectedCatId, 'c2');
        expect(container.read(provider).availableCats.length, 2);

        container.invalidate(provider);
        await flushStreams();
        expect(container.read(provider).selectedCatId, 'c2');
        expect(container.read(provider.notifier).initialCatId, 'c2');
      },
    );

    test(
      'create mode with null initialCatId and single cat auto-selects cleanly across invalidation',
      () async {
        await repository.addCat(
          const Cat(id: 'c1', name: 'Mochi', type: CatType.home, createdAt: 100),
        );

        final provider = addMemoryViewModelProvider((
          initialCatId: null,
          memoryId: null,
        ));
        final sub = container.listen(provider, (_, __) {});
        addTearDown(sub.close);

        await flushStreams();
        expect(container.read(provider).selectedCatId, 'c1');

        container.invalidate(provider);
        await flushStreams();
        expect(container.read(provider).selectedCatId, 'c1');
        expect(container.read(provider).isEditMode, isFalse);
      },
    );

    test(
      'edit mode reloads existing memory cleanly across invalidation and updates existing record without duplication',
      () async {
        await repository.addCat(
          const Cat(id: 'c1', name: 'Mochi', type: CatType.home, createdAt: 100),
        );
        await repository.addMemory(
          const Memory(
            id: 'mem-1',
            catId: 'c1',
            catName: 'Mochi',
            note: 'Original note',
            photoUri: '/tmp/original.jpg',
            catMood: 'happy',
            userMood: 'calm',
            createdAt: 1700000000000,
          ),
        );

        final provider = addMemoryViewModelProvider((
          initialCatId: null,
          memoryId: 'mem-1',
        ));
        final sub = container.listen(provider, (_, __) {});
        addTearDown(sub.close);

        await flushStreams();
        expect(container.read(provider).isEditMode, isTrue);
        expect(container.read(provider).selectedCatId, 'c1');
        expect(container.read(provider).note, 'Original note');
        expect(container.read(provider).photoUri, '/tmp/original.jpg');

        // Mutate draft state then invalidate provider
        container.read(provider.notifier).onNoteChanged('Temporary draft');
        expect(container.read(provider).note, 'Temporary draft');

        container.invalidate(provider);
        await flushStreams();

        final rebuilt = container.read(provider);
        expect(rebuilt.isEditMode, isTrue);
        expect(rebuilt.selectedCatId, 'c1');
        expect(rebuilt.note, 'Original note');
        expect(rebuilt.photoUri, '/tmp/original.jpg');
        expect(container.read(provider.notifier).memoryId, 'mem-1');

        // Save edited note after rebuild and verify update in place
        container.read(provider.notifier).onNoteChanged('Updated after rebuild');
        await container.read(provider.notifier).saveMemory(() {});

        final allMemories = await repository.getAllMemories().first;
        expect(allMemories.length, 1);
        expect(allMemories.first.id, 'mem-1');
        expect(allMemories.first.note, 'Updated after rebuild');
      },
    );
  });
}
