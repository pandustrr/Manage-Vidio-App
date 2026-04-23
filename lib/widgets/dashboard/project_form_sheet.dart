import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/tailwind_colors.dart';
import '../../core/theme/tailwind_styles.dart';
import '../../models/video_project.dart';
import '../../providers/video_provider.dart';
import '../../providers/auth_provider.dart';

class ProjectFormSheet extends StatefulWidget {
  final VideoProject? project;

  const ProjectFormSheet({super.key, this.project});

  @override
  State<ProjectFormSheet> createState() => _ProjectFormSheetState();
}

class _ProjectFormSheetState extends State<ProjectFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _quantityController;
  late TextEditingController _rateController;
  late TextEditingController _scriptDateController;
  late TextEditingController _videoDateController;
  late TextEditingController _videoTimeController;
  
  String _scriptDay = "Kamis";
  String _videoDay = "Ahad";

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.project?.title ?? "");
    _quantityController = TextEditingController(text: widget.project?.quantity.toString() ?? "");
    _rateController = TextEditingController(text: widget.project?.rate.toString() ?? "3000");
    _scriptDateController = TextEditingController(text: widget.project?.scriptSentDate ?? DateFormat('dd/MM').format(DateTime.now()));
    _videoDateController = TextEditingController(text: widget.project?.videoDoneDate ?? "");
    _videoTimeController = TextEditingController(text: widget.project?.videoDoneTime ?? "");
    
    if (widget.project != null) {
      _scriptDay = widget.project!.scriptSentDay;
      _videoDay = widget.project!.videoDoneDay;
    }
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<VideoProvider>(context, listen: false);
      final auth = Provider.of<AuthProvider>(context, listen: false);
      
      final newProject = VideoProject(
        id: widget.project?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        ownerId: widget.project?.ownerId ?? auth.currentUser!.username,
        title: _titleController.text,
        quantity: int.parse(_quantityController.text),
        rate: int.parse(_rateController.text),
        scriptSentDay: _scriptDay,
        scriptSentDate: _scriptDateController.text,
        videoDoneDay: _videoDay,
        videoDoneDate: _videoDateController.text,
        videoDoneTime: _videoTimeController.text,
      );

      if (widget.project == null) {
        provider.addProject(newProject);
      } else {
        provider.updateProject(widget.project!.id, newProject);
      }

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 20,
        left: 20,
        right: 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.project == null ? "Tambah Proyek Baru" : "Edit Proyek",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: TColors.slate900,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const HeroIcon(HeroIcons.xMark, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildField("Judul Video", _titleController, HeroIcons.pencilSquare, "Masukkan judul video"),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildField("Menit", _quantityController, HeroIcons.clock, "0", isNumber: true)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildField("Tarif", _rateController, HeroIcons.banknotes, "3000", isNumber: true)),
                ],
              ),
              const SizedBox(height: 16),
              const Text("Informasi Script", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: TColors.slate600)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _buildDropdown("Hari Script", _scriptDay, (val) => setState(() => _scriptDay = val!))),
                  const SizedBox(width: 16),
                  Expanded(child: _buildField("Tgl Script", _scriptDateController, HeroIcons.calendar, "dd/MM")),
                ],
              ),
              const SizedBox(height: 16),
              const Text("Informasi Video Selesai", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: TColors.slate600)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _buildDropdown("Hari Selesai", _videoDay, (val) => setState(() => _videoDay = val!))),
                  const SizedBox(width: 16),
                  Expanded(child: _buildField("Tgl Selesai", _videoDateController, HeroIcons.calendar, "dd/MM")),
                ],
              ),
              const SizedBox(height: 12),
              _buildField("Waktu Selesai", _videoTimeController, HeroIcons.clock, "HH.mm"),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: TColors.blue600,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: TStyles.roundedLg),
                    elevation: 0,
                  ),
                  child: Text(widget.project == null ? "Simpan Proyek" : "Perbarui Proyek"),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, HeroIcons icon, String hint, {bool isNumber = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: TColors.slate500)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Padding(
              padding: const EdgeInsets.all(10),
              child: HeroIcon(icon, size: 18, color: TColors.slate400),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            filled: true,
            fillColor: TColors.slate50,
            border: OutlineInputBorder(borderRadius: TStyles.roundedMd, borderSide: const BorderSide(color: TColors.slate200)),
            enabledBorder: OutlineInputBorder(borderRadius: TStyles.roundedMd, borderSide: const BorderSide(color: TColors.slate200)),
          ),
          validator: (val) => val == null || val.isEmpty ? "Harus diisi" : null,
        ),
      ],
    );
  }

  Widget _buildDropdown(String label, String value, Function(String?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: TColors.slate500)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: TColors.slate50,
            borderRadius: TStyles.roundedMd,
            border: Border.all(color: TColors.slate200),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: value,
              items: ["Senin", "Selasa", "Rabu", "Kamis", "Jumat", "Sabtu", "Minggu", "Ahad"]
                  .map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 14))))
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
