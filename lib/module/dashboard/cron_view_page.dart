import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qinglong_app/base/commit_button.dart';
import 'package:qinglong_app/base/ql_app_bar.dart';
import 'package:qinglong_app/base/single_account_page.dart';
import 'package:qinglong_app/base/theme.dart';
import 'package:qinglong_app/utils/extension.dart';

class CronViewPage extends ConsumerStatefulWidget {
  const CronViewPage({Key? key}) : super(key: key);

  @override
  ConsumerState<CronViewPage> createState() => _CronViewPageState();
}

class _CronViewPageState extends ConsumerState<CronViewPage> {
  List<Map<String, dynamic>> views = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadViews();
  }

  Future<void> _loadViews() async {
    setState(() => loading = true);
    try {
      final response = await SingleAccountPageState.ofApi(context).getCronViews();
      if (response.success && response.bean != null) {
        var json = jsonDecode(response.bean!);
        var data = json["data"] ?? json;
        if (data is List) {
          views = data.map((e) => Map<String, dynamic>.from(e)).toList();
        }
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
        title: "任务视图",
        actions: [
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: _showAddDialog,
            child: Icon(
              CupertinoIcons.add,
              color: ref.watch(themeProvider).primaryColor,
            ),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CupertinoActivityIndicator())
          : views.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        CupertinoIcons.collections,
                        size: 48,
                        color: ref.watch(themeProvider).themeColor.descColor(),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "No views yet",
                        style: TextStyle(
                          fontSize: 16,
                          color: ref.watch(themeProvider).themeColor.descColor(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Tap + to create a task view",
                        style: TextStyle(
                          fontSize: 13,
                          color: ref.watch(themeProvider).themeColor.descColor(),
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadViews,
                  child: ReorderableListView.builder(
                    padding: const EdgeInsets.all(15),
                    itemCount: views.length,
                    onReorder: _onReorder,
                    itemBuilder: (context, index) {
                      final view = views[index];
                      return _buildViewCard(view, index);
                    },
                  ),
                ),
    );
  }

  Widget _buildViewCard(Map<String, dynamic> view, int index) {
    final name = view["name"] ?? "Unnamed";
    final filter = view["filter"] ?? "";
    final id = view["id"];

    return Container(
      key: ValueKey(id ?? index),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: ref.watch(themeProvider).themeColor.settingBordorColor(),
        borderRadius: BorderRadius.circular(10),
      ),
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: () => _showEditDialog(view, index),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          child: Row(
            children: [
              Icon(
                CupertinoIcons.collections,
                size: 20,
                color: ref.watch(themeProvider).primaryColor,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: ref.watch(themeProvider).themeColor.titleColor(),
                      ),
                    ),
                    if (filter.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          filter,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: ref.watch(themeProvider).themeColor.descColor(),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Icon(
                CupertinoIcons.right_chevron,
                size: 16,
                color: ref.watch(themeProvider).themeColor.descColor(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onReorder(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex--;
    final item = views.removeAt(oldIndex);
    views.insert(newIndex, item);
    setState(() {});
    // TODO: call move API
  }

  void _showAddDialog() {
    _showViewDialog(title: "New View", onSave: (name, filter) async {
      final response = await SingleAccountPageState.ofApi(context).addCronView({
        "name": name,
        if (filter.isNotEmpty) "filter": filter,
      });
      if (response.success) {
        _loadViews();
      } else {
        response.message.toast();
      }
    });
  }

  void _showEditDialog(Map<String, dynamic> view, int index) {
    _showViewDialog(
      title: "Edit View",
      initialName: view["name"] ?? "",
      initialFilter: view["filter"] ?? "",
      onSave: (name, filter) async {
        final response = await SingleAccountPageState.ofApi(context).updateCronView({
          "id": view["id"],
          "name": name,
          if (filter.isNotEmpty) "filter": filter,
        });
        if (response.success) {
          _loadViews();
        } else {
          response.message.toast();
        }
      },
      onDelete: () async {
        final response = await SingleAccountPageState.ofApi(context).deleteCronView([view["id"]]);
        if (response.success) {
          _loadViews();
        } else {
          response.message.toast();
        }
      },
    );
  }

  void _showViewDialog({
    required String title,
    String? initialName,
    String? initialFilter,
    required Function(String name, String filter) onSave,
    VoidCallback? onDelete,
  }) {
    final nameController = TextEditingController(text: initialName ?? "");
    final filterController = TextEditingController(text: initialFilter ?? "");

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
                controller: nameController,
                decoration: const InputDecoration(
                  hintText: "View name",
                  contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Material(
              color: Colors.transparent,
              child: TextField(
                controller: filterController,
                decoration: const InputDecoration(
                  hintText: "Filter expression (optional)",
                  contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
        actions: [
          if (onDelete != null)
            CupertinoDialogAction(
              isDestructiveAction: true,
              child: const Text("Delete"),
              onPressed: () {
                Navigator.of(context).pop();
                onDelete();
              },
            ),
          CupertinoDialogAction(
            child: const Text("Cancel", style: TextStyle(color: Color(0xff999999))),
            onPressed: () => Navigator.of(context).pop(),
          ),
          CupertinoDialogAction(
            child: Text("Save", style: TextStyle(color: ref.watch(themeProvider).primaryColor)),
            onPressed: () {
              if (nameController.text.trim().isEmpty) {
                "Please enter a name".toast();
                return;
              }
              Navigator.of(context).pop();
              onSave(nameController.text.trim(), filterController.text.trim());
            },
          ),
        ],
      ),
    );
  }
}
