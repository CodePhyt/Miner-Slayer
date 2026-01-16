class DashboardData {
  final int threatScore;
  final double cpuPercent;
  final double memoryPercent;
  final int totalProcesses;
  final List<SuspiciousProcess> suspiciousProcesses;
  final List<SuspiciousConnection> suspiciousConnections;
  final List<NetworkConnection> activeConnections;
  final List<ProcessInfo> processes;

  DashboardData({
    required this.threatScore,
    required this.cpuPercent,
    required this.memoryPercent,
    required this.totalProcesses,
    required this.suspiciousProcesses,
    required this.suspiciousConnections,
    required this.activeConnections,
    required this.processes,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      threatScore: json['threat_score'] ?? 0,
      cpuPercent: (json['cpu_percent'] ?? 0.0).toDouble(),
      memoryPercent: (json['memory_percent'] ?? 0.0).toDouble(),
      totalProcesses: json['total_processes'] ?? 0,
      suspiciousProcesses: (json['suspicious_processes'] as List<dynamic>?)
              ?.map((p) => SuspiciousProcess.fromJson(p))
              .toList() ??
          [],
      suspiciousConnections: (json['suspicious_connections'] as List<dynamic>?)
              ?.map((c) => SuspiciousConnection.fromJson(c))
              .toList() ??
          [],
      activeConnections: (json['active_connections'] as List<dynamic>?)
              ?.map((c) => NetworkConnection.fromJson(c))
              .toList() ??
          [],
      processes: (json['processes'] as List<dynamic>?)
              ?.map((p) => ProcessInfo.fromJson(p))
              .toList() ??
          [],
    );
  }
}

class SuspiciousProcess {
  final int pid;
  final String name;
  final double cpu;
  final double memory;
  final String reason;
  final String detectedAt;
  final String? hash;

  SuspiciousProcess({
    required this.pid,
    required this.name,
    required this.cpu,
    required this.memory,
    required this.reason,
    required this.detectedAt,
    this.hash,
  });

  factory SuspiciousProcess.fromJson(Map<String, dynamic> json) {
    return SuspiciousProcess(
      pid: json['pid'] ?? 0,
      name: json['name'] ?? 'unknown',
      cpu: (json['cpu'] ?? 0.0).toDouble(),
      memory: (json['memory'] ?? 0.0).toDouble(),
      reason: json['reason'] ?? '',
      detectedAt: json['detected_at'] ?? '',
      hash: json['hash'],
    );
  }
}

class SuspiciousConnection {
  final String srcIp;
  final String dstIp;
  final int dstPort;
  final String protocol;
  final String reason;
  final int packetCount;
  final String detectedAt;

  SuspiciousConnection({
    required this.srcIp,
    required this.dstIp,
    required this.dstPort,
    required this.protocol,
    required this.reason,
    required this.packetCount,
    required this.detectedAt,
  });

  factory SuspiciousConnection.fromJson(Map<String, dynamic> json) {
    return SuspiciousConnection(
      srcIp: json['src_ip'] ?? '',
      dstIp: json['dst_ip'] ?? '',
      dstPort: json['dst_port'] ?? 0,
      protocol: json['protocol'] ?? 'TCP',
      reason: json['reason'] ?? '',
      packetCount: json['packet_count'] ?? 0,
      detectedAt: json['detected_at'] ?? '',
    );
  }
}

class NetworkConnection {
  final String laddr;
  final String raddr;
  final String status;
  final int? pid;
  final bool isSuspicious;

  NetworkConnection({
    required this.laddr,
    required this.raddr,
    required this.status,
    this.pid,
    this.isSuspicious = false,
  });

  factory NetworkConnection.fromJson(Map<String, dynamic> json) {
    return NetworkConnection(
      laddr: json['laddr'] ?? 'N/A',
      raddr: json['raddr'] ?? 'N/A',
      status: json['status'] ?? 'unknown',
      pid: json['pid'],
      isSuspicious: json['is_suspicious'] ?? false,
    );
  }
}

class ProcessInfo {
  final int pid;
  final String name;
  final double cpu;
  final double memory;
  final String exe;

  ProcessInfo({
    required this.pid,
    required this.name,
    required this.cpu,
    required this.memory,
    required this.exe,
  });

  factory ProcessInfo.fromJson(Map<String, dynamic> json) {
    return ProcessInfo(
      pid: json['pid'] ?? 0,
      name: json['name'] ?? 'unknown',
      cpu: (json['cpu'] ?? 0.0).toDouble(),
      memory: (json['memory'] ?? 0.0).toDouble(),
      exe: json['exe'] ?? '',
    );
  }
}
