import 'dart:typed_data';

import 'package:fonkhana_data/fonkhana_data.dart';

import 'xlsx.dart';

/// The sheet a shop fills with what it already has, and how it is read back.

const _items = 'البضاعة';
const _accounts = 'الحسابات';
const _customers = 'العملا والآجل';
const _repairs = 'أجهزة الصيانة';

/// Starts the name in the rows that only show the way.
const _example = 'مثال';

const _name = 'الاسم';
const _type = 'النوع';
const _phone = 'التليفون';
const _price = 'سعر البيع';
const _cost = 'سعر الشراء';
const _quantity = 'الكمية';
const _barcode = 'الباركود';
const _serials = 'السيريال';
const _balance = 'الرصيد دلوقتي';
const _owes = 'عليه كام';
const _device = 'الجهاز';
const _fault = 'العطل';
const _left = 'الباقي عليه';

const _itemTypes = {
  'جهاز جديد': (ProductSection.device, false),
  'جهاز مستعمل': (ProductSection.device, true),
  'إكسسوار': (ProductSection.accessory, false),
};

const _accountTypes = {
  'درج': AccountKind.drawer,
  'إنستا باي': AccountKind.instapay,
  'خط فودافون كاش': AccountKind.line,
  'مكنة': AccountKind.machine,
  'مندوب': AccountKind.agent,
};

/// The empty sheet, with examples.
Uint8List shopSheet() => writeXlsx([
  const SheetToWrite(
    name: 'اقرأ الأول',
    isTable: false,
    widths: [95],
    rows: [
      ['إزاي تملا الشيت ده'],
      [''],
      [
        '١. تحت هتلاقي ٤ صفحات: البضاعة، الحسابات، العملا والآجل، وأجهزة الصيانة. املا اللي محتاجه، وسيب الباقي فاضي.',
      ],
      [
        '٢. كل صف حاجة واحدة. الصفوف الرمادي اللي أولها «مثال» للتوضيح بس، والبرنامج مش بيدخّلها. ممكن تمسحها أو تسيبها.',
      ],
      ['٣. ما تغيّرش أسماء الصفحات ولا عناوين الأعمدة.'],
      [
        '٤. البضاعة: النوع بتختاره من القايمة. الأجهزة لازم سيريال لكل جهاز، ولو أكتر من جهاز من نفس الصنف افصل بينهم بفاصلة أو كل واحد في سطر. الإكسسوارات اكتب لها الكمية.',
      ],
      [
        '٥. الحسابات: رصيد كل خط ومكنة والدرج دلوقتي. المندوب اكتب له الباقي ليه عندك.',
      ],
      ['٦. العملا والآجل: اسم كل عميل واللي عليه دلوقتي.'],
      [
        '٧. أجهزة الصيانة: الأجهزة اللي عندك في المحل دلوقتي، والباقي على صاحبها.',
      ],
      [
        '٨. احفظ الملف، وارجع للبرنامج: الإعدادات، «استيراد من إكسل»، «اختار الشيت». البرنامج هيوريك اللي هيدخل قبل ما يدخّله.',
      ],
    ],
  ),
  SheetToWrite(
    name: _items,
    widths: const [34, 16, 13, 13, 10, 20, 44],
    asText: const {5, 6},
    examples: 2,
    choices: {
      1: [..._itemTypes.keys],
    },
    rows: const [
      [_name, _type, _price, _cost, _quantity, _barcode, _serials],
      [
        '$_example: iPhone 13 128',
        'جهاز جديد',
        '25000',
        '23500',
        '',
        '',
        '356000000000001, 356000000000002',
      ],
      ['$_example: كابل Type-C', 'إكسسوار', '90', '50', '20', '6221000000017'],
    ],
  ),
  SheetToWrite(
    name: _accounts,
    widths: const [30, 20, 20, 20],
    asText: const {2},
    examples: 3,
    choices: {
      1: [..._accountTypes.keys],
    },
    rows: const [
      [_name, _type, _phone, _balance],
      ['$_example: خط 1', 'خط فودافون كاش', '01000000001', '5000'],
      ['$_example: فوري 1', 'مكنة', '', '3000'],
      ['$_example: مندوب فوري', 'مندوب', '01000000002', '1000'],
      ['الدرج', 'درج'],
      ['إنستا باي', 'إنستا باي'],
    ],
  ),
  const SheetToWrite(
    name: _customers,
    widths: [30, 20, 16],
    asText: {1},
    examples: 1,
    rows: [
      [_name, _phone, _owes],
      ['$_example: محمد علي', '01000000003', '350'],
    ],
  ),
  const SheetToWrite(
    name: _repairs,
    widths: [30, 20, 24, 30, 16],
    asText: {1},
    examples: 1,
    rows: [
      [_name, _phone, _device, _fault, _left],
      ['$_example: محمد علي', '01000000003', 'Samsung A15', 'شاشة', '700'],
    ],
  ),
]);

/// A row the program understood.
class SheetLine {
  const SheetLine(this.sheet, this.row, this.name, this.line);

  final String sheet, name;
  final int row;
  final ImportLine line;

  String get place => placeOf(sheet, row);
}

String placeOf(String sheet, int row) => 'صفحة «$sheet» صف $row';

class ReadSheet {
  const ReadSheet(this.lines, this.problems);

  final List<SheetLine> lines;

  /// What the program could not make out, in words.
  final List<String> problems;
}

class _Unclear implements Exception {
  const _Unclear(this.words);
  final String words;
}

