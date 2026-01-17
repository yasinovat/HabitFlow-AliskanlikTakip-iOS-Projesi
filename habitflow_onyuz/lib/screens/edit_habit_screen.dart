
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/api_service.dart';
import '../models/habit.dart';

class EditHabitScreen extends StatefulWidget {
  final Habit habit;

  const EditHabitScreen({super.key, required this.habit});

  @override
  State<EditHabitScreen> createState() => _EditHabitScreenState();
}

class _EditHabitScreenState extends State<EditHabitScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _targetValueController;
  late String _unit;

  bool _loading = false;

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(text: widget.habit.title);
    _descriptionController =
        TextEditingController(text: widget.habit.description ?? "");
    _targetValueController =
        TextEditingController(text: widget.habit.targetValue.toString());
    _unit = widget.habit.unit;
  }

  @override
  Widget build(BuildContext context) {
    final api = context.read<ApiService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Alışkanlığı Düzenle"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: "Başlık"),
                validator: (value) =>
                    value == null || value.isEmpty ? "Başlık zorunlu" : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _descriptionController,
                decoration:
                    const InputDecoration(labelText: "Açıklama (opsiyonel)"),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _targetValueController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Hedef Değer"),
                validator: (value) =>
                    value == null || value.isEmpty ? "Zorunlu" : null,
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: _unit,
                decoration: const InputDecoration(labelText: "Birim"),
                items: const [
                  DropdownMenuItem(value: "adet", child: Text("Adet")),
                  DropdownMenuItem(value: "dakika", child: Text("Dakika")),
                  DropdownMenuItem(value: "saat", child: Text("Saat")),
                  DropdownMenuItem(value: "tekrar", child: Text("Tekrar")),
                  DropdownMenuItem(value: "adım", child: Text("Adım")),
                  DropdownMenuItem(value: "sayfa", child: Text("Sayfa")),
                  DropdownMenuItem(value: "kg", child: Text("Kilogram")),
                  DropdownMenuItem(value: "kalori", child: Text("Kalori")),
                  DropdownMenuItem(value: "metre", child: Text("Metre")),
                  DropdownMenuItem(value: "litre", child: Text("Litre")),
                ],
                onChanged: (value) => setState(() => _unit = value!),
              ),
              const SizedBox(height: 24),

              _loading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: () async {
                        if (!_formKey.currentState!.validate()) return;

                        setState(() => _loading = true);

                        final success = await api.updateHabit(
                          id: widget.habit.id,
                          title: _titleController.text,
                          description: _descriptionController.text,
                          targetValue:
                              int.tryParse(_targetValueController.text) ?? 0,
                          unit: _unit,
                        );

                        setState(() => _loading = false);

                        if (success) {
                          Navigator.pop(context, true);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content:
                                  Text("Güncelleme sırasında hata oluştu"),
                            ),
                          );
                        }
                      },
                      child: const Text("Kaydet"),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

