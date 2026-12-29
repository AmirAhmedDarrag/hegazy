import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

/// The little of Excel's file format that the shop's sheet needs: words and
/// numbers in rows.

/// A sheet to write. The first of [rows] is the header.
class SheetToWrite {
  const SheetToWrite({
    required this.name,
    required this.rows,
    required this.widths,
    this.examples = 0,
    this.asText = const {},
    this.choices = const {},
    this.isTable = true,
  });

  final String name;
  final List<List<String>> rows;

  /// Of each column, in characters.
  final List<double> widths;

  /// How many rows after the header are only there to show the way.
  final int examples;

  /// Columns Excel must not take for numbers: it drops the zero a phone number
  /// starts with, and the last digits of a long code.
  final Set<int> asText;

  /// What may be chosen in a column.
  final Map<int, List<String>> choices;

  /// False for a page of words.
  final bool isTable;
}

/// A row that was read: its number as Excel shows it, and its cells.
typedef SheetRow = ({int number, List<String> cells});

class NotExcel implements Exception {
  const NotExcel();
}

/// Too long for Excel to have kept as a number: its last digits are lost.
const lostDigits = '\u0000lost';

String _column(int i) => i < 26
    ? String.fromCharCode(65 + i)
    : '${_column(i ~/ 26 - 1)}${_column(i % 26)}';

String _escape(String text) =>
    const HtmlEscape(HtmlEscapeMode.element).convert(text);

const _head = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n';
const _main = 'http://schemas.openxmlformats.org/spreadsheetml/2006/main';
const _office =
    'http://schemas.openxmlformats.org/officeDocument/2006/relationships';
const _package = 'http://schemas.openxmlformats.org/package/2006';

/// The places of the styles in [_styles].
const _plain = 0, _header = 1, _example = 2, _text = 3, _words = 4;

const _styles =
    '$_head<styleSheet xmlns="$_main">'
    '<fonts count="4">'
    '<font><sz val="12"/><name val="Arial"/></font>'
    '<font><b/><sz val="12"/><color rgb="FFFFFFFF"/><name val="Arial"/></font>'
    '<font><i/><sz val="12"/><color rgb="FF7A8199"/><name val="Arial"/></font>'
    '<font><sz val="13"/><name val="Arial"/></font>'
    '</fonts>'
    '<fills count="3"><fill><patternFill patternType="none"/></fill>'
    '<fill><patternFill patternType="gray125"/></fill>'
    '<fill><patternFill patternType="solid"><fgColor rgb="FF123A6B"/>'
    '</patternFill></fill></fills>'
    '<borders count="1"><border/></borders>'
    '<cellStyleXfs count="1"><xf/></cellStyleXfs>'
    '<cellXfs count="5">'
    '<xf/>'
    '<xf fontId="1" fillId="2" applyFont="1" applyFill="1" '
    'applyAlignment="1"><alignment vertical="center"/></xf>'
    '<xf numFmtId="49" fontId="2" applyFont="1" applyNumberFormat="1"/>'
    '<xf numFmtId="49" applyNumberFormat="1"/>'
    '<xf fontId="3" applyFont="1" applyAlignment="1">'
    '<alignment vertical="top" wrapText="1" readingOrder="2"/></xf>'
    '</cellXfs></styleSheet>';

String _sheet(SheetToWrite s) {
  final out = StringBuffer(
    '$_head<worksheet xmlns="$_main"><sheetViews>'
    '<sheetView rightToLeft="1" workbookViewId="0">',
  );
  if (s.isTable) {
    out.write(
      '<pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" '
      'state="frozen"/>',
    );
  }
  out.write('</sheetView></sheetViews><cols>');
  for (final (i, w) in s.widths.indexed) {
    final style = s.asText.contains(i) ? _text : _plain;
    out.write(
      '<col min="${i + 1}" max="${i + 1}" width="$w" style="$style" '
      'customWidth="1"/>',
    );
  }
  out.write('</cols><sheetData>');
  for (final (r, row) in s.rows.indexed) {
    out.write('<row r="${r + 1}">');
    for (final (c, cell) in row.indexed) {
      if (cell.isEmpty) continue;
      final style = !s.isTable
          ? _words
          : r == 0
          ? _header
          : r <= s.examples
          ? _example
          : s.asText.contains(c)
          ? _text
          : _plain;
      out.write(
        '<c r="${_column(c)}${r + 1}" s="$style" t="inlineStr"><is>'
        '<t xml:space="preserve">${_escape(cell)}</t></is></c>',
      );
    }
    out.write('</row>');
  }
  out.write('</sheetData>');
  if (s.choices.isNotEmpty) {
    out.write('<dataValidations count="${s.choices.length}">');
    s.choices.forEach((c, choices) {
      out.write(
        '<dataValidation type="list" allowBlank="1" '
        'sqref="${_column(c)}2:${_column(c)}5000">'
        '<formula1>"${_escape(choices.join(','))}"</formula1>'
        '</dataValidation>',
      );
    });
    out.write('</dataValidations>');
  }
  out.write('</worksheet>');
  return '$out';
}

