import 'package:flutter/material.dart';

import 'models.dart';

typedef RatingIconBuilder = Widget Function(
  BuildContext context,
  int index,
  double fillPercent,
);

typedef OnRatingChanged = void Function(String id, double rating);

class MultiRatingBar extends StatefulWidget {
  final List<RatingCriterion> criteria;
  final int maxRating;
  final RatingIconBuilder? iconBuilder;
  final double iconSize;
  final double spacing;
  final Color activeColor;
  final Color inactiveColor;
  final Duration animationDuration;
  final Curve animationCurve;
  final OnRatingChanged? onChanged;

  const MultiRatingBar({
    super.key,
    required this.criteria,
    this.maxRating = 5,
    this.iconBuilder,
    this.iconSize = 28,
    this.spacing = 6,
    this.activeColor = Colors.amber,
    this.inactiveColor = Colors.grey,
    this.animationDuration = const Duration(milliseconds: 220),
    this.animationCurve = Curves.easeOut,
    this.onChanged,
  });

  @override
  State<MultiRatingBar> createState() => _MultiRatingBarState();
}

class _MultiRatingBarState extends State<MultiRatingBar> {
  late List<double> _ratings; // current ratings per criterion

  @override
  void initState() {
    super.initState();
    _ratings = widget.criteria.map((c) => c.initialRating.clamp(0.0, widget.maxRating.toDouble())).toList();
  }

  @override
  void didUpdateWidget(covariant MultiRatingBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.criteria != widget.criteria || oldWidget.maxRating != widget.maxRating) {
      _ratings = widget.criteria.map((c) => c.initialRating.clamp(0.0, widget.maxRating.toDouble())).toList();
    }
  }

  void _updateRating(int criterionIndex, double rating) {
    setState(() {
      _ratings[criterionIndex] = rating.clamp(0.0, widget.maxRating.toDouble());
    });
    final id = widget.criteria[criterionIndex].id;
    widget.onChanged?.call(id, _ratings[criterionIndex]);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < widget.criteria.length; i++)
          _CriterionRow(
            label: widget.criteria[i].label,
            value: _ratings[i],
            maxRating: widget.maxRating,
            iconSize: widget.iconSize,
            spacing: widget.spacing,
            allowHalf: widget.criteria[i].allowHalf,
            activeColor: widget.activeColor,
            inactiveColor: widget.inactiveColor,
            animationDuration: widget.animationDuration,
            animationCurve: widget.animationCurve,
            iconBuilder: widget.iconBuilder,
            onChanged: (val) => _updateRating(i, val),
          ),
      ],
    );
  }
}

class _CriterionRow extends StatelessWidget {
  final String label;
  final double value; // current rating
  final int maxRating;
  final double iconSize;
  final double spacing;
  final bool allowHalf;
  final Color activeColor;
  final Color inactiveColor;
  final Duration animationDuration;
  final Curve animationCurve;
  final RatingIconBuilder? iconBuilder;
  final ValueChanged<double> onChanged;

  const _CriterionRow({
    required this.label,
    required this.value,
    required this.maxRating,
    required this.iconSize,
    required this.spacing,
    required this.allowHalf,
    required this.activeColor,
    required this.inactiveColor,
    required this.animationDuration,
    required this.animationCurve,
    required this.iconBuilder,
    required this.onChanged,
  });

  void _handleTap(double newValue) => onChanged(newValue);

  void _handleDrag(DragUpdateDetails d, BoxConstraints constraints) {
    final dx = d.localPosition.dx.clamp(0.0, constraints.maxWidth);
    final percent = (dx / constraints.maxWidth).clamp(0.0, 1.0);
    final raw = percent * maxRating;
    final stepped = allowHalf ? (raw * 2).round() / 2.0 : raw.roundToDouble();
    onChanged(stepped.clamp(0.0, maxRating.toDouble()));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: spacing / 2),
      child: Row(
        children: [
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          SizedBox(width: spacing),
          Expanded(
            child: LayoutBuilder(
              builder: (ctx, constraints) {
                final totalWidth = constraints.maxWidth;
                return GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onHorizontalDragUpdate: (d) => _handleDrag(d, constraints),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: List.generate(maxRating, (i) {
                      final starIndex = i + 1;
                      final targetFill = (value - i).clamp(0.0, 1.0);
                      return Padding(
                        padding: EdgeInsets.only(right: i == maxRating - 1 ? 0 : spacing),
                        child: GestureDetector(
                          onTap: () => _handleTap(starIndex.toDouble()),
                          child: SizedBox(
                            width: iconSize,
                            height: iconSize,
                            child: TweenAnimationBuilder<double>(
                              tween: Tween<double>(begin: 0.0, end: targetFill),
                              duration: animationDuration,
                              curve: animationCurve,
                              builder: (context, fill, child) {
                                final builder = iconBuilder ?? _defaultIconBuilder(activeColor, inactiveColor);
                                return builder(context, i, fill);
                              },
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

RatingIconBuilder _defaultIconBuilder(Color activeColor, Color inactiveColor) {
  return (context, index, fillPercent) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Icon(Icons.star_border, color: inactiveColor),
        ClipRect(
          clipper: _HorizontalFillClipper(fillPercent),
          child: Icon(Icons.star, color: activeColor),
        ),
      ],
    );
  };
}

class _HorizontalFillClipper extends CustomClipper<Rect> {
  final double fill; // 0..1
  _HorizontalFillClipper(this.fill);

  @override
  Rect getClip(Size size) {
    final width = size.width * fill.clamp(0.0, 1.0);
    return Rect.fromLTWH(0, 0, width, size.height);
  }

  @override
  bool shouldReclip(covariant _HorizontalFillClipper oldClipper) {
    return oldClipper.fill != fill;
  }
}
