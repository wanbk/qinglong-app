import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qinglong_app/base/ql_app_bar.dart';
import 'package:qinglong_app/base/single_account_page.dart';
import 'package:qinglong_app/base/theme.dart';
import 'package:qinglong_app/utils/extension.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  Map<String, dynamic>? overview;
  String? systemInfo;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => loading = true);
    try {
      final api = SingleAccountPageState.ofApi(context);

      final results = await Future.wait([
        api.dashboardOverview(),
        api.dashboardSystem(),
      ]);

      if (results[0].success && results[0].bean != null) {
        try {
          var json = jsonDecode(results[0].bean!);
          overview = json["data"] ?? json;
        } catch (_) {}
      }

      if (results[1].success && results[1].bean != null) {
        systemInfo = results[1].bean;
      }
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ref.watch(themeProvider).themeColor.bg2Color(),
      appBar: QlAppBar(
        canBack: true,
        title: "Dashboard",
        actions: [
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: _loadData,
            child: Icon(
              CupertinoIcons.refresh,
              color: ref.watch(themeProvider).primaryColor,
            ),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CupertinoActivityIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(15),
                children: [
                  _buildOverviewSection(),
                  const SizedBox(height: 15),
                  _buildSystemSection(),
                ],
              ),
            ),
    );
  }

  Widget _buildOverviewSection() {
    if (overview == null) {
      return _buildCard(
        title: "Task Overview",
        child: const Text("Dashboard API not available. Requires QingLong >= 2.17.0"),
      );
    }

    final total = overview!["total"] ?? 0;
    final enabled = overview!["enabled"] ?? 0;
    final disabled = overview!["disabled"] ?? 0;
    final running = overview!["running"] ?? 0;
    final todaySuccess = overview!["todaySuccess"] ?? 0;
    final todayFailed = overview!["todayFailed"] ?? 0;
    final todayTotal = overview!["todayTotal"] ?? 0;
    final successRate = overview!["successRate"] ?? 0;

    return _buildCard(
      title: "Task Overview",
      child: Column(
        children: [
          Row(
            children: [
              _buildStatItem("Total", "$total", CupertinoIcons.list_bullet),
              _buildStatItem("Enabled", "$enabled", CupertinoIcons.checkmark_circle),
              _buildStatItem("Disabled", "$disabled", CupertinoIcons.xmark_circle),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _buildStatItem("Running", "$running", CupertinoIcons.play_circle),
              _buildStatItem("Today", "$todayTotal", CupertinoIcons.calendar),
              _buildStatItem(
                "Success Rate",
                "${successRate is double ? successRate.toStringAsFixed(1) : successRate}%",
                CupertinoIcons.chart_bar,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _buildStatItem("Success", "$todaySuccess", CupertinoIcons.checkmark_seal_fill,
                  color: const Color(0xff5DD16F)),
              _buildStatItem("Failed", "$todayFailed", CupertinoIcons.clear_fill,
                  color: const Color(0xffFB5858)),
              const Spacer(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSystemSection() {
    Map<String, dynamic>? sysData;
    if (systemInfo != null) {
      try {
        var json = jsonDecode(systemInfo!);
        sysData = json["data"] ?? json;
      } catch (_) {}
    }

    return _buildCard(
      title: "System Info",
      child: sysData == null
          ? const Text("System info not available")
          : Column(
              children: [
                if (sysData["cpuUsage"] != null)
                  _buildInfoRow("CPU", "${sysData["cpuUsage"] is double ? (sysData["cpuUsage"] as double).toStringAsFixed(1) : sysData["cpuUsage"]}%"),
                if (sysData["memUsage"] != null)
                  _buildInfoRow("Memory", "${sysData["memUsage"] is double ? (sysData["memUsage"] as double).toStringAsFixed(1) : sysData["memUsage"]}%"),
                if (sysData["diskUsage"] != null)
                  _buildInfoRow("Disk", "${sysData["diskUsage"] is double ? (sysData["diskUsage"] as double).toStringAsFixed(1) : sysData["diskUsage"]}%"),
                if (sysData["uptime"] != null)
                  _buildInfoRow("Uptime", _formatUptime(sysData["uptime"])),
                if (sysData["loadAverage"] != null)
                  _buildInfoRow("Load Avg", sysData["loadAverage"].toString()),
              ],
            ),
    );
  }

  String _formatUptime(dynamic uptime) {
    if (uptime is int) {
      final days = uptime ~/ 86400;
      final hours = (uptime % 86400) ~/ 3600;
      final minutes = (uptime % 3600) ~/ 60;
      if (days > 0) return "${days}d ${hours}h ${minutes}m";
      if (hours > 0) return "${hours}h ${minutes}m";
      return "${minutes}m";
    }
    return uptime.toString();
  }

  Widget _buildCard({required String title, required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: ref.watch(themeProvider).themeColor.settingBordorColor(),
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: ref.watch(themeProvider).themeColor.titleColor(),
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, {Color? color}) {
    final itemColor = color ?? ref.watch(themeProvider).primaryColor;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: itemColor.withOpacity(0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Icon(icon, size: 22, color: itemColor),
              const SizedBox(height: 6),
              Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: itemColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: ref.watch(themeProvider).themeColor.descColor(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: ref.watch(themeProvider).themeColor.descColor(),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: ref.watch(themeProvider).primaryColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: ref.watch(themeProvider).primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
