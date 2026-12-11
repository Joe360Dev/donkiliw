import 'package:donkiliw/pages/favorites_page.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:donkiliw/models/hymn_book.dart';
import 'package:donkiliw/models/hymn_theme.dart';
import 'package:donkiliw/pages/search_page.dart';
import 'package:donkiliw/pages/theme_details_page.dart';
import 'package:donkiliw/utils/database_helper.dart';
import 'package:donkiliw/utils/size_x.dart';
import 'package:donkiliw/widgets/dismissible_keyboard.dart';
import 'package:donkiliw/widgets/future_builder_wrapper.dart';
import 'package:donkiliw/pages/language_books_page.dart';
import 'package:donkiliw/widgets/hymn_book_grid.dart';
import 'package:donkiliw/widgets/hymn_theme_card.dart';
import 'package:donkiliw/l10n/app_localizations.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with AutomaticKeepAliveClientMixin {
  late Future<Map<String, dynamic>> _dataLoadFuture;

  @override
  void initState() {
    super.initState();
    _dataLoadFuture = _loadData();
  }

  Future<Map<String, dynamic>> _loadData() async {
    final Map<String, dynamic> data = {};
    final dbHelper = DatabaseHelper();
    final books = await dbHelper.getHymnBooks();
    final hymnThemes = await dbHelper.getHymnThemes();
    data['hymn_books'] = books;
    data['hymn_themes'] = hymnThemes;

    return data;
  }

  Widget _buildThematics(List<HymnTheme> hymnThemes) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.only(
            left: context.space(2.75),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.exploreByTheme,
                style: GoogleFonts.notoSans(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                  fontSize: context.font(19),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pushNamed(
                    ThemeDetailsPage.routeName,
                  );
                },
                child: Row(
                  children: [
                    Text(
                      l10n.seeMore,
                      style: textTheme.labelLarge!.copyWith(
                        fontSize: textTheme.titleSmall!.fontSize,
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: textTheme.titleMedium!.fontSize,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: context.space(0.5),
        ),
        // Thematics Cards
        SizedBox(
          height: context.space(17.5),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: hymnThemes.length,
            padding: EdgeInsets.symmetric(
              horizontal: context.space(2.75),
            ),
            separatorBuilder: (context, index) {
              return const SizedBox(width: 10);
            },
            itemBuilder: (context, index) {
              final hymnTheme = hymnThemes[index];
              return HymnThemeCard(
                title: hymnTheme.name,
                themeId: hymnTheme.id!,
                iconPath: hymnTheme.iconName,
              );
            },
          ),
        ),
      ],
    );
  }

  /// Books grouped by language, in the order the languages first appear.
  Map<String, List<HymnBook>> _groupByLanguage(List<HymnBook> hymnBooks) {
    final groups = <String, List<HymnBook>>{};
    for (final book in hymnBooks) {
      groups.putIfAbsent(book.language ?? '-', () => []).add(book);
    }
    return groups;
  }

  Widget _buildHymnBooks(List<HymnBook> hymnBooks) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final groups = _groupByLanguage(hymnBooks);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(
            left: context.space(2.75),
          ),
          child: Text(
            l10n.exploreBooks,
            style: GoogleFonts.notoSans(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
              fontSize: context.font(19),
            ),
          ),
        ),
        for (final entry in groups.entries) ...[
          SizedBox(height: context.space(1.5)),
          Padding(
            padding: EdgeInsets.only(left: context.space(3.75)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${entry.key} (${entry.value.length})',
                  style: GoogleFonts.notoSans(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.primary,
                    fontSize: context.font(16.15),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pushNamed(
                      LanguageBooksPage.routeName,
                      arguments: {
                        'language': entry.key,
                        'hymnBooks': entry.value,
                      },
                    );
                  },
                  child: Row(
                    children: [
                      Text(
                        l10n.seeMore,
                        style: textTheme.labelLarge!.copyWith(
                          fontSize: textTheme.titleSmall!.fontSize,
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: textTheme.titleMedium!.fontSize,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          HymnBookRow(hymnBooks: entry.value),
        ],
      ],
    );
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    super.build(context);

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return DismissibleKeyboard(
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(
            kToolbarHeight * 2.5,
          ),
          child: AppBar(
            elevation: 4,
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(
                  context.radius(8.75),
                ),
                bottomRight: Radius.circular(
                  context.radius(8.75),
                ),
              ),
            ),
            flexibleSpace: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: context.space(2.5),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n.welcomeToDonkiliw,
                      style: GoogleFonts.notoSans(
                        fontWeight: FontWeight.w500,
                        color: colorScheme.onPrimary,
                        fontSize: context.font(19),
                      ),
                    ),
                    SizedBox(height: context.space(2.5)),
                    SearchBar(
                      onSubmitted: (query) {
                        Navigator.of(context).pushNamed(
                          SearchPage.routeName,
                          arguments: {
                            'query': query,
                          },
                        );
                      },
                      hintText: l10n.searchAnHymn,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.search,
                      elevation: const WidgetStatePropertyAll(0),
                      textStyle: WidgetStatePropertyAll(
                        GoogleFonts.notoSans().copyWith(
                          fontWeight: FontWeight.w500,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      leading: Icon(
                        Icons.search,
                        color: colorScheme.onSurface,
                      ),
                      backgroundColor: WidgetStatePropertyAll(
                        colorScheme.surface,
                      ),
                      constraints: BoxConstraints(
                        minHeight: kToolbarHeight * 0.85,
                        // A phone-width search bar reads better than one
                        // spanning a whole tablet.
                        maxWidth: context.isTablet ? 560 : context.vw * 0.85,
                      ),
                      shape: WidgetStatePropertyAll(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            context.radius(1.5),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  Icons.favorite_border,
                  size: context.icon(7.5),
                ),
                onPressed: () async {
                  // final dbHelper = DatabaseHelper();
                  // await dbHelper.resetDatabase();
                  // await dbHelper.importHymnsFromJson();
                  // await dbHelper.setHymnThemes();

                  Navigator.pushNamed(
                    context,
                    FavoritesPage.routeName,
                  );
                },
              ),
              SizedBox(width: context.space(1.25)),
            ],
          ),
        ),
        body: FutureBuilderWrapper(
            future: _dataLoadFuture,
            builder: (data) {
              final List<HymnBook> hymnBooks = data['hymn_books'] ?? [];
              final List<HymnTheme> hymnThemes = data['hymn_themes'] ?? [];

              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  vertical: context.space(3),
                  // horizontal: context.space(5),
                ),
                child: Column(
                  children: [
                    // Thematics
                    _buildThematics(hymnThemes),
                    SizedBox(height: context.space(5.5)),
                    _buildHymnBooks(hymnBooks),
                    SizedBox(height: context.space(1.25)),
                    Divider(
                      color: colorScheme.onSurface.withAlpha(128),
                      thickness: .5,
                      indent: context.space(25),
                      endIndent: context.space(25),
                    ),
                    SizedBox(height: context.space(0.5)),

                    RichText(
                      text: TextSpan(
                        text: l10n.donkiliwQuote,
                        style: textTheme.bodyLarge!.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                        children: [
                          TextSpan(
                            text: '\n${l10n.donkiliwQuoteReference}',
                            style: GoogleFonts.notoSans(
                              fontWeight: FontWeight.w600,
                              color: colorScheme.primary,
                              fontSize: context.font(17.1),
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: context.space(1.5)),
                  ],
                ),
              );
            }),
      ),
    );
  }
}
