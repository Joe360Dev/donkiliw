import 'package:flutter/material.dart';
import 'package:donkiliw/pages/hymn_book_page.dart';
import 'package:donkiliw/utils/size_x.dart';

class HymnBookTile extends StatefulWidget {
  const HymnBookTile({
    super.key,
    required this.hymnBookId,
    required this.title,
    required this.coverImagePath,
    this.description,
  });

  final int hymnBookId;
  final String title;
  final String coverImagePath;
  final String? description;

  @override
  State<HymnBookTile> createState() => _HymnBookTileState();
}

class _HymnBookTileState extends State<HymnBookTile> {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(
        context.radius(2.5),
      ),
      child: InkWell(
        onTap: () {
          Navigator.of(context).pushNamed(
            HymnBookPage.routeName,
            arguments: {
              'hymnBookId': widget.hymnBookId,
              'title': widget.title,
            },
          );
        },
        child: GridTile(
          footer: Container(
            width: double.infinity,
            padding: EdgeInsets.all(context.space(1)),
            decoration: BoxDecoration(
              color: colorScheme.onSurface.withAlpha(200),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(context.radius(2.5)),
                bottomRight: Radius.circular(context.radius(2.5)),
              ),
            ),
            height: context.space(10),
            alignment: Alignment.centerLeft,
            child: Text(
              widget.title,
              softWrap: true,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleMedium!.copyWith(
                color: colorScheme.surfaceBright,
                fontSize: context.font(13.3),
                fontWeight: FontWeight.bold,
                height: 1.1,
              ),
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(widget.coverImagePath),
                fit: BoxFit.fill,
              ),
              borderRadius: BorderRadius.circular(context.radius(2.5)),
            ),
          ),
        ),
      ),
    );
  }
}
