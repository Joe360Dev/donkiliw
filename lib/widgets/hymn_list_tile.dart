import 'package:donkiliw/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:donkiliw/models/hymn.dart';
import 'package:donkiliw/pages/hymn_page.dart';
import 'package:donkiliw/utils/size_x.dart';

class HymnListTile extends StatelessWidget {
  const HymnListTile({
    super.key,
    required this.hymn,
    required this.contextHymns,
    this.onActionTap,
  });

  final Hymn hymn;
  final List<Hymn> contextHymns;
  final Function()? onActionTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListTile(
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
      },
      contentPadding: EdgeInsets.only(
        left: context.space(2.5),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          context.radius(1.25),
        ),
      ),
      leading: Container(
        height: context.space(10),
        width: context.space(10.5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(
            context.radius(0.75),
          ),
          border: Border.all(
            color: colorScheme.outlineVariant,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          hymn.number.toString(),
          style: GoogleFonts.notoSans(
            color: colorScheme.primary,
            fontWeight: FontWeight.w600,
            fontSize: context.font(15.2),
          ),
        ),
      ),
      title: Text(
        hymn.title,
        style: GoogleFonts.notoSans(
          fontSize: context.font(15.2),
          fontWeight: FontWeight.w600,
          height: 1.5,
        ),
      ),
      subtitle: Text(
        hymn.firstLine ?? '${hymn.bookName ?? l10n.hymn} No. ${hymn.number}',
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.notoSans(
          textStyle: textTheme.titleSmall!.copyWith(
            fontWeight: FontWeight.normal,
          ),
        ),
      ),
      trailing: IconButton(
        icon: Icon(
          Icons.more_horiz_rounded,
          size: context.icon(5),
          color: colorScheme.secondary.withAlpha(150),
        ),
        onPressed: onActionTap,
      ),
    );
  }
}
