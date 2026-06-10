import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qinglong_app/base/http/http.dart';
import 'package:qinglong_app/base/ql_app_bar.dart';
import 'package:qinglong_app/base/single_account_page.dart';
import 'package:qinglong_app/base/theme.dart';
import 'package:qinglong_app/utils/extension.dart';

class SystemConfigPage extends ConsumerStatefulWidget {
  const SystemConfigPage({Key? key}) : super(key: key);

  @override
  ConsumerState<SystemConfigPage> createState() => _SystemConfigPageState();
}

class _SystemConfigPageState extends ConsumerState<SystemConfigPage> {
  Map<String, dynamic>? config;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    setState(() => loading = true);
    try {
      final response = await SingleAccountPageState.ofApi(context).getSystemConfig();
      if (response.success && response.bean != null) {
        var json = jsonDecode(response.bean!);
        config = json["data"] ?? json;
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
        title: "System Config",
        actions: [
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: _loadConfig,
            child: Icon(
              CupertinoIcons.refresh,
              color: ref.watch(themeProvider).primaryColor,
            ),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CupertinoActivityIndicator())
          : config == null
              ? Center(
                  child: Text(
                    "Failed to load config",
                    style: TextStyle(
                      color: ref.watch(themeProvider).themeColor.descColor(),
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadConfig,
                  child: ListView(
                    padding: const EdgeInsets.all(15),
                    children: [
                      _buildSection("Log Settings", [
                        _buildConfigItem(
                          "Log Remove Frequency",
                          "${config!["logRemoveFrequency"] ?? "Not set"} days",
                          CupertinoIcons.clock,
                          () => _showEditDialog(
                            "Log Remove Frequency",
                            "logRemoveFrequency",
                            config!["logRemoveFrequency"]?.toString() ?? "",
                            isNumber: true,
                          ),
                        ),
                      ]),
                      const SizedBox(height: 15),
                      _buildSection("Task Settings", [
                        _buildConfigItem(
                          "Cron Concurrency",
                          "${config!["cronConcurrency"] ?? "Not set"}",
                          CupertinoIcons.speedometer,
                          () => _showEditDialog(
                            "Cron Concurrency",
                            "cronConcurrency",
                            config!["cronConcurrency"]?.toString() ?? "",
                            isNumber: true,
                          ),
                        ),
                      ]),
                      const SizedBox(height: 15),
                      _buildSection("Mirror Sources", [
                        _buildConfigItem(
                          "Node Mirror",
                          config!["nodeMirror"]?.toString() ?? "Default",
                          CupertinoIcons.globe,
                          () => _showEditDialog("Node Mirror", "nodeMirror", config!["nodeMirror"]?.toString() ?? ""),
                        ),
                        _buildConfigItem(
                          "Python Mirror",
                          config!["pythonMirror"]?.toString() ?? "Default",
                          CupertinoIcons.globe,
                          () => _showEditDialog("Python Mirror", "pythonMirror", config!["pythonMirror"]?.toString() ?? ""),
                        ),
                        _buildConfigItem(
                          "Linux Mirror",
                          config!["linuxMirror"]?.toString() ?? "Default",
                          CupertinoIcons.globe,
                          () => _showEditDialog("Linux Mirror", "linuxMirror", config!["linuxMirror"]?.toString() ?? ""),
                        ),
                      ]),
                      const SizedBox(height: 15),
                      _buildSection("Network", [
                        _buildConfigItem(
                          "Dependence Proxy",
                          config!["dependenceProxy"]?.toString() ?? "Not set",
                          CupertinoIcons.shield,
                          () => _showEditDialog("Dependence Proxy", "dependenceProxy", config!["dependenceProxy"]?.toString() ?? ""),
                        ),
                      ]),
                      const SizedBox(height: 15),
                      _buildSection("Timezone", [
                        _buildConfigItem(
                          "Timezone",
                          config!["timezone"]?.toString() ?? "Not set",
                          CupertinoIcons.time,
                          () => _showEditDialog("Timezone", "timezone", config!["timezone"]?.toString() ?? ""),
                        ),
                      ]),
                      const SizedBox(height: 15),
                      _buildSection("Notifications", [
                        _buildConfigItem(
                          "Test Notification",
                          "Send a test message",
                          CupertinoIcons.bell,
                          () => _testNotification(),
                        ),
                      ]),
                      const SizedBox(height: 15),
                      _buildSection("Danger Zone", [
                        _buildConfigItem(
                          "Update System",
                          "Pull latest and restart",
                          CupertinoIcons.arrow_down_circle,
                          () => _showConfirmDialog(
                            "Update System",
                            "This will pull the latest version and restart. Continue?",
                            () => _systemUpdate(),
                          ),
                          isDestructive: true,
                        ),
                      ]),
                    ],
                  ),
                ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: ref.watch(themeProvider).themeColor.descColor(),
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: ref.watch(themeProvider).themeColor.settingBordorColor(),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              for (int i = 0; i < children.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    indent: 50,
                    color: ref.watch(themeProvider).themeColor.bg2Color(),
                  ),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildConfigItem(String title, String subtitle, IconData icon, VoidCallback onTap, {bool isDestructive = false}) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isDestructive ? const Color(0xffFB5858) : ref.watch(themeProvider).primaryColor,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: isDestructive ? const Color(0xffFB5858) : ref.watch(themeProvider).themeColor.titleColor(),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: ref.watch(themeProvider).themeColor.descColor(),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              CupertinoIcons.right_chevron,
              size: 14,
              color: ref.watch(themeProvider).themeColor.descColor(),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditDialog(String title, String key, String currentValue, {bool isNumber = false}) {
    final controller = TextEditingController(text: currentValue);
    showCupertinoDialog(
      useRootNavigator: false,
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Material(
              color: Colors.transparent,
              child: TextField(
                controller: controller,
                keyboardType: isNumber ? TextInputType.number : TextInputType.text,
                decoration: InputDecoration(
                  hintText: "Enter value",
                  contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text("Cancel", style: TextStyle(color: Color(0xff999999))),
            onPressed: () => Navigator.of(context).pop(),
          ),
          CupertinoDialogAction(
            child: Text("Save", style: TextStyle(color: ref.watch(themeProvider).primaryColor)),
            onPressed: () async {
              Navigator.of(context).pop();
              await _updateConfig(key, controller.text.trim(), isNumber: isNumber);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _updateConfig(String key, String value, {bool isNumber = false}) async {
    dynamic bodyValue = isNumber ? (int.tryParse(value) ?? value) : value;
    final api = SingleAccountPageState.ofApi(context);
    HttpResponse response;

    switch (key) {
      case "logRemoveFrequency":
        response = await api.logDelTime(int.tryParse(value) ?? 7);
        break;
      case "cronConcurrency":
      case "dependenceProxy":
      case "nodeMirror":
      case "pythonMirror":
      case "linuxMirror":
      case "timezone":
        // Use generic system config update
        response = await _putSystemConfig(key, bodyValue);
        break;
      default:
        response = await _putSystemConfig(key, bodyValue);
    }

    if (response.success) {
      "Updated".toast();
      _loadConfig();
    } else {
      response.message.toast();
    }
  }

  Future<HttpResponse> _putSystemConfig(String key, dynamic value) async {
    // Use the generic system config endpoint
    try {
      final http = SingleAccountPageState.ofHttp(context);
      return await http!.put<NullResponse>(
        "/api/system/config/$key",
        value is int ? {"value": value} : {"value": value},
      );
    } catch (e) {
      return HttpResponse(success: false, code: 500, message: e.toString());
    }
  }

  void _testNotification() async {
    final response = await SingleAccountPageState.ofApi(context).testNotification(
      "QingLong App Test",
      "This is a test notification from QingLong App",
    );
    if (response.success) {
      "Notification sent".toast();
    } else {
      response.message.toast();
    }
  }

  void _systemUpdate() async {
    final response = await SingleAccountPageState.ofApi(context).systemUpdate();
    if (response.success) {
      "System update initiated".toast();
    } else {
      response.message.toast();
    }
  }

  void _showConfirmDialog(String title, String message, VoidCallback onConfirm) {
    showCupertinoDialog(
      useRootNavigator: false,
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            child: const Text("Cancel", style: TextStyle(color: Color(0xff999999))),
            onPressed: () => Navigator.of(context).pop(),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            child: const Text("Confirm"),
            onPressed: () {
              Navigator.of(context).pop();
              onConfirm();
            },
          ),
        ],
      ),
    );
  }
}
