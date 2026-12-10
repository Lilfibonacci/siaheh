import 'package:siaheh/domain/entities/pro_entitlement.dart';

abstract interface class ProLocalDataSource {
  ProEntitlement getEntitlement();
  Future<void> saveEntitlement(ProEntitlement entitlement);
}
