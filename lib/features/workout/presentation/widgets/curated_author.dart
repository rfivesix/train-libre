import 'package:material_ui/material_ui.dart';

/// Public author attribution with an optional bundled avatar.
class CuratedAuthor extends StatelessWidget {
  const CuratedAuthor({
    super.key,
    required this.author,
    required this.authorId,
    this.style,
    this.avatarSize = 20,
  });

  final String author;
  final String authorId;
  final TextStyle? style;
  final double avatarSize;

  @override
  Widget build(BuildContext context) {
    final isRfivesix = authorId == 'r56' || authorId == 'rfivesix';
    final handle = isRfivesix
        ? 'rfivesix'
        : author.replaceFirst(RegExp(r'^@'), '');
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            '@$handle',
            style: style,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (isRfivesix) ...[
          const SizedBox(width: 6),
          ClipOval(
            child: Image.asset(
              'assets/images/curated_author_rfivesix.png',
              width: avatarSize,
              height: avatarSize,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.none,
              excludeFromSemantics: true,
            ),
          ),
        ],
      ],
    );
  }
}
