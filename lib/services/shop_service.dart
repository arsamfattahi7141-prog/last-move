
import '../game/game_save_data.dart';
import '../game/skin_catalog.dart';
import 'save_service.dart';

enum ShopResultStatus {
  purchased,
  selected,
  alreadySelected,
  insufficientCoins,
  invalidSkin,
  invalidAmount,
  saveFailed,
}

class ShopOperationResult {
  final ShopResultStatus status;
  final GameSaveData data;

  const ShopOperationResult({
    required this.status,
    required this.data,
  });

  bool get succeeded =>
      status == ShopResultStatus.purchased ||
      status == ShopResultStatus.selected ||
      status == ShopResultStatus.alreadySelected;
}

class ShopService {
  final SaveService _saveService;

  ShopService({SaveService? saveService})
      : _saveService = saveService ?? SaveService();

  Future<GameSaveData> loadData() {
    return _saveService.load();
  }

  Future<ShopOperationResult> buyOrSelectSkin(
    String skinId,
  ) async {
    final matchingSkins = SkinCatalog.skins.where(
      (item) => item.id == skinId,
    );

    if (matchingSkins.isEmpty) {
      return ShopOperationResult(
        status: ShopResultStatus.invalidSkin,
        data: await _saveService.load(),
      );
    }

    final skin = matchingSkins.first;
    final currentData = await _saveService.load();

    if (currentData.ownedSkins.contains(skinId)) {
      if (currentData.selectedSkinId == skinId) {
        return ShopOperationResult(
          status: ShopResultStatus.alreadySelected,
          data: currentData,
        );
      }

      final updatedData = _copyData(
        currentData,
        selectedSkinId: skinId,
      );

      return _saveUpdatedData(
        updatedData,
        ShopResultStatus.selected,
      );
    }

    if (currentData.totalCoins < skin.price) {
      return ShopOperationResult(
        status: ShopResultStatus.insufficientCoins,
        data: currentData,
      );
    }

    final updatedOwnedSkins = [
      ...currentData.ownedSkins,
      skinId,
    ];

    final updatedData = _copyData(
      currentData,
      totalCoins: currentData.totalCoins - skin.price,
      ownedSkins: updatedOwnedSkins,
      unlockedSkins: updatedOwnedSkins.length - 1,
      selectedSkinId: skinId,
    );

    return _saveUpdatedData(
      updatedData,
      ShopResultStatus.purchased,
    );
  }

  Future<ShopOperationResult> addCoins(int amount) async {
    if (amount <= 0) {
      return ShopOperationResult(
        status: ShopResultStatus.invalidAmount,
        data: await _saveService.load(),
      );
    }

    final currentData = await _saveService.load();

    final updatedData = _copyData(
      currentData,
      totalCoins: currentData.totalCoins + amount,
    );

    return _saveUpdatedData(
      updatedData,
      ShopResultStatus.selected,
    );
  }

  Future<ShopOperationResult> _saveUpdatedData(
    GameSaveData updatedData,
    ShopResultStatus successStatus,
  ) async {
    try {
      final saved = await _saveService.save(updatedData);

      if (!saved) {
        return ShopOperationResult(
          status: ShopResultStatus.saveFailed,
          data: await _saveService.load(),
        );
      }

      return ShopOperationResult(
        status: successStatus,
        data: updatedData,
      );
    } catch (_) {
      GameSaveData fallbackData;
      try {
        fallbackData = await _saveService.load();
      } catch (_) {
        fallbackData = updatedData;
      }

      return ShopOperationResult(
        status: ShopResultStatus.saveFailed,
        data: fallbackData,
      );
    }
  }

  GameSaveData _copyData(
    GameSaveData data, {
    int? totalCoins,
    int? unlockedSkins,
    List<String>? ownedSkins,
    String? selectedSkinId,
  }) {
    return GameSaveData(
      schemaVersion: data.schemaVersion,
      highScore: data.highScore,
      totalCoins: totalCoins ?? data.totalCoins,
      gamesPlayed: data.gamesPlayed,
      unlockedSkins: unlockedSkins ?? data.unlockedSkins,
      ownedSkins: ownedSkins ?? data.ownedSkins,
      selectedSkinId: selectedSkinId ?? data.selectedSkinId,
      ownedTrails: data.ownedTrails,
      selectedTrailId: data.selectedTrailId,
      completedMissions: data.completedMissions,
      dailyMissionProgress: data.dailyMissionProgress,
      dailyMissionDate: data.dailyMissionDate,
      soundEnabled: data.soundEnabled,
      vibrationEnabled: data.vibrationEnabled,
      controlSensitivity: data.controlSensitivity,
    );
  }
}
