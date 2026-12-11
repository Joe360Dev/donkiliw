import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:donkiliw/utils/size_x.dart';
import 'package:donkiliw/pages/theme_details_page.dart';

class HymnThemeCard extends StatelessWidget {
  const HymnThemeCard({
    super.key,
    required this.title,
    this.themeId,
    required this.iconPath,
  });

  final String title;
  final int? themeId;
  final String iconPath;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(
        context.radius(1.5),
      ),
      child: InkWell(
        onTap: () {
          Navigator.of(context).pushNamed(
            ThemeDetailsPage.routeName,
            arguments: {
              'hymn_theme_id': themeId,
            },
          );
        },
        child: Container(
          padding: EdgeInsets.all(
            context.space(2.5),
          ),
          width: context.space(42.5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(
              context.radius(1.5),
            ),
            color: colorScheme.primary.withAlpha(100),
          ),
          child: Row(
            children: [
              SvgPicture.asset(
                'assets/svg_icons/$iconPath',
                height: context.space(10),
                width: context.space(10),
                colorFilter: ColorFilter.mode(
                  colorScheme.primary,
                  BlendMode.srcIn,
                ),
              ),
              SizedBox(width: context.space(2.5)),
              Expanded(
                child: Text(
                  title,
                  softWrap: true,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium!.copyWith(
                    color: colorScheme.onSurface,
                    fontSize: context.font(15.2),
                    fontWeight: FontWeight.w500,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
