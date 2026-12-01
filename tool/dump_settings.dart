// 一次性工具：把复制出来的 Hive 设置箱dump成文本，方便固化成默认值。
import 'dart:io';

import 'package:hive_ce/hive.dart';

Future<void> main(List<String> args) async {
  final dir = args.isNotEmpty ? args[0] : r'C:\dev\hive_copy';
  Hive.init(dir);
  final out = StringBuffer();
  for (final name in ['setting', 'video', 'localcache']) {
    final f = File('$dir\\$name.hive');
    if (!f.existsSync()) continue;
    try {
      final box = await Hive.openBox(name);
      out.writeln('=== $name (${box.length}) ===');
      for (final k in box.keys) {
        out.writeln('$k = ${box.get(k)}');
      }
      await box.close();
    } catch (e) {
      out.writeln('=== $name 打开失败: $e ===');
    }
  }
  File(r'C:\dev\hive_dump.txt').writeAsStringSync(out.toString());
  stdout.writeln('dumped');
  exit(0);
}
