import 'package:donkiliw/models/hymn_book.dart';
import 'package:donkiliw/utils/size_x.dart';
import 'package:donkiliw/widgets/hymn_book_grid.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// All hymn books of one language, opened from "Voir plus" on the home page.
class LanguageBooksPage extends StatelessWidget {
  const LanguageBooksPage({
    super.key,
    required this.language,
    required this.hymnBooks,
  });

  final String language;
  final List<HymnBook> hymnBooks;

  static const routeName = '/language-books';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          language,
          style: GoogleFonts.notoSans(
            fontWeight: FontWeight.bold,
            fontSize: context.font(19),
          ),
        ),
      ),
      body: HymnBookGrid(hymnBooks: hymnBooks),
    );
  }
}
