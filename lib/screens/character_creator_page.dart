import 'package:flutter/material.dart';

import '../models/models.dart';
import '../models/avatar_outfit.dart';
import '../services/auth_service.dart';
import '../services/sound_service.dart';
import '../services/store.dart';
import '../widgets/app_backdrop.dart';
import '../widgets/character_avatar.dart';
import '../widgets/avatar_backgrounds.dart';

/// The student's finished design.
class CharacterDesign {
  const CharacterDesign({
    required this.hair,
    required this.skin,
    required this.hairColor,
    required this.top,
    required this.bottom,
    required this.shoes,
    required this.backpack,
    required this.color,
    required this.accessory,
    required this.style,
    required this.background,
  });

  final AvatarHair hair;
  final int skin;
  final int hairColor;
  final AvatarTop top;
  final AvatarBottom bottom;
  final AvatarShoes shoes;
  final AvatarBackpack backpack;
  final int color;
  final AvatarAccessory accessory;
  final AvatarStyle? style;
  final AvatarBackground background;
}

/// Avatar Studio: a cosmic two-panel character creator. The left panel
/// previews the character with level/XP and stats; the right panel is a
/// tabbed grid of live option thumbnails (Face, Hair, Clothes,
/// Accessories). Every option repaints the preview instantly.
class CharacterCreatorPage extends StatefulWidget {
  const CharacterCreatorPage({
    super.key,
    this.onDone,
    this.initialHair = AvatarHair.short,
    this.initialSkin = 0xFFF3D0B0,
    this.initialHairColor = 0xFF2B2421,
    this.initialTop = AvatarTop.tshirt,
    this.initialBottom = AvatarBottom.shorts,
    this.initialShoes = AvatarShoes.slippers,
    this.initialBackpack = AvatarBackpack.none,
    this.initialAccessory = AvatarAccessory.none,
    this.initialStyle,
    this.initialColor = 0xFF2F5FD0,
    this.initialBackground = AvatarBackground.none,
    this.displayName = 'Your Character',
    this.level = 1,
    this.xp = 0,
    this.xpToNext = 100,
  });

  final ValueChanged<CharacterDesign>? onDone;

  /// Current look, so reopening the creator shows what they have now.
  final AvatarHair initialHair;
  final int initialSkin;
  final int initialHairColor;
  final AvatarTop initialTop;
  final AvatarBottom initialBottom;
  final AvatarShoes initialShoes;
  final AvatarBackpack initialBackpack;
  final AvatarAccessory initialAccessory;
  final AvatarStyle? initialStyle;
  final int initialColor;
  final AvatarBackground initialBackground;

  /// Optional identity shown on the left panel.
  final String displayName;
  final int level;
  final int xp;
  final int xpToNext;

  @override
  State<CharacterCreatorPage> createState() => _CharacterCreatorPageState();
}

class _CharacterCreatorPageState extends State<CharacterCreatorPage> {
  // Working copy of the look; starts from the account's current design.
  late AvatarHair hair = widget.initialHair;
  late int skin = widget.initialSkin;
  late int hairColor = widget.initialHairColor;
  late AvatarTop top = widget.initialTop;
  late AvatarBottom bottom = widget.initialBottom;
  late AvatarShoes shoes = widget.initialShoes;
  late AvatarBackpack backpack = widget.initialBackpack;
  late AvatarAccessory accessory = widget.initialAccessory;
  late AvatarStyle? style = widget.initialStyle;
  late int color = widget.initialColor;
  late AvatarBackground background = widget.initialBackground;

  int _tab = 0;

  static const _tabs = [
    ('Look', Icons.face_retouching_natural_rounded),
    ('Outfit', Icons.checkroom_rounded),
    ('Extras', Icons.auto_awesome_rounded),
    ('Pet', Icons.pets_rounded),
    ('Scene', Icons.image_rounded),
  ];

  static const _palette = [
    0xFF2F5FD0, // blue
    0xFFE94F8A, // pink
    0xFF43A047,
    0xFFFF9800,
    0xFF8E24AA,
    0xFFE53935,
    0xFF00ACC1,
    0xFF7E57C2,
  ];

  static const _skins = [
    0xFFF9E4CE,
    0xFFF3D0B0,
    0xFFE0AC7E,
    0xFFB97A4E,
    0xFF8A5A3B,
    0xFF5C3A26,
  ];

