import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/utils/app_color.dart';
import '../../../core/widget/flutter_toast.dart';
import '../binding/privacy_binding.dart';
import '../controller/privacy_controller.dart';
import '../model/privacy_model.dart';

class PrivacyCard extends StatefulWidget {
  final VoidCallback? onBackToDashboard;

  const PrivacyCard({super.key, this.onBackToDashboard});

  @override
  State<PrivacyCard> createState() => _PrivacyCardState();
}

class _PrivacyCardState extends State<PrivacyCard> {
  late final PrivacyController _controller;

  // Header Form
  final TextEditingController _headerTitleCtrl = TextEditingController();
  final TextEditingController _headerSubtitleCtrl = TextEditingController();

  // Policy Form
  final TextEditingController _indexCtrl = TextEditingController();
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();

  int? _editingPolicyId;

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<PrivacyController>()) {
      PrivacyBinding().dependencies();
    }
    _controller = Get.find<PrivacyController>();

    // Fill header form when data loads
    ever(_controller.header, (val) {
      if (val != null) {
        _headerTitleCtrl.text = val.title;
        _headerSubtitleCtrl.text = val.subtitle;
      }
    });
  }

  @override
  void dispose() {
    _headerTitleCtrl.dispose();
    _headerSubtitleCtrl.dispose();
    _indexCtrl.dispose();
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _resetPolicyForm() {
    setState(() {
      _editingPolicyId = null;
      _indexCtrl.clear();
      _titleCtrl.clear();
      _descCtrl.clear();
    });
  }

  void _editPolicy(PrivacyPolicyItem item) {
    setState(() {
      _editingPolicyId = item.id;
      _indexCtrl.text = item.index.toString();
      _titleCtrl.text = item.title;
      _descCtrl.text = item.description;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (_controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      return Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: widget.onBackToDashboard ?? () {},
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppColor.deepPrimary),
                ),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'Privacy Policy Manager',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColor.deepPrimary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ================= LEFT SIDE: APP PREVIEW =================
                  Expanded(
                    flex: 4,
                    child: Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(color: AppColor.border),
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("App Preview", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                            const SizedBox(height: 16),

                            // Top Blue Header Card
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF4A6CF7), Color(0xFF6A8BFF)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.privacy_tip_rounded, color: Colors.white, size: 30),
                                  const SizedBox(height: 14),
                                  Text(
                                    _controller.header.value?.title ?? 'Your Privacy Matters',
                                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _controller.header.value?.subtitle ?? 'We respect your privacy...',
                                    style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Policy List Preview
                            ..._controller.policies.map((item) => Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColor.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${item.index}. ${item.title}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                  const SizedBox(height: 6),
                                  Text(item.description, style: const TextStyle(fontSize: 13, color: AppColor.textSecondary)),
                                ],
                              ),
                            )),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),

                  // ================= RIGHT SIDE: FORMS =================
                  Expanded(
                    flex: 3,
                    child: Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(color: AppColor.border),
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // HEADER FORM
                            const Text('Top Card (Header)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _headerTitleCtrl,
                              decoration: const InputDecoration(labelText: 'Header Title', border: OutlineInputBorder()),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _headerSubtitleCtrl,
                              maxLines: 2,
                              decoration: const InputDecoration(labelText: 'Header Subtitle', border: OutlineInputBorder()),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: _controller.isSubmitting.value
                                  ? null
                                  : () {
                                if (_headerTitleCtrl.text.isEmpty) return FlutterToast.error('Title required');
                                _controller.updateHeader(_headerTitleCtrl.text, _headerSubtitleCtrl.text);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColor.deepPrimary,
                                foregroundColor: AppColor.white,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              child: const Text('Update Header'),
                            ),

                            const Divider(height: 40, thickness: 1),

                            // POLICY FORM
                            Text(
                              _editingPolicyId == null ? 'Add New Policy' : 'Edit Policy',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _indexCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Index (1, 2, 3...)', border: OutlineInputBorder()),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _titleCtrl,
                              decoration: const InputDecoration(labelText: 'Policy Title', border: OutlineInputBorder()),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _descCtrl,
                              maxLines: 3,
                              decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                if (_editingPolicyId != null) ...[
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: _resetPolicyForm,
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: AppColor.textPrimary,
                                        padding: const EdgeInsets.symmetric(vertical: 16),
                                      ),
                                      child: const Text('Cancel'),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                ],
                                Expanded(
                                  flex: 2,
                                  child: ElevatedButton(
                                    onPressed: _controller.isSubmitting.value
                                        ? null
                                        : () {
                                      if (_indexCtrl.text.isEmpty || _titleCtrl.text.isEmpty) {
                                        return FlutterToast.error('Index and Title required');
                                      }
                                      _controller.savePolicy(
                                        id: _editingPolicyId,
                                        index: int.tryParse(_indexCtrl.text) ?? 1,
                                        title: _titleCtrl.text,
                                        description: _descCtrl.text,
                                      ).then((_) => _resetPolicyForm());
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColor.primary,
                                      foregroundColor: AppColor.white,
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                    ),
                                    child: Text(_editingPolicyId == null ? 'Save Policy' : 'Update Policy'),
                                  ),
                                ),
                              ],
                            ),

                            const Divider(height: 40, thickness: 1),

                            // EXISTING POLICIES LIST
                            const Text('Existing Policies', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 10),
                            ..._controller.policies.map((item) => ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text('${item.index}. ${item.title}', maxLines: 1, overflow: TextOverflow.ellipsis),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.blue),
                                    onPressed: () => _editPolicy(item),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _controller.deletePolicy(item.id),
                                  ),
                                ],
                              ),
                            )),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}