import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/dashboard_controller.dart';

class RuanganPage extends StatelessWidget {
  const RuanganPage({super.key});

  @override
  Widget build(BuildContext context) {
    final DashboardController controller = Get.find<DashboardController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Ruangan')),
      body: RefreshIndicator(
        onRefresh: controller.dashboard,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: [
            Obx(() {
              final total = controller.totalRuangan.value;
              final tersedia = controller.ruanganTersedia.value;
              final terpakai = total - tersedia;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total Ruangan: $total',
                      style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 8),
                  Text('Tersedia: $tersedia',
                      style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 8),
                  Text('Sedang dipakai: $terpakai',
                      style: const TextStyle(fontSize: 16)),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}