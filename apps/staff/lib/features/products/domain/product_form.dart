import 'package:fonkhana_data/fonkhana_data.dart';

/// What can be done to the stock by filling a form.
enum ProductAction { add, edit, receive, count, serial, removePiece }

/// [item] is null when it is new; [piece] is the device it is about.
typedef ProductForm = ({
  ProductAction action,
  StockItem? item,
  StockPiece? piece,
});

/// Which item a screen is about; [piece] is the device that was scanned.
typedef ProductRef = ({String id, String name, String? piece});
