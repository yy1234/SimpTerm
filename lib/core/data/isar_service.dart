import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:simptem/features/hosts/data/models/host.dart';

class IsarService {
  Isar? _instance;

  Future<Isar> open() async {
    if (_instance != null) {
      return _instance!;
    }
    final dir = await getApplicationDocumentsDirectory();
    _instance = await Isar.open(
      [HostSchema],
      directory: dir.path,
    );
    return _instance!;
  }
}
