import 'package:flutter/widgets.dart';

/// F4 — Markdown seguro e leve para mensagens do HAVOK (sem WebView, sem
/// dependência nova). Suporta parágrafos, quebras de linha, títulos (#–###),
/// listas com marcador (- * •) e numeradas (1. / 1)), **negrito**,
/// *itálico* / _itálico_ e `código` (mostrado como texto). HTML não é
/// interpretado (aparece como texto); links `[texto](url)` mostram só o texto
/// — nada é aberto nem carregado. Herda o estilo recebido (tipografia/cores
/// do BLDR); quebra linhas dentro da largura disponível.
class BldrMarkdownText extends StatelessWidget {
  final String data;
  final TextStyle style;
  final TextStyle? headingStyle;

  const BldrMarkdownText(this.data,
      {super.key, required this.style, this.headingStyle});

  @override
  Widget build(BuildContext context) {
    final blocks = parseBldrMarkdown(data);
    final children = <Widget>[];
    for (var i = 0; i < blocks.length; i++) {
      final b = blocks[i];
      if (i > 0) {
        children.add(SizedBox(height: b.kind == MdKind.item && blocks[i - 1].kind == MdKind.item ? 4 : 8));
      }
      final base = b.kind == MdKind.heading
          ? (headingStyle ?? style.copyWith(fontWeight: FontWeight.w700))
          : style;
      final text = Text.rich(TextSpan(children: inlineSpans(b.text, base)),
          softWrap: true);
      if (b.kind == MdKind.item) {
        children.add(Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
                width: 22,
                child: Text(b.marker ?? '•', style: style)),
            Expanded(child: text),
          ],
        ));
      } else {
        children.add(text);
      }
    }
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: children);
  }
}

enum MdKind { paragraph, heading, item }

class MdBlock {
  final MdKind kind;
  final String text;
  final String? marker;
  const MdBlock(this.kind, this.text, {this.marker});
}

final _heading = RegExp(r'^\s{0,3}#{1,3}\s+(.*)$');
final _bullet = RegExp(r'^\s*[-*•]\s+(.*)$');
final _ordered = RegExp(r'^\s*(\d{1,3})[.)]\s+(.*)$');

List<MdBlock> parseBldrMarkdown(String data) {
  final blocks = <MdBlock>[];
  final para = <String>[];
  void flush() {
    if (para.isNotEmpty) {
      blocks.add(MdBlock(MdKind.paragraph, para.join('\n')));
      para.clear();
    }
  }

  for (final raw in data.replaceAll('\r\n', '\n').split('\n')) {
    final line = raw.trimRight();
    if (line.trim().isEmpty) {
      flush();
      continue;
    }
    final h = _heading.firstMatch(line);
    final b = _bullet.firstMatch(line);
    final o = _ordered.firstMatch(line);
    if (h != null) {
      flush();
      blocks.add(MdBlock(MdKind.heading, h.group(1)!.replaceAll(RegExp(r'#+$'), '').trim()));
    } else if (b != null && !line.trimLeft().startsWith('**')) {
      flush();
      blocks.add(MdBlock(MdKind.item, b.group(1)!));
    } else if (o != null) {
      flush();
      blocks.add(MdBlock(MdKind.item, o.group(2)!, marker: '${o.group(1)}.'));
    } else {
      para.add(line.trim());
    }
  }
  flush();
  return blocks;
}

final _inline = RegExp(
    r'\*\*(.+?)\*\*|__(.+?)__|(?<![\w*])\*(?!\s)(.+?)(?<!\s)\*(?![\w*])|(?<![\w])_(?!\s)(.+?)(?<!\s)_(?![\w])|`([^`]+)`|\[([^\]]+)\]\(([^)\s]+)\)');

/// Spans inline. Negrito pode conter itálico (um nível).
List<InlineSpan> inlineSpans(String text, TextStyle base) {
  final spans = <InlineSpan>[];
  var last = 0;
  for (final m in _inline.allMatches(text)) {
    if (m.start > last) spans.add(TextSpan(text: text.substring(last, m.start), style: base));
    final bold = m.group(1) ?? m.group(2);
    final italic = m.group(3) ?? m.group(4);
    if (bold != null) {
      spans.addAll(inlineSpans(bold, base.copyWith(fontWeight: FontWeight.w700)));
    } else if (italic != null) {
      spans.add(TextSpan(text: italic, style: base.copyWith(fontStyle: FontStyle.italic)));
    } else if (m.group(5) != null) {
      spans.add(TextSpan(text: m.group(5), style: base));
    } else {
      spans.add(TextSpan(text: m.group(6), style: base)); // link: só o texto
    }
    last = m.end;
  }
  if (last < text.length) spans.add(TextSpan(text: text.substring(last), style: base));
  return spans;
}
