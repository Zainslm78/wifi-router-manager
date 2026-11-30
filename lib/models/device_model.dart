class ConnectedDevice {
  final String ip;
  final String mac;
  final String name;
  final String signalStrength;
  final String connectionType;
  double currentSpeedKbps; // Live current bandwidth (KB/s or MB/s)
  double totalDataUsedMB;  // Total data consumed (MB / GB)
  bool isBlocked;

  ConnectedDevice({
    required this.ip,
    required this.mac,
    required this.name,
    this.signalStrength = '-58 dBm',
    this.connectionType = '5 GHz',
    this.currentSpeedKbps = 120.0,
    this.totalDataUsedMB = 512.0,
    this.isBlocked = false,
  });

  String get formattedCurrentSpeed {
    if (isBlocked) return "0 KB/s";
    if (currentSpeedKbps >= 1024) {
      return "${(currentSpeedKbps / 1024).toStringAsFixed(1)} MB/s";
    }
    return "${currentSpeedKbps.toStringAsFixed(0)} KB/s";
  }

  String get formattedTotalData {
    if (totalDataUsedMB >= 1024) {
      return "${(totalDataUsedMB / 1024).toStringAsFixed(2)} GB";
    }
    return "${totalDataUsedMB.toStringAsFixed(0)} MB";
  }

  Map<String, dynamic> toJson() => {
    'ip': ip,
    'mac': mac,
    'name': name,
    'signalStrength': signalStrength,
    'connectionType': connectionType,
    'currentSpeedKbps': currentSpeedKbps,
    'totalDataUsedMB': totalDataUsedMB,
    'isBlocked': isBlocked,
  };

  factory ConnectedDevice.fromJson(Map<String, dynamic> json) => ConnectedDevice(
    ip: json['ip'] ?? '',
    mac: json['mac'] ?? '',
    name: json['name'] ?? 'Unknown Device',
    signalStrength: json['signalStrength'] ?? '-60 dBm',
    connectionType: json['connectionType'] ?? '2.4 GHz',
    currentSpeedKbps: (json['currentSpeedKbps'] as num?)?.toDouble() ?? 0.0,
    totalDataUsedMB: (json['totalDataUsedMB'] as num?)?.toDouble() ?? 0.0,
    isBlocked: json['isBlocked'] ?? false,
  );
}
