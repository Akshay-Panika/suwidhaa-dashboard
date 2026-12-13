import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:get/get.dart';

import '../../../core/utils/app_color.dart';
import '../../../core/widget/flutter_toast.dart';
import '../binding/terms_binding.dart';
import '../controller/terms_controller.dart';

class TermsCard extends StatefulWidget {
  final VoidCallback? onBackToDashboard;

  const TermsCard({
    super.key,
    this.onBackToDashboard,
  });

  @override
  State<TermsCard> createState() => _TermsCardState();
}

class _TermsCardState extends State<TermsCard> {
  late final TermsController _controller;

  final TextEditingController _scriptController =
  TextEditingController();

  @override
  void initState() {
    super.initState();

    if (!Get.isRegistered<TermsController>()) {
      TermsBinding().dependencies();
    }

    _controller = Get.find<TermsController>();

    ever<String>(_controller.script, (value) {
      if (_scriptController.text != value) {
        _scriptController.text = value;
      }
    });

    if (_controller.script.value.isNotEmpty) {
      _scriptController.text = _controller.script.value;
    }
  }

  @override
  void dispose() {
    _scriptController.dispose();
    super.dispose();
  }

  Future<void> _saveScript() async {
    final value = _scriptController.text.trim();

    if (value.isEmpty) {
      FlutterToast.error('Please enter Terms & Conditions');
      return;
    }

    await _controller.updateScript(value);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (_controller.isLoading.value) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      }

      return Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER
            Row(
              children: [
                IconButton(
                  onPressed:
                  widget.onBackToDashboard ?? () {},
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 18,
                    color: AppColor.deepPrimary,
                  ),
                ),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'Terms & Conditions Manager',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColor.deepPrimary,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // MAIN CONTENT
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // LEFT SIDE - PREVIEW
                  Expanded(
                    flex: 4,
                    child: Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(
                          color: AppColor.border,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.all(20),
                            child: Text(
                              'App Preview',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                                fontSize: 16,
                              ),
                            ),
                          ),

                          const Divider(height: 1),

                          Expanded(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.all(24),
                              child: MarkdownBody(
                                data: _scriptController.text,
                                selectable: true,
                                styleSheet: MarkdownStyleSheet(
                                  p: const TextStyle(
                                    fontSize: 14,
                                    height: 1.7,
                                    color: Colors.black87,
                                  ),
                                  h1: const TextStyle(
                                    fontSize: 23,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                  h2: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                  h3: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                  strong: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                  a: const TextStyle(
                                    color: Colors.blue,
                                    decoration:
                                    TextDecoration.underline,
                                  ),
                                  listBullet: const TextStyle(
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  // RIGHT SIDE - SCRIPT EDITOR
                  Expanded(
                    flex: 3,
                    child: Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(
                          color: AppColor.border,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Terms & Conditions Script',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),

                            const SizedBox(height: 8),

                            const Text(
                              'Write or paste your complete '
                                  'Terms & Conditions below.',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey,
                              ),
                            ),

                            const SizedBox(height: 16),

                            Expanded(
                              child: TextField(
                                controller: _scriptController,
                                expands: true,
                                minLines: null,
                                maxLines: null,
                                textAlignVertical:
                                TextAlignVertical.top,
                                keyboardType:
                                TextInputType.multiline,
                                decoration: InputDecoration(
                                  hintText:
                                  '# Terms & Conditions\n\n'
                                      'Enter your complete terms here...',
                                  alignLabelWithHint: true,
                                  border: OutlineInputBorder(
                                    borderRadius:
                                    BorderRadius.circular(12),
                                  ),
                                  enabledBorder:
                                  OutlineInputBorder(
                                    borderRadius:
                                    BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: AppColor.border,
                                    ),
                                  ),
                                  focusedBorder:
                                  OutlineInputBorder(
                                    borderRadius:
                                    BorderRadius.circular(12),
                                    borderSide:
                                    const BorderSide(
                                      color: AppColor.primary,
                                      width: 1.5,
                                    ),
                                  ),
                                  contentPadding:
                                  const EdgeInsets.all(16),
                                ),
                                onChanged: (_) {
                                  setState(() {});
                                },
                              ),
                            ),

                            const SizedBox(height: 16),

                            // SAVE BUTTON
                            Obx(
                                  () => ElevatedButton.icon(
                                onPressed:
                                _controller.isSubmitting.value
                                    ? null
                                    : _saveScript,
                                icon: _controller
                                    .isSubmitting.value
                                    ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child:
                                  CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                                    : const Icon(
                                  Icons.save_rounded,
                                ),
                                label: Text(
                                  _controller.isSubmitting.value
                                      ? 'Saving...'
                                      : 'Save Terms & Conditions',
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                  AppColor.deepPrimary,
                                  foregroundColor: AppColor.white,
                                  padding:
                                  const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                    BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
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