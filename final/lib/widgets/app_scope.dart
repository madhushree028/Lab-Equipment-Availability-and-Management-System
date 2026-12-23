import 'package:flutter/widgets.dart';

import '../providers/lab_data.dart';
export '../providers/lab_data.dart';

class LabScope extends InheritedNotifier<LabData> {
  const LabScope({super.key, required LabData data, required super.child}) : super(notifier: data);

  static LabData of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<LabScope>()!.notifier!;
}
