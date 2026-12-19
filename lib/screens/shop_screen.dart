
import 'package:flutter/material.dart';

import '../game/game_save_data.dart';
import '../game/skin_catalog.dart';
import '../services/shop_service.dart';
import '../widgets/ad_banner_slot.dart';
import '../widgets/rewarded_ad_button.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final ShopService _shopService = ShopService();

  GameSaveData _data = const GameSaveData();
  bool _loading = true;
  bool _busy = false;

  static const Color background = Color(0xFF171D20);
  static const Color surface = Color(0xFF263438);
  static const Color accent = Color(0xFF55D6BE);
  static const Color orange = Color(0xFFFFB45C);
  static const Color cream = Color(0xFFE8E9DF);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final result = await _shopService.loadData();

      if (!mounted) return;

      setState(() {
        _data = result;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      _showMessage('بارگذاری اطلاعات ناموفق بود.');
    }
  }

  bool _ownsSkin(String id) {
    return _data.ownedSkins.contains(id);
  }

  Future<void> _buyOrSelectSkin(SkinData skin) async {
    if (_busy) return;

    setState(() {
      _busy = true;
    });

    try {
      final result = await _shopService.buyOrSelectSkin(skin.id);

      if (!mounted) return;

      setState(() {
        _data = result.data;
      });

      switch (result.status) {
        case ShopResultStatus.purchased:
          _showMessage('اسکین ${skin.name} خریداری شد.');
          break;
        case ShopResultStatus.selected:
          _showMessage('اسکین ${skin.name} انتخاب شد.');
          break;
        case ShopResultStatus.alreadySelected:
          break;
        case ShopResultStatus.insufficientCoins:
          _showMessage('سکه کافی نداری.');
          break;
        case ShopResultStatus.invalidSkin:
          _showMessage('این اسکین معتبر نیست.');
          break;
        case ShopResultStatus.invalidAmount:
          _showMessage('مقدار سکه معتبر نیست.');
          break;
        case ShopResultStatus.saveFailed:
          _showMessage('ذخیره اطلاعات ناموفق بود.');
          break;
      }
    } catch (_) {
      if (mounted) {
        _showMessage('خطا در انجام عملیات فروشگاه.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  Future<bool> _handleRewardEarned(int amount) async {
    if (amount <= 0 || _busy) return false;

    setState(() {
      _busy = true;
    });

    try {
      final result = await _shopService.addCoins(amount);

      if (!mounted) return false;

      if (!result.succeeded) {
        setState(() {
          _data = result.data;
        });
        _showMessage('افزودن سکه ناموفق بود.');
        return false;
      }

      setState(() {
        _data = result.data;
      });

      return true;
    } catch (_) {
      if (mounted) {
        _showMessage('خطا در افزودن سکه‌ها.');
      }
      return false;
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: surface,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: cream,
        elevation: 0,
        title: const Text(
          'فروشگاه',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: 0.4,
          ),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: accent),
            )
          : Column(
              children: [
                _buildHeader(),
                _buildWallet(),
                const AdBannerSlot(placement: 'shop'),
                RewardedAdButton(
                  onRewardEarned: _handleRewardEarned,
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
                    itemCount: SkinCatalog.skins.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 13,
                      mainAxisSpacing: 13,
                      childAspectRatio: 0.72,
                    ),
                    itemBuilder: (context, index) {
                      return _buildSkinCard(
                        SkinCatalog.skins[index],
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'COLLECTION',
            style: TextStyle(
              color: accent,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 2.5,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'کلکسیون اسکین‌ها',
            style: TextStyle(
              color: cream,
              fontSize: 23,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'ظاهر توپت رو انتخاب کن و سبک خودت رو بساز.',
            style: TextStyle(
              color: cream.withValues(alpha: 0.65),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWallet() {
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 0, 18, 5),
      padding: const EdgeInsets.symmetric(
        horizontal: 17,
        vertical: 15,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF28564F),
            Color(0xFF263F3D),
            Color(0xFF222F32),
          ],
        ),
        border: Border.all(
          color: accent.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.monetization_on_rounded,
              color: accent,
              size: 27,
            ),
          ),
          const SizedBox(width: 13),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'موجودی کیف پول',
                  style: TextStyle(
                    color: cream,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'سکه‌های قابل استفاده',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${_data.totalCoins}',
            style: const TextStyle(
              color: accent,
              fontSize: 25,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(width: 5),
          const Text(
            'COINS',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkinCard(SkinData skin) {
    final owned = _ownsSkin(skin.id);
    final selected = _data.selectedSkinId == skin.id;

    return Container(
      padding: const EdgeInsets.fromLTRB(11, 12, 11, 11),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: selected
              ? accent.withValues(alpha: 0.9)
              : Colors.white.withValues(alpha: 0.09),
          width: selected ? 1.7 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                skin.id.toUpperCase(),
                style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 8,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              if (selected)
                const Icon(
                  Icons.verified_rounded,
                  color: accent,
                  size: 17,
                )
              else if (owned)
                const Icon(
                  Icons.check_circle_outline_rounded,
                  color: Colors.white54,
                  size: 16,
                ),
            ],
          ),
          Expanded(
            child: Center(
              child: Container(
                width: 77,
                height: 77,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    center: const Alignment(-0.3, -0.35),
                    radius: 0.85,
                    colors: [
                      Colors.white.withValues(alpha: 0.85),
                      skin.color,
                      skin.color.withValues(alpha: 0.75),
                    ],
                    stops: const [0, 0.22, 1],
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: skin.glowColor.withValues(alpha: 0.35),
                      blurRadius: 23,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Center(
                  child: Container(
                    width: 15,
                    height: 15,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.65),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Text(
            skin.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: cream,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            owned ? 'در کلکسیون تو' : '${skin.price} سکه',
            style: TextStyle(
              color: owned ? Colors.white54 : orange,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 37,
            child: ElevatedButton(
              onPressed: _busy || selected
                  ? null
                  : () => _buyOrSelectSkin(skin),
              style: ElevatedButton.styleFrom(
                backgroundColor: selected ? surface : accent,
                foregroundColor: background,
                disabledBackgroundColor:
                    selected ? accent.withValues(alpha: 0.18) : surface,
                disabledForegroundColor:
                    selected ? accent : Colors.white38,
                elevation: 0,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              child: Text(
                selected
                    ? 'انتخاب شده'
                    : owned
                        ? 'انتخاب اسکین'
                        : 'خرید اسکین',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
