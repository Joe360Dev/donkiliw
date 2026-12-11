import 'package:flutter/material.dart';
import 'package:donkiliw/models/hymn.dart';
import 'package:donkiliw/pages/hymn_page.dart';
import 'package:donkiliw/utils/size_x.dart';

class HymnGridTile extends StatelessWidget {
  const HymnGridTile({
    super.key,
    required this.hymn,
    required this.contextHymns,
  });

  final Hymn hymn;
  final List<Hymn> contextHymns;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return GridTile(
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(context.radius(1.25)),
        child: Ink(
          decoration: BoxDecoration(
            color: colorScheme.primary,
            borderRadius: BorderRadius.circular(
              context.radius(1.25),
            ),
          ),
          child: InkWell(
            onTap: () async {
              await Navigator.of(context).pushNamed(
                HymnPage.routeName,
                arguments: {
                  'initial_index': contextHymns.indexWhere(
                    (hmn) => hmn.id == hymn.id,
                  ),
                  'context_hymns': contextHymns,
                },
              );
              // Need a way to refresh the parent.
              // Since this is a stateless widget, we hope the parent passes a callback if needed,
              // but for now, we'll just await.
              // Actually, I should add a callback to HymnGridTile too if it was used in dynamic lists.
            },
            borderRadius: BorderRadius.circular(
              context.radius(1.25),
            ),
            splashColor: colorScheme.primary.withAlpha(77),
            highlightColor: colorScheme.primary.withAlpha(26),
            hoverColor: colorScheme.primary.withAlpha(20),
            child: Center(
              child: Text(
                hymn.number.toString(),
                style: textTheme.titleMedium!.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: context.font(17.1),
                  color: colorScheme.onPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
