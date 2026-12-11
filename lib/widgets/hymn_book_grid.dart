import 'package:donkiliw/models/hymn_book.dart';
import 'package:donkiliw/utils/size_x.dart';
import 'package:donkiliw/widgets/hymn_book_tile.dart';
import 'package:flutter/material.dart';

/// Cover aspect ratio (width / height) shared by every book tile.
const double hymnBookTileAspectRatio = 2 / 1.95;

/// Book covers in a grid: 2 columns on phones, as many ~220 pt covers as fit
/// on tablets. Set [shrinkWrap] when it sits inside another scroll view.
class HymnBookGrid extends StatelessWidget {
  const HymnBookGrid({
    super.key,
    required this.hymnBooks,
    this.shrinkWrap = false,
  });

  final List<HymnBook> hymnBooks;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    return GridView(
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      padding: EdgeInsets.symmetric(
        horizontal: context.space(3.75),
        vertical: context.space(2.5),
      ),
      gridDelegate: context.isTablet
          ? SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              mainAxisSpacing: context.space(4),
              crossAxisSpacing: context.space(4),
              childAspectRatio: hymnBookTileAspectRatio,
            )
          : SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: context.space(4),
              crossAxisSpacing: context.space(4),
              childAspectRatio: hymnBookTileAspectRatio,
            ),
      children: [
        for (final hymnBook in hymnBooks)
          HymnBookTile(
            hymnBookId: hymnBook.id!,
            title: hymnBook.name,
            coverImagePath: hymnBook.coverImagePath,
          ),
      ],
    );
  }
}

/// One language's books in a horizontal row.
class HymnBookRow extends StatelessWidget {
  const HymnBookRow({super.key, required this.hymnBooks});

  final List<HymnBook> hymnBooks;

  @override
  Widget build(BuildContext context) {
    // Phones show two covers and a peek of the third, hinting at the scroll.
    final tileWidth = context.isTablet ? 200.0 : context.vw * 0.42;
    final tileHeight = tileWidth / hymnBookTileAspectRatio;

    return SizedBox(
      height: tileHeight + context.space(5),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(
          horizontal: context.space(3.75),
          vertical: context.space(2.5),
        ),
        itemCount: hymnBooks.length,
        separatorBuilder: (context, index) => SizedBox(
          width: context.space(4),
        ),
        itemBuilder: (context, index) {
          final hymnBook = hymnBooks[index];
          return SizedBox(
            width: tileWidth,
            child: HymnBookTile(
              hymnBookId: hymnBook.id!,
              title: hymnBook.name,
              coverImagePath: hymnBook.coverImagePath,
            ),
          );
        },
      ),
    );
  }
}
