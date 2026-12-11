import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:donkiliw/models/hymn.dart';
import 'package:donkiliw/models/hymn_theme.dart';
import 'package:donkiliw/utils/database_helper.dart';
import 'package:donkiliw/utils/size_x.dart';
import 'package:donkiliw/widgets/future_builder_wrapper.dart';
import 'package:donkiliw/widgets/hymn_list_tile.dart';
import 'package:donkiliw/l10n/app_localizations.dart';

class ThemeDetailsPage extends StatefulWidget {
  const ThemeDetailsPage({super.key, this.hymnThemeId});
  static const routeName = '/theme-details';
  final int? hymnThemeId;

  @override
  State<ThemeDetailsPage> createState() => _ThemeDetailsPageState();
}

class _ThemeDetailsPageState extends State<ThemeDetailsPage>
    with AutomaticKeepAliveClientMixin {
  int _selectedHymnTheme = 1;
  late Future<List<HymnTheme>> _hymnThemeFuture;
  late Future<List<Hymn>> _hymnsFuture;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    _selectedHymnTheme = widget.hymnThemeId ?? _selectedHymnTheme;
    super.initState();
    _loadHymnThemes();
    _loadThemeHymns();
  }

  void _loadHymnThemes() {
    final dbHelper = DatabaseHelper();
    _hymnThemeFuture = dbHelper.getHymnThemes();
  }

  void _loadThemeHymns() {
    final dbHelper = DatabaseHelper();
    _hymnsFuture = dbHelper.getHymnsByTheme(
      _selectedHymnTheme,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    super.build(context);

    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        title: Text(
          l10n.exploreByTheme,
          style: GoogleFonts.notoSans().copyWith(
            fontSize: context.font(19),
            fontWeight: FontWeight.w600,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(context.space(13.5)),
          child: Container(
            height: context.space(13.5),
            color: colorScheme.surface,
            child: FutureBuilderWrapper(
              dense: true,
              future: _hymnThemeFuture,
              builder: (hymnThemes) {
                return ListView.separated(
                  shrinkWrap: true,
                  scrollDirection: Axis.horizontal,
                  itemCount: hymnThemes.length,
                  padding: EdgeInsets.symmetric(
                    horizontal: context.space(2.5),
                  ),
                  separatorBuilder: (context, index) {
                    return const SizedBox(width: 10);
                  },
                  itemBuilder: (context, index) {
                    final hymnTheme = hymnThemes[index];
                    final isSelected = _selectedHymnTheme == hymnTheme.id;
                    return FilterChip(
                      showCheckmark: false,
                      padding: EdgeInsets.all(
                        context.space(2.5),
                      ),
                      selected: isSelected,
                      selectedColor: colorScheme.primary,
                      backgroundColor: colorScheme.surfaceContainerLow,
                      avatar: SvgPicture.asset(
                        'assets/svg_icons/${hymnTheme.iconName}',
                        colorFilter: ColorFilter.mode(
                          isSelected
                              ? colorScheme.onPrimary
                              : colorScheme.primary,
                          BlendMode.srcIn,
                        ),
                      ),
                      label: Text(
                        hymnTheme.name,
                        style: GoogleFonts.notoSans().copyWith(
                          fontWeight: FontWeight.w600,
                          color: isSelected ? colorScheme.onPrimary : null,
                        ),
                      ),
                      onSelected: (bool value) {
                        setState(() {
                          _selectedHymnTheme = hymnTheme.id!;
                          _loadThemeHymns();
                        });
                      },
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
      body: FutureBuilderWrapper(
        future: _hymnsFuture,
        builder: (hymns) {
          return ListView.separated(
            itemCount: hymns.length,
            padding: EdgeInsets.symmetric(
              horizontal: context.space(2.5),
              vertical: context.space(1.5),
            ),
            separatorBuilder: (_, index) => SizedBox(
              height: context.space(1.25),
            ),
            itemBuilder: (context, index) {
              final hymn = hymns[index];
              return HymnListTile(
                hymn: hymn,
                contextHymns: hymns,
              );
            },
          );
        },
      ),
    );
  }
}
