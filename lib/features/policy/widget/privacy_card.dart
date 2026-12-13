
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:get/get.dart';

import '../../../core/utils/app_color.dart';
import '../../../core/widget/flutter_toast.dart';

import '../binding/privacy_binding.dart';
import '../controller/privacy_controller.dart';

class PrivacyCard extends StatefulWidget {
  final VoidCallback? onBackToDashboard;

  const PrivacyCard({
    super.key,
    this.onBackToDashboard,
  });

  @override
  State<PrivacyCard> createState() => _PrivacyCardState();
}

class _PrivacyCardState extends State<PrivacyCard> {
  late final PrivacyController _controller;

  final TextEditingController _scriptCtrl = TextEditingController();

  Worker? _privacyWorker;

  String _previewScript = '';

  @override
  void initState() {
    super.initState();

    if (!Get.isRegistered<PrivacyController>()) {
      PrivacyBinding().dependencies();
    }

    _controller = Get.find<PrivacyController>();

    _privacyWorker = ever(_controller.privacy, (value) {
      if (value != null && mounted) {
        _scriptCtrl.text = value.script;

        setState(() {
          _previewScript = value.script;
        });
      }
    });

    // Existing data already loaded
    if (_controller.privacy.value != null) {
      _scriptCtrl.text = _controller.privacy.value!.script;
      _previewScript = _controller.privacy.value!.script;
    }
  }

  @override
  void dispose() {
    _privacyWorker?.dispose();
    _scriptCtrl.dispose();
    super.dispose();
  }

  Future<void> _savePrivacy() async {
    if (_scriptCtrl.text.trim().isEmpty) {
      FlutterToast.error('Please enter privacy policy script');
      return;
    }

    final success = await _controller.savePrivacy(
      _scriptCtrl.text,
    );

    if (success && mounted) {
      setState(() {
        _previewScript = _scriptCtrl.text;
      });
    }
  }

  void _resetScript() {
    final savedScript = _controller.privacy.value?.script ?? '';

    _scriptCtrl.text = savedScript;

    setState(() {
      _previewScript = savedScript;
    });
  }

  MarkdownStyleSheet get _markdownStyle {
    const textStyle = TextStyle(
      fontSize: 15,
      fontFamily: 'Poppins',
      color: Colors.black87,
      height: 1.6,
    );

    const headingStyle = TextStyle(
      fontSize: 15,
      fontFamily: 'Poppins',
      fontWeight: FontWeight.bold,
      color: Colors.black,
      height: 1.6,
    );

    return MarkdownStyleSheet(
      p: textStyle,
      h1: headingStyle,
      h2: headingStyle,
      h3: headingStyle,
      h4: headingStyle,
      h5: headingStyle,
      h6: headingStyle,
      listBullet: textStyle,
      strong: const TextStyle(
        fontWeight: FontWeight.bold,
        color: Colors.black,
      ),
      em: const TextStyle(
        fontStyle: FontStyle.italic,
      ),
      blockquote: textStyle.copyWith(
        color: Colors.black54,
      ),
      code: const TextStyle(
        fontSize: 14,
        fontFamily: 'monospace',
        color: Colors.black87,
      ),
      horizontalRuleDecoration: const BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Colors.black12,
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppColor.deepPrimary,
          size: 20,
        ),
        const SizedBox(width: 9),
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColor.deepPrimary,
          ),
        ),
      ],
    );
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
                  onPressed: widget.onBackToDashboard ?? () {},
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 18,
                    color: AppColor.deepPrimary,
                  ),
                ),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'Privacy Policy Manager',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColor.deepPrimary,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            // MAIN CONTENT
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // LEFT SIDE - LIVE PREVIEW
                  Expanded(
                    flex: 5,
                    child: Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(
                          color: AppColor.border,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: _sectionTitle(
                              'App Preview',
                              Icons.visibility_outlined,
                            ),
                          ),

                          const Divider(height: 1),

                          Expanded(
                            child: Container(
                              width: double.infinity,
                              color: Colors.white,
                              child: _previewScript.trim().isEmpty
                                  ? const Center(
                                child: Text(
                                  'Your privacy policy preview will appear here.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.grey,
                                  ),
                                ),
                              )
                                  : SingleChildScrollView(
                                padding: const EdgeInsets.all(24),
                                child: MarkdownBody(
                                  data: _previewScript,
                                  styleSheet: _markdownStyle,
                                  selectable: true,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 18),

                  // RIGHT SIDE - SCRIPT EDITOR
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
                      child: Padding(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _sectionTitle(
                              'Privacy Policy Script',
                              Icons.description_outlined,
                            ),

                            const SizedBox(height: 10),

                            const Text(
                              'Paste your complete privacy policy below. '
                                  'Markdown formatting is supported.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                                height: 1.5,
                              ),
                            ),

                            const SizedBox(height: 18),

                            // SCRIPT FIELD
                            Expanded(
                              child: TextField(
                                controller: _scriptCtrl,
                                expands: true,
                                minLines: null,
                                maxLines: null,
                                keyboardType: TextInputType.multiline,
                                textAlignVertical: TextAlignVertical.top,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontFamily: 'monospace',
                                  height: 1.6,
                                  color: Colors.black87,
                                ),
                                decoration: InputDecoration(
                                  hintText:
                                  '# Privacy Policy\n\n'
                                      '**Last Updated:** December 13, 2026\n\n'
                                      '## 1. Information We Collect\n\n'
                                      'Write your complete policy here...',
                                  hintStyle: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                  filled: true,
                                  fillColor: const Color(0xFFF8F9FC),
                                  contentPadding: const EdgeInsets.all(16),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: AppColor.border,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: AppColor.border,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: AppColor.primary,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                                onChanged: (value) {
                                  setState(() {
                                    _previewScript = value;
                                  });
                                },
                              ),
                            ),

                            const SizedBox(height: 16),

                            // ACTION BUTTONS
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: _resetScript,
                                    icon: const Icon(
                                      Icons.refresh,
                                      size: 18,
                                    ),
                                    label: const Text('Reset'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor:
                                      AppColor.deepPrimary,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 16,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 12),

                                Expanded(
                                  flex: 2,
                                  child: ElevatedButton.icon(
                                    onPressed:
                                    _controller.isSubmitting.value
                                        ? null
                                        : _savePrivacy,
                                    icon: _controller.isSubmitting.value
                                        ? const SizedBox(
                                      height: 18,
                                      width: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                        : const Icon(
                                      Icons.save_rounded,
                                      size: 18,
                                    ),
                                    label: const Text('Save Script'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColor.primary,
                                      foregroundColor: AppColor.white,
                                      padding: const EdgeInsets.symmetric(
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
