import 'package:flutter/material.dart';
import 'package:donkiliw/utils/size_x.dart';

class CircularIconTextButton extends StatelessWidget {
  const CircularIconTextButton({
    super.key,
    required this.icon,
    required this.title,
    this.onPressed,
  });
  final IconData icon;
  final String title;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(
        context.radius(5),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: context.space(2.5),
          horizontal: context.space(5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: colorScheme.primary,
              size: context.icon(10),
            ),
            SizedBox(height: context.space(1.25)),
            Text(
              title,
              style: TextStyle(
                fontSize: context.font(14.25),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
