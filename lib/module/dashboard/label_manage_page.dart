import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qinglong_app/base/ql_app_bar.dart';
import 'package:qinglong_app/base/single_account_page.dart';
import 'package:qinglong_app/base/theme.dart';
import 'package:qinglong_app/base/http/http.dart';
import 'package:qinglong_app/utils/extension.dart';

class LabelManagePage extends ConsumerStatefulWidget {
  final String type; // "cron" or "env"
  final List<String> selectedIds;

  const LabelManagePage({
    Key? key,
    required this.type,
    required this.selectedIds,
  }) : super(key: key);

  @override
  ConsumerState<LabelManagePage> createState() => _LabelManagePageState();
}

class _LabelManagePageState extends ConsumerState<LabelManagePage> {
  final TextEditingController _labelController = TextEditingController();
  List<String> labels = [];

  @override
  void initState() {
    super.initState();
  }

  void _addLabel() {
    final label = _labelController.text.trim();
    if (label.isEmpty) return;
    if (labels.contains(label)) {
      "Label already exists".toast();
      return;
    }
    setState(() {
      labels.add(label);
      _labelController.clear();
    });
  }

  void _removeLabel(int index) {
    setState(() {
      labels.removeAt(index);
    });
  }

  Future<void> _submit() async {
    if (labels.isEmpty) {
      "Please add at least one label".toast();
      return;
    }

    if (widget.selectedIds.isEmpty) {
      "No items selected".toast();
      return;
    }

    final api = SingleAccountPageState.ofApi(context);
    HttpResponse response;

    if (widget.type == "cron") {
      response = await api.addCronLabels(widget.selectedIds, labels);
    } else {
      response = await api.addEnvLabels(widget.selectedIds, labels);
    }

    if (response.success) {
      "Labels added successfully".toast();
      Navigator.of(context).pop(true);
    } else {
      response.message.toast();
    }
  }

  Future<void> _removeLabels() async {
    if (labels.isEmpty) {
      "Please add labels to remove".toast();
      return;
    }

    if (widget.selectedIds.isEmpty) {
      "No items selected".toast();
      return;
    }

    final api = SingleAccountPageState.ofApi(context);
    HttpResponse response;

    if (widget.type == "cron") {
      response = await api.removeCronLabels(widget.selectedIds, labels);
    } else {
      response = await api.removeEnvLabels(widget.selectedIds, labels);
    }

    if (response.success) {
      "Labels removed successfully".toast();
      Navigator.of(context).pop(true);
    } else {
      response.message.toast();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ref.watch(themeProvider).themeColor.bg2Color(),
      appBar: QlAppBar(
        canBack: true,
        title: "Manage Labels",
        actions: [
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: _submit,
            child: Text(
              "Add",
              style: TextStyle(
                color: ref.watch(themeProvider).primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(15),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: ref.watch(themeProvider).themeColor.settingBordorColor(),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Selected: ${widget.selectedIds.length} item(s)",
                  style: TextStyle(
                    fontSize: 13,
                    color: ref.watch(themeProvider).themeColor.descColor(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _labelController,
                        decoration: InputDecoration(
                          hintText: "Enter label name",
                          hintStyle: TextStyle(
                            color: ref.watch(themeProvider).themeColor.descColor(),
                          ),
                          contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: ref.watch(themeProvider).themeColor.descColor(),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: ref.watch(themeProvider).themeColor.descColor().withOpacity(0.3),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: ref.watch(themeProvider).primaryColor,
                            ),
                          ),
                          isDense: true,
                        ),
                        onSubmitted: (_) => _addLabel(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    CupertinoButton(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      color: ref.watch(themeProvider).primaryColor,
                      onPressed: _addLabel,
                      child: const Text("Add", style: TextStyle(fontSize: 14)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (labels.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Labels to add/remove:",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: ref.watch(themeProvider).themeColor.titleColor(),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: labels.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          CupertinoIcons.tag,
                          size: 48,
                          color: ref.watch(themeProvider).themeColor.descColor(),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "No labels added yet",
                          style: TextStyle(
                            fontSize: 15,
                            color: ref.watch(themeProvider).themeColor.descColor(),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Type a label name and tap Add",
                          style: TextStyle(
                            fontSize: 13,
                            color: ref.watch(themeProvider).themeColor.descColor(),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    itemCount: labels.length,
                    itemBuilder: (context, index) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: ref.watch(themeProvider).themeColor.settingBordorColor(),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ListTile(
                          leading: Icon(
                            CupertinoIcons.tag_fill,
                            color: ref.watch(themeProvider).primaryColor,
                            size: 20,
                          ),
                          title: Text(
                            labels[index],
                            style: TextStyle(
                              fontSize: 15,
                              color: ref.watch(themeProvider).themeColor.titleColor(),
                            ),
                          ),
                          trailing: CupertinoButton(
                            padding: EdgeInsets.zero,
                            onPressed: () => _removeLabel(index),
                            child: const Icon(
                              CupertinoIcons.minus_circle,
                              color: Color(0xffFB5858),
                              size: 22,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (labels.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(15),
              child: Row(
                children: [
                  Expanded(
                    child: CupertinoButton(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      color: ref.watch(themeProvider).primaryColor,
                      onPressed: _submit,
                      child: const Text(
                        "Add Labels",
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CupertinoButton(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      color: const Color(0xffFB5858),
                      onPressed: _removeLabels,
                      child: const Text(
                        "Remove Labels",
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }
}
