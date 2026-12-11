import 'package:donkiliw/l10n/app_localizations.dart';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:donkiliw/utils/size_x.dart';

class EmptyContentWidget extends StatelessWidget {
  const EmptyContentWidget({
    super.key,
    required this.emptyText,
  });

  final String? emptyText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.space(5)),
        child: Text(
          emptyText ?? l10n.emptyText,
          style: GoogleFonts.notoSans().copyWith(
            fontSize: context.font(14.25),
            fontWeight: FontWeight.w500,
            color: colorScheme.onSurface.withAlpha(180),
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
