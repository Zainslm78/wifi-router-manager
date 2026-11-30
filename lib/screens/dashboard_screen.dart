import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/router_service.dart';
import '../models/device_model.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback onToggleTheme;
  final bool isDarkMode;

  const DashboardScreen({
    super.key,
    required this.onToggleTheme,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    final router = context.watch<RouterService>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Wi-Fi Hub",
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 24),
            ),
            Text(
              "Live Bandwidth & Device Monitor",
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: onToggleTheme,
            tooltip: "Toggle Theme",
          ),
          IconButton(
            icon: const Icon(Icons.restart_alt_outlined),
            tooltip: "Reboot Router",
            onPressed: () => _confirmReboot(context, router),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => router.connectToRouter(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Router & Total Traffic Card
              _buildLiveTrafficOverviewCard(context, router),
              const SizedBox(height: 20),

              // Speed Test Section
              _buildSpeedTestCard(context, router),
              const SizedBox(height: 24),

              // Connected Devices Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Active Users & Data (${router.activeDevices.length})",
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    "${router.blockedDevices.length} Blocked",
                    style: TextStyle(
                      fontSize: 13,
                      color: router.blockedDevices.isNotEmpty ? Colors.redAccent : Colors.grey,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Active Devices List with Live Data Meters
              ...router.activeDevices.map((device) => _buildDeviceCard(context, router, device)),

              if (router.blockedDevices.isNotEmpty) ...[
                const SizedBox(height: 24),
                const Text(
                  "Blocked Devices (0 KB/s Traffic)",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.redAccent),
                ),
                const SizedBox(height: 12),
                ...router.blockedDevices.map((device) => _buildDeviceCard(context, router, device)),
              ],

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLiveTrafficOverviewCard(BuildContext context, RouterService router) {
    final theme = Theme.of(context);
    double totalSpeedMb = router.totalLiveNetworkSpeedKbps / 1024.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.router_outlined, color: Color(0xFF10B981), size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Gateway 192.168.1.1",
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFF10B981),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            "${router.activeDevices.length} active • Live Traffic",
                            style: const TextStyle(fontSize: 13, color: Colors.grey),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      "${totalSpeedMb.toStringAsFixed(2)} MB/s",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF38BDF8),
                      ),
                    ),
                    const Text(
                      "Live Network Load",
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpeedTestCard(BuildContext context, RouterService router) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Speed & Latency",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                ElevatedButton.icon(
                  onPressed: router.isTestingSpeed ? null : () => router.runSpeedTest(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  ),
                  icon: router.isTestingSpeed
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.speed, size: 16),
                  label: Text(router.isTestingSpeed ? "Testing..." : "Run Test"),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _buildMetricItem("PING", "${router.ping.toStringAsFixed(0)} ms", Icons.network_ping),
                Container(width: 1, height: 40, color: theme.dividerColor),
                _buildMetricItem("DOWNLOAD", "${router.downloadSpeed.toStringAsFixed(1)} Mbps", Icons.arrow_downward),
                Container(width: 1, height: 40, color: theme.dividerColor),
                _buildMetricItem("UPLOAD", "${router.uploadSpeed.toStringAsFixed(1)} Mbps", Icons.arrow_upward),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricItem(String label, String value, IconData icon) {
    return Expanded(
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceCard(BuildContext context, RouterService router, ConnectedDevice device) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: device.isBlocked
                          ? Colors.redAccent.withOpacity(0.1)
                          : theme.colorScheme.secondary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      device.name.toLowerCase().contains("phone") || device.name.toLowerCase().contains("oneplus")
                          ? Icons.phone_android
                          : (device.name.toLowerCase().contains("tv") ? Icons.tv : Icons.laptop),
                      color: device.isBlocked ? Colors.redAccent : theme.colorScheme.secondary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                device.name,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  decoration: device.isBlocked ? TextDecoration.lineThrough : null,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              icon: const Icon(Icons.edit_outlined, size: 14, color: Colors.grey),
                              onPressed: () => _showRenameDialog(context, router, device),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "${device.ip}  •  ${device.mac}",
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () => router.toggleBlockDevice(device.mac),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: device.isBlocked ? const Color(0xFF10B981) : Colors.redAccent,
                      side: BorderSide(
                        color: device.isBlocked ? const Color(0xFF10B981) : Colors.redAccent.withOpacity(0.5),
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    ),
                    child: Text(
                      device.isBlocked ? "Unblock" : "Block",
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 10),
              // Live Data Usage & Speed Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.speed, size: 14, color: Color(0xFF38BDF8)),
                      const SizedBox(width: 4),
                      Text(
                        "Live Speed: ",
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      Text(
                        device.formattedCurrentSpeed,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: device.isBlocked ? Colors.grey : const Color(0xFF38BDF8),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Icon(Icons.data_usage, size: 14, color: Color(0xFF10B981)),
                      const SizedBox(width: 4),
                      Text(
                        "Total Used: ",
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      Text(
                        device.formattedTotalData,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF10B981),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRenameDialog(BuildContext context, RouterService router, ConnectedDevice device) {
    final controller = TextEditingController(text: device.name);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Rename Device"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: "Device Name",
            hintText: "e.g. Salman's OnePlus",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                router.renameDevice(device.mac, controller.text.trim());
              }
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void _confirmReboot(BuildContext context, RouterService router) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Reboot Router?"),
        content: const Text("Are you sure you want to reboot the gateway router (192.168.1.1)? Your connection will temporarily restart."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
            onPressed: () {
              Navigator.pop(context);
              router.rebootRouter();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Reboot command sent to 192.168.1.1")),
              );
            },
            child: const Text("Reboot"),
          ),
        ],
      ),
    );
  }
}
