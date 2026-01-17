import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/api_service.dart';

class CreateHabitScreen extends StatefulWidget {
  const CreateHabitScreen({super.key});

  @override
  State<CreateHabitScreen> createState() => _CreateHabitScreenState();
}

class _CreateHabitScreenState extends State<CreateHabitScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _targetValueController = TextEditingController();

  /// Varsayılan birim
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
        padding: const EdgeInsets.all(16),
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

              ///  Yeni eklenen birimler burada
              DropdownButtonFormField<String>(
                value: _unit,
                decoration: const InputDecoration(
                  labelText: "Birim",
                ),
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
                onChanged: (v) => setState(() => _unit = v!),
              ),

              const SizedBox(height: 24),

              _loading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      child: const Text("Kaydet"),
                      onPressed: () async {
                        if (!_formKey.currentState!.validate()) return;

                        setState(() => _loading = true);

                        final success = await api.createHabit(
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
                              content: Text("Bir hata oluştu."),
                            ),
                          );
                        }
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

