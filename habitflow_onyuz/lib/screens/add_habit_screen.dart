
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';

class AddHabitScreen extends StatefulWidget {
  const AddHabitScreen({super.key});

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _targetValueController = TextEditingController();
  String _unit = "adet";

  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    final api = context.read<ApiService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Alışkanlık Ekle"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: "Başlık",
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? "Başlık zorunlu" : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: "Açıklama (opsiyonel)",
                ),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _targetValueController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Hedef Değer",
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? "Zorunlu" : null,
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: _unit,
                decoration: const InputDecoration(
                  labelText: "Birim",
                ),
                items: const [
                  DropdownMenuItem(value: "adet", child: Text("Adet")),
                  DropdownMenuItem(value: "dakika", child: Text("Dakika")),
                  DropdownMenuItem(value: "tekrar", child: Text("Tekrar")),
                ],
                onChanged: (value) {
                  setState(() {
                    _unit = value!;
                  });
                },
              ),
              const SizedBox(height: 24),

              _loading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: () async {
                        if (!_formKey.currentState!.validate()) return;

                        setState(() => _loading = true);

                        final success = await api.createHabit(
                          title: _titleController.text.trim(),
                          description: _descriptionController.text.trim().isEmpty
                              ? null
                              : _descriptionController.text.trim(),
                          targetValue: int.tryParse(_targetValueController.text) ?? 0,
                          unit: _unit,
                        );

                        setState(() => _loading = false);

                        if (success) {
                          Navigator.pop(context, true);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Bir hata oluştu")),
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
