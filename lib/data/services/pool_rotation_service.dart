import '../../core/constants/game_constants.dart';
import '../models/game_progress.dart';
import 'storage_service.dart';

class PoolRotationService {
  PoolRotationService(this._storageService);

  final StorageService _storageService;

  int currentPoolIndex(GameProgress progress, String categoryId) {
    final category = GameConstants.categories.firstWhere(
      (item) => item.id == categoryId,
      orElse: () => throw ArgumentError.value(
        categoryId,
        'categoryId',
        'Unknown question category',
      ),
    );
    final poolCount = category.pools.length;
    if (poolCount == 0) {
      throw StateError('No question pools configured for $categoryId');
    }
    final storedIndex = progress.poolIndexFor(categoryId);
    return ((storedIndex % poolCount) + poolCount) % poolCount;
  }

  Future<GameProgress> rotatePool(
    GameProgress current,
    String categoryId,
  ) async {
    final int currentIndex = currentPoolIndex(current, categoryId);
    final category = GameConstants.categories.firstWhere(
      (item) => item.id == categoryId,
    );
    // Keep a monotonically increasing retry counter. QuestionRepository
    // uses it to select a different window even when only one asset exists.
    final int nextIndex = currentIndex + 1;
    final Map<String, int> updatedMap = Map<String, int>.from(
      current.poolIndexByCategory,
    )..[categoryId] = nextIndex;

    final GameProgress updated = current.copyWith(
      poolIndexByCategory: updatedMap,
    );
    await _storageService.saveProgress(updated);
    return updated;
  }
}
