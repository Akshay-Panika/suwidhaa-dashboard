import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/utils/app_color.dart';
import '../../../core/widget/flutter_toast.dart';
import '../binding/help_binding.dart';
import '../controller/help_controller.dart';
import '../model/help_model.dart';

class HelpCard extends StatefulWidget {
  final VoidCallback? onBackToDashboard;

  const HelpCard({super.key, this.onBackToDashboard});

  @override
  State<HelpCard> createState() => _HelpCardState();
}

class _HelpCardState extends State<HelpCard> {
  late final HelpController _controller;
  final ImagePicker _picker = ImagePicker();

  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _feedbackCtrl = TextEditingController();
  final TextEditingController _availabilityCtrl = TextEditingController();

  String _imageUrl = '';
  File? _pickedFile;
  Uint8List? _pickedBytes;
  String _pickedFileName = 'help_banner.png';

  int? _selectedId;

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<HelpController>()) {
      HelpBinding().dependencies();
    }
    _controller = Get.find<HelpController>();
    _resetForm();
    _controller.fetchHelps(showToastOnError: true);
  }

  void _resetForm() {
    setState(() {
      _selectedId = null;
      _emailCtrl.clear();
      _phoneCtrl.clear();
      _feedbackCtrl.text = 'Typically the support team send you any feedback in 2 hours';
      _availabilityCtrl.text = 'Talk with our customer support executive at any time';
      _imageUrl = '';
      _pickedFile = null;
      _pickedBytes = null;
      _pickedFileName = 'help_banner.png';
    });
  }

  void _selectItem(HelpModel item) {
    setState(() {
      _selectedId = item.id;
      _emailCtrl.text = item.email;
      _phoneCtrl.text = item.phoneNumber;
      _feedbackCtrl.text = item.feedbackTimeText;
      _availabilityCtrl.text = item.phoneAvailabilityText;
      _imageUrl = item.bannerImage;
      _pickedFile = null;
      _pickedBytes = null;
      _pickedFileName = 'help_banner.png';
    });
  }

  Future<void> _pickImage() async {
    final XFile? file = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (file == null) return;

    _pickedFileName = file.name.isNotEmpty ? file.name : 'help_banner.png';
    if (kIsWeb) {
      _pickedBytes = await file.readAsBytes();
      _pickedFile = null;
    } else {
      _pickedFile = File(file.path);
      _pickedBytes = null;
    }
    if (mounted) setState(() {});
  }

  Future<void> _saveItem() async {
    final email = _emailCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final feedback = _feedbackCtrl.text.trim();
    final availability = _availabilityCtrl.text.trim();

    if (email.isEmpty || !GetUtils.isEmail(email)) {
      FlutterToast.error('Please enter a valid email address.');
      return;
    }

    if (phone.isEmpty) {
      FlutterToast.error('Please enter a phone number.');
      return;
    }

    final hasNewImage = _pickedBytes != null || _pickedFile != null;

    if (_selectedId == null) {
      if (!hasNewImage) {
        FlutterToast.error('Please choose a banner image.');
        return;
      }
      final created = await _controller.createHelp(
        email: email,
        phoneNumber: phone,
        feedbackTimeText: feedback,
        phoneAvailabilityText: availability,
        imageFile: _pickedFile,
        imageBytes: _pickedBytes,
        fileName: _pickedFileName,
      );
      if (created != null && mounted) {
        setState(() => _selectedId = created.id);
      }
    } else {
      final updated = await _controller.updateHelp(
        id: _selectedId!,
        email: email,
        phoneNumber: phone,
        feedbackTimeText: feedback,
        phoneAvailabilityText: availability,
        imageFile: _pickedFile,
        imageBytes: _pickedBytes,
        fileName: _pickedFileName,
      );
      if (updated != null && mounted) {
        setState(() {
          _pickedFile = null;
          _pickedBytes = null;
        });
      }
    }
  }

  Future<void> _deleteItem() async {
    if (_selectedId == null) return;
    final deleted = await _controller.deleteHelp(_selectedId!);
    if (deleted && mounted) {
      _resetForm();
    }
  }

  Widget _buildImagePickerBox() {
    Widget preview;
    if (_pickedBytes != null) {
      preview = Image.memory(_pickedBytes!, fit: BoxFit.cover);
    } else if (_pickedFile != null && !kIsWeb) {
      preview = Image.file(_pickedFile!, fit: BoxFit.cover);
    } else if (_imageUrl.isNotEmpty) {
      preview = Image.network(_imageUrl, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(Icons.broken_image));
    } else {
      preview = const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_photo_alternate_rounded, color: AppColor.primary, size: 30),
          SizedBox(height: 6),
          Text('Choose Banner Image', style: TextStyle(fontSize: 12, color: AppColor.textSecondary)),
        ],
      );
    }

    return InkWell(
      onTap: _controller.isSubmitting.value ? null : _pickImage,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 120,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColor.bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColor.border),
        ),
        child: preview,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final allItems = _controller.helps;
      final hasData = allItems.isNotEmpty;

      // Auto select the only available data
      if (hasData && _selectedId == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _selectItem(allItems.first);
        });
      }

      final isSubmitting = _controller.isSubmitting.value;

      return Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: widget.onBackToDashboard ?? _resetForm,
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppColor.deepPrimary),
                ),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'Help & Support',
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
                  // Left Side: Phone Screen Design (Only if data exists)
                  if (!hasData) ...[
                    Expanded(
                      flex: 4,
                      child: Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(color: AppColor.border),
                        ),
                        child: Center(child: Text("No data here"),),
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                  if (hasData) ...[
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
                              // Banner Image
                              if (allItems.first.bannerImage.isNotEmpty)
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                    allItems.first.bannerImage,
                                    width: double.infinity,
                                    height: 200,
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        height: 200,
                                        width: double.infinity,
                                        color: AppColor.bg,
                                        child: const Center(
                                          child: Icon(Icons.image_not_supported, size: 50, color: AppColor.textSecondary),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              const SizedBox(height: 30),

                              // Email Section
                              const Text(
                                'Contact us through email',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColor.deepPrimary),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'You can send us email through',
                                style: TextStyle(fontSize: 14, color: AppColor.textSecondary),
                              ),
                              Text(
                                allItems.first.email,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColor.primary),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                allItems.first.feedbackTimeText,
                                style: const TextStyle(fontSize: 14, color: AppColor.textPrimary),
                              ),
                              const SizedBox(height: 30),

                              // Phone Section
                              const Text(
                                'Contact us through phone',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColor.deepPrimary),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Contact us through our customer care number',
                                style: TextStyle(fontSize: 14, color: AppColor.textSecondary),
                              ),
                              Text(
                                allItems.first.phoneNumber,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColor.deepPrimary),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                allItems.first.phoneAvailabilityText,
                                style: const TextStyle(fontSize: 14, color: AppColor.textPrimary),
                              ),
                              const SizedBox(height: 40),

                              // Action Buttons
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () {
                                        // Handle Email Launch
                                      },
                                      icon: const Icon(Icons.email_rounded, color: AppColor.primary),
                                      label: const Text('Email', style: TextStyle(color: AppColor.primary, fontWeight: FontWeight.bold)),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColor.primary.withValues(alpha: 0.15),
                                        elevation: 0,
                                        padding: const EdgeInsets.symmetric(vertical: 16),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () {
                                        // Handle Call Launch
                                      },
                                      icon: const Icon(Icons.call_rounded, color: AppColor.primary),
                                      label: const Text('Call', style: TextStyle(color: AppColor.primary, fontWeight: FontWeight.bold)),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColor.primary.withValues(alpha: 0.15),
                                        elevation: 0,
                                        padding: const EdgeInsets.symmetric(vertical: 16),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],

                  // Right Side: Form (Create or Edit)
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
                            Text(
                              _selectedId == null ? 'Create Help Info' : 'Edit Help Info',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 20),
                            _buildImagePickerBox(),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Support Email',
                                border: OutlineInputBorder(),
                                hintText: 'example@domain.com',
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _phoneCtrl,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'Phone Number',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _feedbackCtrl,
                              maxLines: 2,
                              decoration: const InputDecoration(
                                labelText: 'Feedback Time Text',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _availabilityCtrl,
                              maxLines: 2,
                              decoration: const InputDecoration(
                                labelText: 'Phone Availability Text',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton(
                              onPressed: isSubmitting ? null : _saveItem,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColor.primary,
                                foregroundColor: AppColor.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              child: isSubmitting
                                  ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(color: AppColor.white, strokeWidth: 2),
                              )
                                  : Text(
                                _selectedId == null ? 'Create' : 'Update Changes',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                              ),
                            ),
                            if (_selectedId != null) ...[
                              const SizedBox(height: 12),
                              OutlinedButton(
                                onPressed: isSubmitting ? null : _deleteItem,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColor.red,
                                  side: const BorderSide(color: AppColor.red),
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                child: const Text('Delete', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                              ),
                            ],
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