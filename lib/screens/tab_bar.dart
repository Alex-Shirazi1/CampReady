import 'package:flutter/material.dart';

import '../theme.dart';

/// Bottom tab bar whose highlight slides from the last tab to the new one.
///
/// Every tab is its own page, so a new bar is built on each switch. The bar
/// remembers the last selected tab and animates the highlight from there.
class CampTabBar extends StatefulWidget {
  const CampTabBar({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.icons,
    required this.labels,
  });

  final int selected;
  final ValueChanged<int> onSelect;
  final List<String> icons;
  final List<String> labels;

  static int _last = 0;

  /// The tab that was selected most recently.
  static int get last => _last;

  @override
  State<CampTabBar> createState() => _CampTabBarState();
}

class _CampTabBarState extends State<CampTabBar>
    with SingleTickerProviderStateMixin {
  // Plays even when system animations are reduced, like the splash.
  late final AnimationController _slide = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
    animationBehavior: AnimationBehavior.preserve,
  );
  late Animation<double> _position;

  @override
  void initState() {
    super.initState();
    _moveFrom(CampTabBar._last.toDouble());
  }

  @override
  void didUpdateWidget(CampTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected) _moveFrom(_position.value);
  }

  void _moveFrom(double from) {
    final to = widget.selected.toDouble();
    CampTabBar._last = widget.selected;
    _position = Tween(
      begin: from,
      end: to,
    ).chain(CurveTween(curve: Curves.easeOutCubic)).animate(_slide);
    if (from == to) {
      _slide.value = 1;
    } else {
      _slide.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.labels.length;
    return Material(
      color: Colors.white,
      elevation: 3,
      shadowColor: Colors.black26,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 78,
          child: LayoutBuilder(
            builder: (context, box) {
              final slot = box.maxWidth / count;
              return AnimatedBuilder(
                animation: _slide,
                builder: (context, _) {
                  final at = _position.value;
                  return Stack(
                    children: [
                      Positioned(
                        left: at * slot + (slot - 64) / 2,
                        top: 12,
                        width: 64,
                        height: 32,
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            color: softGreen,
                            borderRadius: BorderRadius.all(Radius.circular(16)),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          for (var i = 0; i < count; i++)
                            Expanded(child: _tab(i, (at - i).abs() < 0.5)),
                        ],
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _tab(int index, bool active) => Semantics(
    selected: index == widget.selected,
    child: InkWell(
      onTap: () => widget.onSelect(index),
      child: Column(
        children: [
          const SizedBox(height: 12),
          SizedBox(
            height: 32,
            child: Center(
              child: Image.asset(widget.icons[index], width: 18, height: 18),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.labels[index],
            style: TextStyle(
              fontSize: 12,
              fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              color: active ? ink : muted,
            ),
          ),
        ],
      ),
    ),
  );
}