Uint8List writeXlsx(List<SheetToWrite> sheets) {
  final archive = Archive();
  void add(String name, String text) =>
      archive.addFile(ArchiveFile.bytes(name, utf8.encode(text)));
  final all = sheets.indexed;
  const types = 'application/vnd.openxmlformats-officedocument.spreadsheetml';
  add(
    '[Content_Types].xml',
    '$_head<Types xmlns="$_package/content-types">'
        '<Default Extension="rels" '
        'ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '<Override PartName="/xl/workbook.xml" '
        'ContentType="$types.sheet.main+xml"/>'
        '<Override PartName="/xl/styles.xml" ContentType="$types.styles+xml"/>'
        '${[for (final (i, _) in all) '<Override PartName="/xl/worksheets/sheet${i + 1}.xml" ContentType="$types.worksheet+xml"/>'].join()}'
        '</Types>',
  );
  add(
    '_rels/.rels',
    '$_head<Relationships xmlns="$_package/relationships">'
        '<Relationship Id="rId1" Type="$_office/officeDocument" '
        'Target="xl/workbook.xml"/></Relationships>',
  );
  add(
    'xl/workbook.xml',
    '$_head<workbook xmlns="$_main" xmlns:r="$_office"><sheets>'
        '${[for (final (i, s) in all) '<sheet name="${_escape(s.name)}" sheetId="${i + 1}" r:id="rId${i + 1}"/>'].join()}'
        '</sheets></workbook>',
  );
  add(
    'xl/_rels/workbook.xml.rels',
    '$_head<Relationships xmlns="$_package/relationships">'
        '${[for (final (i, _) in all) '<Relationship Id="rId${i + 1}" Type="$_office/worksheet" Target="worksheets/sheet${i + 1}.xml"/>'].join()}'
        '<Relationship Id="rId${sheets.length + 1}" Type="$_office/styles" '
        'Target="styles.xml"/></Relationships>',
  );
  add('xl/styles.xml', _styles);
  for (final (i, s) in all) {
    add('xl/worksheets/sheet${i + 1}.xml', _sheet(s));
  }
  return ZipEncoder().encodeBytes(archive);
}

/// The rows of each sheet of an Excel file, by the sheet's name. Rows and cells
/// with nothing in them are left out or empty.
Map<String, List<SheetRow>> readXlsx(Uint8List file) {
  try {
    final archive = ZipDecoder().decodeBytes(file);
    XmlDocument? part(String name) {
      final found = archive.findFile(name);
      return found == null
          ? null
          : XmlDocument.parse(utf8.decode(found.content));
    }

    // Google Sheets and others put prefixes on some of the names.
    Iterable<XmlElement> all(XmlNode node, String name) =>
        node.descendantElements.where((e) => e.localName == name);
    String? attribute(XmlElement e, String name) =>
        e.attributes.where((a) => a.localName == name).firstOrNull?.value;
    // Not how a word is pronounced, which Excel may keep beside it.
    String words(XmlElement e) => all(e, 't')
        .where((t) => t.parentElement?.localName != 'rPh')
        .map((t) => t.innerText)
        .join();

    final shared = [
      if (part('xl/sharedStrings.xml') case final strings?)
        for (final s in all(strings, 'si')) words(s),
    ];
    final targets = {
      for (final r in all(part('xl/_rels/workbook.xml.rels')!, 'Relationship'))
        r.getAttribute('Id'): r.getAttribute('Target')!,
    };
    String cell(XmlElement c) {
      final value = all(c, 'v').firstOrNull?.innerText ?? '';
      return switch (c.getAttribute('t')) {
        's' => shared[int.parse(value)],
        'inlineStr' => words(c),
        'str' => value,
        // A mistake in a formula.
        'e' => '',
        _ => _number(value),
      }.trim();
    }

    return {
      for (final s in all(part('xl/workbook.xml')!, 'sheet'))
        s.getAttribute('name')!.trim(): () {
          final target =
              targets[s.attributes
                  .where((a) => a.localName == 'id' && a.name.prefix != null)
                  .first
                  .value]!;
          final sheet = part(
            target.startsWith('/') ? target.substring(1) : 'xl/$target',
          );
          final rows = <SheetRow>[];
          var number = 0;
          for (final row
              in sheet == null ? const <XmlElement>[] : all(sheet, 'row')) {
            number = int.parse(attribute(row, 'r') ?? '${number + 1}');
            final cells = <String>[];
            for (final c in row.childElements) {
              if (c.localName != 'c') continue;
              final at = attribute(c, 'r');
              final column = at == null ? cells.length : _index(at);
              // Far to the side there is nothing of ours.
              if (column > 50) continue;
              while (cells.length <= column) {
                cells.add('');
              }
              cells[column] = cell(c);
            }
            if (cells.any((c) => c.isNotEmpty)) {
              rows.add((number: number, cells: cells));
            }
          }
          return rows;
        }(),
    };
  } catch (_) {
    // Whatever it is, it cannot be read as one.
    throw const NotExcel();
  }
}

int _index(String cell) {
  var n = 0;
  for (final c in cell.toUpperCase().codeUnits) {
    if (c < 65 || c > 90) break;
    n = n * 26 + c - 64;
  }
  return n - 1;
}

/// A number as a person reads it: 356000000000001 and not 3.56E+14.
String _number(String stored) {
  final n = double.tryParse(stored);
  if (n == null) return stored;
  if (n.abs() >= 1e15) return lostDigits;
  if (n == n.roundToDouble()) return n.toStringAsFixed(0);
  return n
      .toStringAsFixed(2)
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
}