/// One row, by the titles of its columns.
class _Row {
  const _Row(this._columns, this._cells);

  final Map<String, int> _columns;
  final List<String> _cells;

  String text(String column) {
    final i = _columns[column];
    final cell = i == null || i >= _cells.length ? '' : _cells[i];
    if (cell == lostDigits) {
      throw _Unclear(
        'رقم «$column» طويل، وإكسل ضيّع آخره. خلّي الخانة نص (Text) '
        'واكتبه تاني',
      );
    }
    return cell;
  }

  int? amount(String column) {
    final typed = text(column);
    if (typed.isEmpty) return null;
    return parsePounds(typed) ??
        (throw _Unclear('«$column» لازم يكون رقم، والمكتوب «$typed»'));
  }

  int count(String column) {
    final typed = text(column);
    if (typed.isEmpty) return 0;
    final n = int.tryParse(latinDigits(typed));
    return n != null && n >= 0 && n <= 1000000
        ? n
        : throw _Unclear('«$column» لازم تكون رقم صحيح، والمكتوب «$typed»');
  }

  T choice<T>(String column, Map<String, T> all) {
    final typed = text(column);
    for (final MapEntry(:key, :value) in all.entries) {
      if (_plain(key) == _plain(typed)) return value;
    }
    throw _Unclear(
      typed.isEmpty
          ? 'اختار «$column»'
          : '«$column» لازم يكون واحد من: ${all.keys.join('، ')}',
    );
  }
}

/// However it was typed, it is one word.
String _plain(String text) => text
    .replaceAll(RegExp('[أإآ]'), 'ا')
    .replaceAll('ة', 'ه')
    .replaceAll('ى', 'ي')
    .replaceAll(RegExp(r'[\s*]'), '');

/// Reads a filled sheet. Throws [NotExcel] for any other file.
ReadSheet readShopSheet(Uint8List file) {
  final sheets = {
    for (final MapEntry(:key, :value) in readXlsx(file).entries)
      _plain(key): value,
  };
  final lines = <SheetLine>[];
  final problems = <String>[];
  var known = 0;

  void read(
    String sheet,
    List<String> needed,
    ImportLine? Function(_Row row) lineOf,
  ) {
    final rows = sheets[_plain(sheet)];
    if (rows == null) return;
    known++;
    if (rows.isEmpty) return;
    final columns = {
      for (final (i, title) in rows.first.cells.indexed) _plain(title): i,
    };
    final missing = [
      for (final c in needed)
        if (!columns.containsKey(_plain(c))) '«$c»',
    ];
    if (missing.isNotEmpty) {
      problems.add('صفحة «$sheet»: مش لاقي عمود ${missing.join(' و')}');
      return;
    }
    final byTitle = {
      for (final t in const [
        _name,
        _type,
        _phone,
        _price,
        _cost,
        _quantity,
        _barcode,
        _serials,
        _balance,
        _owes,
        _device,
        _fault,
        _left,
      ])
        t: ?columns[_plain(t)],
    };
    for (final r in rows.skip(1)) {
      final row = _Row(byTitle, r.cells);
      try {
        final name = row.text(_name);
        if (_plain(name).startsWith(_example)) continue;
        // Notes beside the table are not rows of it.
        if (byTitle.values.every(
          (i) => i >= r.cells.length || r.cells[i].isEmpty,
        )) {
          continue;
        }
        if (name.isEmpty) throw const _Unclear('اكتب الاسم');
        final line = lineOf(row);
        if (line != null) lines.add(SheetLine(sheet, r.number, name, line));
      } on _Unclear catch (e) {
        problems.add('${placeOf(sheet, r.number)}: ${e.words}');
      }
    }
  }

  read(_accounts, [_name, _type, _balance], (row) {
    final kind = row.choice(_type, _accountTypes);
    final balance = row.amount(_balance) ?? 0;
    // These two are in the sheet already, for whoever wants them.
    if (balance == 0 &&
        (kind == AccountKind.drawer || kind == AccountKind.instapay)) {
      return null;
    }
    return ImportAccount(
      kind: kind,
      name: row.text(_name),
      phone: row.text(_phone),
      balance: balance,
    );
  });
  read(_items, [_name, _type, _price], (row) {
    final (section, used) = row.choice(_type, _itemTypes);
    final serials = [
      for (final s in row.text(_serials).split(RegExp(r'[,،;؛\n\r/]+')))
        if (s.trim().isNotEmpty) s.trim(),
    ];
    if (section == ProductSection.accessory && serials.isNotEmpty) {
      throw const _Unclear('الإكسسوار مالوش سيريال. اكتب الكمية بس');
    }
    final barcode = row.text(_barcode);
    return ImportItem(
      section: section,
      used: used,
      name: row.text(_name),
      price: row.amount(_price) ?? 0,
      cost: row.amount(_cost),
      quantity: row.count(_quantity),
      barcode: barcode.isEmpty ? null : barcode,
      serials: serials,
    );
  });
  read(
    _customers,
    [_name, _owes],
    (row) => ImportCustomer(
      name: row.text(_name),
      phone: row.text(_phone),
      owes: row.amount(_owes) ?? 0,
    ),
  );
  read(
    _repairs,
    [_name, _device, _fault],
    (row) => ImportRepair(
      RepairDetails(
        customer: row.text(_name),
        phone: row.text(_phone),
        device: row.text(_device),
        fault: row.text(_fault),
        cost: row.amount(_left),
      ),
    ),
  );
  if (known == 0) throw const NotExcel();
  return ReadSheet(lines, problems);
}
