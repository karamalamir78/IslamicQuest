import '../../core/constants/game_constants.dart';
import '../models/game_progress.dart';
import 'storage_service.dart';

class PoolRotationService {
  PoolRotationService(this._storageService);

  final StorageService _storageService;

  int currentPoolIndex(GameProgress progress, String categoryId) {
    return progress.poolIndexFor(categoryId) % GameConstants.poolsPerCategory;
  }

  Future<GameProgress> rotatePool(
    GameProgress current,
    String categoryId,
  ) async {
    final int currentIndex = currentPoolIndex(current, categoryId);
    final int nextIndex = (currentIndex + 1) % GameConstants.poolsPerCategory;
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
