import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:siaheh/data/datasources/obligation_local_data_source.dart';
import 'package:siaheh/data/dtos/financial_obligation_dto.dart';

/// Hive-backed storage for installments and cheque commitments in the
/// `financial_obligations` box using safe ASCII keys.
class ObligationLocalDataSourceImpl implements ObligationLocalDataSource {
  ObligationLocalDataSourceImpl(this._box);

  static const String obligationsBox = 'financial_obligations';

  final Box<Map<dynamic, dynamic>> _box;

  static Future<ObligationLocalDataSourceImpl> open() async {
    final box = await Hive.openBox<Map<dynamic, dynamic>>(obligationsBox);
    return ObligationLocalDataSourceImpl(box);
  }

  static String _safeKey(String raw) {
    if (raw.isNotEmpty && raw.length <= 200) {
      var printableAscii = true;
      for (final unit in raw.codeUnits) {
        if (unit < 0x20 || unit > 0x7E) {
          printableAscii = false;
          break;
        }
      }
      if (printableAscii) return raw;
    }
    var h = 0x811c9dc5;
    for (final c in raw.codeUnits) {
      h = ((h ^ c) * 0x01000193) & 0xFFFFFFFF;
    }
    return 'k_${h.toRadixString(16).padLeft(8, '0')}';
  }

  @override
  List<FinancialObligationDto> obligations() =>
      _box.values.map(FinancialObligationDto.fromMap).toList()
        ..sort((a, b) => a.dueDateMs.compareTo(b.dueDateMs));

  @override
  Future<void> putObligations(List<FinancialObligationDto> items) async {
    if (items.isEmpty) return;
    await _box.putAll({
      for (final item in items) _safeKey(item.id): item.toMap(),
    });
  }

  @override
  Future<void> deleteObligation(String id) => _box.delete(_safeKey(id));

  @override
  Future<void> deleteObligationGroup(String groupId) async {
    final List<dynamic> keysToDelete = <dynamic>[];
    for (final entry in _box.toMap().entries) {
      final dto = FinancialObligationDto.fromMap(entry.value);
      if (dto.groupId == groupId) {
        keysToDelete.add(entry.key);
      }
    }
    if (keysToDelete.isNotEmpty) {
      await _box.deleteAll(keysToDelete);
    }
  }
}
