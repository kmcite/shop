import 'package:flutter_pod/flutter_pod.dart';
import 'package:shop/business/shop_pods.dart';
import 'package:shop/ui/shop_ui.dart';

import '../../models/bulk_shipment_model.dart';
import 'bulk_step_access.dart';

void openBulkTimelineStep(
  BuildContext context, {
  required String shipmentId,
  required BulkShipmentStatus status,
  required int stepIndex,
}) {
  if (stepIndex < 0 || stepIndex >= BulkStepAccess.stepCount) return;
  context
      .read(shopCubitPod.notifier)
      .openBulkShipment(
        shipmentId,
        initialStep: stepIndex,
      );
}
