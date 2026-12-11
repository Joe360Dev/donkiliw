import 'package:flutter/material.dart';
import 'package:donkiliw/utils/size_x.dart';

class CircularColorChoiceChip extends StatelessWidget {
  const CircularColorChoiceChip({
    super.key,
    required this.color,
    required this.isSelected,
    this.onSelected,
  });
  final bool isSelected;
  final Color color;
  final void Function(bool)? onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      onSelected: onSelected,
      selected: isSelected,
      showCheckmark: false,
      labelPadding: EdgeInsets.zero,
      padding: EdgeInsets.all(.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          context.radius(5),
        ),
        side: BorderSide(
          color: isSelected ? color : Colors.grey,
          width: 1,
        ),
      ),
      label: CircleAvatar(
        backgroundColor: color,
        radius: context.space(5),
        child: isSelected
            ? Icon(
                Icons.check,
                size: context.icon(5),
                color: ThemeData(
                  colorScheme: ColorScheme.fromSeed(
                    seedColor: color,
                  ),
                ).colorScheme.onPrimary,
              )
            : null,
      ),
    );
  }
}