  static const _hairColors = [
    0xFF2B2421, // black
    0xFF5C4130, // brown
    0xFFC9A15A, // blonde
    0xFFB5532E, // auburn
    0xFF7C4DFF, // violet
    0xFF2F8FD9, // blue
  ];

  static const Map<String, int> _shopPrices = {
    'hair:curly': 25,
    'hair:braids': 30,
    'top:jacket': 40,
    'bottom:skirt': 30,
    'shoes:boots': 25,
    'backpack:cute': 35,
    'accessory:catEars': 30,
    'accessory:visor': 20,
    'style:cyborg': 50,
    'style:alien': 50,
    'background:epic': 30,
    'background:legendary': 50,
  };

  Account? get _me => AuthService.instance.current;

  int? _price(String id) => _shopPrices[id];

  bool _locked(String id) {
    final price = _price(id);
    if (price == null) return false;
    final me = _me;
    return me == null || !me.ownedCosmetics.contains(id);
  }

  Future<void> _choose(String id, VoidCallback apply) async {
    final price = _price(id);
    final me = _me;
    if (price != null && me != null && !me.ownedCosmetics.contains(id)) {
      if (me.progressPoints < price) {
        _toast(
          'You need ${price - me.progressPoints} more points to unlock this.',
        );
        return;
      }
      final updated = me.copyWith(
        progressPoints: me.progressPoints - price,
        ownedCosmetics: {...me.ownedCosmetics, id},
      );
      await AppStore.instance.updateAccount(updated);
      AuthService.instance.current = updated;
      if (!mounted) return;
      SoundService.instance.unlock();
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Unlocked for $price points!')));
    }
    if (!mounted) return;
    setState(apply);
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  static const _accent = Color(0xFF33E1FF);
  static const _purple = Color(0xFF8B5CF6);
  static const _panelBorder = Color(0xFF2A3566);

  String _label(Enum e) {
    final spaced = e.name.replaceAllMapped(RegExp(r'[A-Z]'), (m) => ' ${m[0]}');
    return spaced[0].toUpperCase() + spaced.substring(1);
  }

  void _soon(String what) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$what is coming soon!'),
        backgroundColor: const Color(0xFF1B2450),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ---- Live mini-thumbnail of the character with one override -------------
  Widget _thumb({
    AvatarHair? h,
    int? sk,
    int? hc,
    AvatarTop? t,
    AvatarBottom? b,
    AvatarShoes? sh,
    AvatarBackpack? bag,
    AvatarAccessory? acc,
    int? col,
    double size = 56,
  }) => CharacterAvatar(
    style: style,
    color: col ?? color,
    accessory: acc ?? accessory,
    hair: h ?? hair,
    skin: sk ?? skin,
    hairColor: hc ?? hairColor,
    top: t ?? top,
    bottom: b ?? bottom,
    shoes: sh ?? shoes,
    backpack: bag ?? backpack,
    size: size,
  );

  // Style can be null, so head-style tiles force an explicit value.
  Widget _styleThumb(AvatarStyle? st, {double size = 56}) => CharacterAvatar(
    style: st,
    color: color,
    accessory: accessory,
    hair: hair,
    skin: skin,
    hairColor: hairColor,
    top: top,
    bottom: bottom,
    shoes: shoes,
    backpack: backpack,
    size: size,
  );

  // Live mini preview of a scene background with the character on top.
  Widget _bgThumb(AvatarBackground bg, {double size = 56}) => ClipRRect(
    borderRadius: BorderRadius.circular(10),
    child: SizedBox(
      width: size,
      height: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (bg != AvatarBackground.none)
            AvatarBackgroundView(background: bg)
          else
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.14),
                    Colors.white.withValues(alpha: 0.05),
                  ],
                ),
              ),
            ),
          Center(child: _thumb(size: size * 0.74)),
        ],
      ),
    ),
  );

  // ---- Reusable option tile ------------------------------------------------
  Widget _tile({
    required bool selected,
    required VoidCallback onTap,
    required Widget child,
    String? label,
    bool locked = false,
    int? price,
  }) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 84,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF161F45),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: locked
              ? Colors.amber.withValues(alpha: 0.7)
              : selected
              ? _accent
              : _panelBorder,
          width: selected ? 2.5 : 1.4,
        ),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: _accent.withValues(alpha: 0.45),
                  blurRadius: 12,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 56,
            width: 56,
            child: Center(
              child: Opacity(opacity: locked ? 0.45 : 1, child: child),
            ),
          ),
          if (label != null) ...[
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                color: selected ? Colors.white : Colors.white70,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ],
          if (locked && price != null) ...[
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lock, size: 10, color: Colors.amber.shade400),
                  const SizedBox(width: 2),
                  Text(
                    '$price pts',
                    style: TextStyle(
                      fontSize: 9,
                      color: Colors.amber.shade400,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    ),
  );

  Widget _swatch(int c) => Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(
      color: Color(c),
      shape: BoxShape.circle,
      border: Border.all(
        color: c == color ? Colors.white : Colors.white24,
        width: c == color ? 3 : 1,
      ),
      boxShadow: c == color
          ? [BoxShadow(color: Color(c).withValues(alpha: 0.6), blurRadius: 10)]
          : null,
    ),
  );

  // ---- A titled card holding a row/wrap of options -------------------------
  Widget _section(String title, List<Widget> children) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.04),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 10, runSpacing: 10, children: children),
      ],
    ),
  );

  Widget _dotSwatch(int c, bool selected) => Container(
    width: 38,
    height: 38,
    decoration: BoxDecoration(
      color: Color(c),
      shape: BoxShape.circle,
      border: Border.all(
        color: selected ? Colors.white : Colors.white24,
        width: selected ? 3 : 1,
      ),
      boxShadow: selected
          ? [BoxShadow(color: Color(c).withValues(alpha: 0.6), blurRadius: 10)]
          : null,
    ),
  );

  // ---- Per-tab option bodies ----------------------------------------------
  Widget _lookOptions() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _section('Skin Tone', [
        for (final c in _skins)
          GestureDetector(
            onTap: () => setState(() => skin = c),
            child: _dotSwatch(c, c == skin),
          ),
      ]),
      _section('Hair Style', [
        for (final h in AvatarHair.values)
          _tile(
            selected: h == hair,
            locked: _locked('hair:${h.name}'),
            price: _price('hair:${h.name}'),
            onTap: () => _choose('hair:${h.name}', () => hair = h),
            label: _label(h),
            child: _thumb(h: h, size: 52),
          ),
      ]),
      _section('Hair Color', [
        for (final c in _hairColors)
          GestureDetector(
            onTap: () => setState(() => hairColor = c),
            child: _dotSwatch(c, c == hairColor),
          ),
      ]),
    ],
  );

  Widget _clothesOptions() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _section('Top', [
        for (final v in AvatarTop.values)
          _tile(
            selected: v == top,
            locked: _locked('top:${v.name}'),
            price: _price('top:${v.name}'),
            onTap: () => _choose('top:${v.name}', () => top = v),
            label: _label(v),
            child: _thumb(t: v, size: 52),
          ),
      ]),
      _section('Bottoms', [
        for (final v in AvatarBottom.values)
          _tile(
            selected: v == bottom,
            locked: _locked('bottom:${v.name}'),
            price: _price('bottom:${v.name}'),
            onTap: () => _choose('bottom:${v.name}', () => bottom = v),
            label: _label(v),
            child: _thumb(b: v, size: 52),
          ),
      ]),
      _section('Shoes', [
        for (final v in AvatarShoes.values)
          _tile(
            selected: v == shoes,
            locked: _locked('shoes:${v.name}'),
            price: _price('shoes:${v.name}'),
            onTap: () => _choose('shoes:${v.name}', () => shoes = v),
            label: _label(v),
            child: _thumb(sh: v, size: 52),
          ),
      ]),
      _section('Bag', [
        for (final v in AvatarBackpack.values)
          _tile(
            selected: v == backpack,
            locked: _locked('backpack:${v.name}'),
            price: _price('backpack:${v.name}'),
            onTap: () => _choose('backpack:${v.name}', () => backpack = v),
            label: _label(v),
            child: _thumb(bag: v, size: 52),
          ),
      ]),
      _section('Outfit Color', [
        for (final c in _palette)
          GestureDetector(
            onTap: () => setState(() => color = c),
            child: _swatch(c),
          ),
      ]),
    ],
  );

  Widget _extrasOptions() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _section('Head Style', [
        _tile(
          selected: style == null,
          onTap: () => setState(() => style = null),
          label: 'None',
          child: _styleThumb(null, size: 52),
        ),
        for (final v in AvatarStyle.values)
          _tile(
            selected: v == style,
            locked: _locked('style:${v.name}'),
            price: _price('style:${v.name}'),
            onTap: () => _choose('style:${v.name}', () => style = v),
            label: _label(v),
            child: _styleThumb(v, size: 52),
          ),
      ]),
      _section('Accessories', [
        for (final v in AvatarAccessory.values)
          _tile(
            selected: v == accessory,
            locked: _locked('accessory:${v.name}'),
            price: _price('accessory:${v.name}'),
            onTap: () => _choose('accessory:${v.name}', () => accessory = v),
            label: _label(v),
            child: _thumb(acc: v, size: 52),
          ),
      ]),
      _section('Accent Color', [
        for (final c in _palette)
          GestureDetector(
            onTap: () => setState(() => color = c),
            child: _swatch(c),
          ),
      ]),
    ],
  );

  Widget _comingSoon(String emoji, String title, String note) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(emoji, style: const TextStyle(fontSize: 56)),
        const SizedBox(height: 12),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          note,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white60, fontSize: 13),
        ),
      ],
    ),
  );

  Widget _backgroundOptions() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _section('Scene Backgrounds', [
        for (final bg in AvatarBackground.values)
          _tile(
            selected: bg == background,
            locked: _locked('background:${bg.name}'),
            price: _price('background:${bg.name}'),
            onTap: () =>
                _choose('background:${bg.name}', () => background = bg),
            label: _label(bg),
            child: _bgThumb(bg, size: 56),
          ),
      ]),
      _section('Preview', [
        SizedBox(
          width: 220,
          height: 190,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (background != AvatarBackground.none)
                  AvatarBackgroundView(background: background)
                else
                  Container(color: Colors.white.withValues(alpha: 0.06)),
                Center(child: _thumb(size: 130)),
              ],
            ),
          ),
        ),
      ]),
    ],
  );

  Widget _tabBody() {
    switch (_tab) {
      case 0:
        return _lookOptions();
      case 1:
        return _clothesOptions();
      case 2:
        return _extrasOptions();
      case 3:
        return _comingSoon('🐱', 'Pets', 'Companion pets are coming soon!');
      default:
        return _backgroundOptions();
    }
  }

  void _reset() {
    setState(() {
      hair = widget.initialHair;
      skin = widget.initialSkin;
      hairColor = widget.initialHairColor;
      top = widget.initialTop;
      bottom = widget.initialBottom;
      shoes = widget.initialShoes;
      backpack = widget.initialBackpack;
      accessory = widget.initialAccessory;
      style = widget.initialStyle;
      color = widget.initialColor;
      background = widget.initialBackground;
    });
  }

  void _finish() {
    final design = CharacterDesign(
      hair: hair,
      skin: skin,
      hairColor: hairColor,
      top: top,
      bottom: bottom,
      shoes: shoes,
      backpack: backpack,
      color: color,
      accessory: accessory,
      style: style,
      background: background,
    );
    final onDone = widget.onDone;
    if (onDone != null) {
      onDone(design);
    } else {
      Navigator.of(context).maybePop(design);
    }
  }

  // ---- Left preview panel --------------------------------------------------
  Widget _leftPanel({bool compact = false}) {
    final xpFrac = (widget.xp / widget.xpToNext).clamp(0.0, 1.0);
    return Container(
      margin: EdgeInsets.all(compact ? 10 : 14),
      padding: EdgeInsets.all(compact ? 12 : 16),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1533).withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _panelBorder),
      ),
      child: Column(
        children: [
          // Character preview on a glowing platform.
          Expanded(
            child: Center(
              child: CharacterShowcase(
                style: style,
                color: color,
                accessory: accessory,
                hair: hair,
                skin: skin,
                hairColor: hairColor,
                top: top,
                bottom: bottom,
                shoes: shoes,
                backpack: backpack,
                background: background,
                size: compact ? 140 : 210,
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Level + name + XP.
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [_purple, Color(0xFF6D3BE0)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Lv. ${widget.level}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.displayName,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: xpFrac,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.12),
              valueColor: const AlwaysStoppedAnimation(_accent),
            ),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${widget.xp} / ${widget.xpToNext} XP',
              style: const TextStyle(color: Colors.white60, fontSize: 11),
            ),
          ),
          if (!compact) ...[
            const SizedBox(height: 12),
            // Stats.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _stat('⭐', '${_me?.progressPoints ?? 0}', 'Points'),
                _stat('🎨', '${_me?.ownedCosmetics.length ?? 0}', 'Designs'),
                _stat('⚡', '${(_me?.progressPoints ?? 0) ~/ 100 + 1}', 'Level'),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _stat(String emoji, String value, String label) => Column(
    children: [
      Text(emoji, style: const TextStyle(fontSize: 18)),
      const SizedBox(height: 2),
      Text(
        value,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 14,
        ),
      ),
      Text(label, style: const TextStyle(color: Colors.white60, fontSize: 10)),
    ],
  );

  // ---- Right studio panel --------------------------------------------------
  Widget _rightPanel({bool compact = false}) => Container(
    margin: compact
        ? const EdgeInsets.fromLTRB(10, 0, 10, 10)
        : const EdgeInsets.fromLTRB(0, 14, 14, 14),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFF0E1533).withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: _panelBorder),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category tabs.
        SizedBox(
          height: 46,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _tabs.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final (name, icon) = _tabs[i];
              final selected = _tab == i;
              return GestureDetector(
                onTap: () => setState(() => _tab = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: selected
                        ? const LinearGradient(
                            colors: [Color(0xFF3B82F6), _purple],
                          )
                        : null,
                    color: selected
                        ? null
                        : Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected ? Colors.transparent : _panelBorder,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(icon, size: 18, color: Colors.white),
                      const SizedBox(width: 8),
                      Text(
                        name,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        // Options grid.
        Expanded(
          child: SingleChildScrollView(
            child: _tab == 3
                ? SizedBox(height: 320, child: _tabBody())
                : _tabBody(),
          ),
        ),
        const SizedBox(height: 10),
        // Save / Reset.
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: _finish,
                child: Container(
                  height: 50,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF3B82F6), _purple, Color(0xFFEC4899)],
                    ),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: _purple.withValues(alpha: 0.5),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                  child: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check, color: Colors.white, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Save Changes',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: _reset,
              child: Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: _panelBorder),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.refresh, color: Colors.white70, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Reset',
                      style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B1E),
      body: Stack(
        children: [
          const Positioned.fill(child: AppBackdrop(forceDark: true)),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 700;
                return Column(
                  children: [
                    _topBar(narrow: narrow),
                    Expanded(
                      child: narrow
                          ? Column(
                              children: [
                                SizedBox(
                                  height: 300,
                                  child: _leftPanel(compact: true),
                                ),
                                Expanded(child: _rightPanel(compact: true)),
                              ],
                            )
                          : Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SizedBox(width: 320, child: _leftPanel()),
                                Expanded(child: _rightPanel()),
                              ],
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
  }

  // ---- Top bar -------------------------------------------------------------
  Widget _topBar({bool narrow = false}) => Padding(
    padding: EdgeInsets.symmetric(horizontal: narrow ? 8 : 16, vertical: 10),
    child: Row(
      children: [
        const Icon(Icons.bolt_rounded, color: _accent, size: 26),
        const SizedBox(width: 8),
        const Text(
          'EMQuest',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 20,
            letterSpacing: 0.5,
          ),
        ),
        const Spacer(),
        if (!narrow) ...[
          _currency('⭐', '${_me?.progressPoints ?? 0}'),
          const SizedBox(width: 10),
          _currency('🎨', '${_me?.ownedCosmetics.length ?? 0}'),
          const SizedBox(width: 14),
        ],
        IconButton(
          onPressed: () => _soon('Settings'),
          icon: const Icon(Icons.settings, color: Colors.white70),
        ),
        IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.close, color: Colors.white70),
        ),
      ],
    ),
  );

  Widget _currency(String emoji, String amount) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: _panelBorder),
    ),
    child: Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 14)),
        const SizedBox(width: 6),
        Text(
          amount,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ],
    ),
  );
}
