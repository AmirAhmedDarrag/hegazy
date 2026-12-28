import 'package:fonkhana_data/fonkhana_data.dart';

/// What can be done to a repair by filling a form.
enum RepairAction { receive, edit, pay, unrepaired }

/// [repair] is null when a device is taken in.
typedef RepairForm = ({RepairAction action, Repair? repair});

typedef RepairRef = ({String id, int? number});
