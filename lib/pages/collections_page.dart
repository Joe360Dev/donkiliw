import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:donkiliw/models/hymn_collection.dart';
import 'package:donkiliw/pages/manage_collection_page.dart';
import 'package:donkiliw/utils/database_helper.dart';
import 'package:donkiliw/utils/size_x.dart';
import 'package:donkiliw/widgets/future_builder_wrapper.dart';
import 'package:donkiliw/widgets/hymn_collection_card.dart';
import 'package:donkiliw/l10n/app_localizations.dart';

class CollectionsPage extends StatefulWidget {
  const CollectionsPage({super.key});

  @override
  State<CollectionsPage> createState() => _CollectionsPageState();
}

class _CollectionsPageState extends State<CollectionsPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  late Future<List<HymnCollection>> _collectionsFuture;

  @override
  void initState() {
    super.initState();
    _refreshCollections();
  }

  void _refreshCollections() {
    setState(() {
      final dbHelper = DatabaseHelper();
      _collectionsFuture = dbHelper.getCollectionsData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    super.build(context);

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        title: Text(
          l10n.myCollections,
          style: GoogleFonts.notoSans().copyWith(
            fontSize: context.font(19),
            fontWeight: FontWeight.w600,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(
            context.space(15),
          ),
          child: Flexible(
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: context.space(2.5),
                vertical: context.space(1.25),
              ),
              color: colorScheme.surface,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pushNamed(
                    ManageCollectionPage.routeName,
                    arguments: {
                      'collection': HymnCollection(),
                    },
                  ).then((result) {
                    if (result == true) _refreshCollections();
                  });
                },
                style: OutlinedButton.styleFrom(
                  elevation: 1,
                  shadowColor: theme.shadowColor.withAlpha(100),
                  overlayColor: colorScheme.surfaceContainerLowest,
                  backgroundColor: colorScheme.primary,
                  padding: EdgeInsets.symmetric(
                    vertical: context.space(2.75),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      context.radius(1.75),
                    ),
                  ),
                ),
                icon: Icon(
                  Icons.add_box_outlined,
                  size: context.icon(6),
                  color: colorScheme.onPrimary,
                ),
                label: Text(
                  l10n.createNewCollection,
                  style: textTheme.titleMedium!.copyWith(
                    fontSize: context.font(16.15),
                    height: 1,
                    color: colorScheme.onPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: RefreshIndicator.adaptive(
        onRefresh: () async {
          _refreshCollections();
        },
        child: FutureBuilderWrapper<List<HymnCollection>>(
          future: _collectionsFuture,
          errorText: l10n.errorWhenLoadingCollections,
          emptyText: l10n.createYourFirstCollection,
          loadingText: l10n.loadingCollections,
          builder: (collections) {
            return ListView.separated(
              itemCount: collections.length,
              padding: EdgeInsets.symmetric(
                horizontal: context.space(1.25),
              ),
              separatorBuilder: (_, index) => Divider(
                endIndent: context.space(2.5),
                indent: context.space(2.5),
                thickness: 2,
                color: colorScheme.outlineVariant,
              ),
              itemBuilder: (_, index) {
                return HymnCollectionCard(
                  collection: collections[index],
                  onRefresh: () {
                    _refreshCollections();
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
