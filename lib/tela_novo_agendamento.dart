import 'package:flutter/material.dart';
import 'package:flutter_application_1/config/app_config.dart';

import 'package:http/http.dart' as http;

import 'dart:convert';

class TelaNovoAgendamento extends StatefulWidget {
  const TelaNovoAgendamento({super.key, required this.cpf});

  final String cpf;

  @override
  State<TelaNovoAgendamento> createState() => _TelaNovoAgendamentoState();
}

class _TelaNovoAgendamentoState extends State<TelaNovoAgendamento> {
  String? servicoSelecionado;
  String? petSelecionado;
  final petController = TextEditingController();
  final dataController = TextEditingController();
  final horaController = TextEditingController();
  List<dynamic> listaServicos = [];
  List<dynamic> listaPets = [];
  bool salvando = false;
  final String baseUrl = AppConfig.baseUrl;

  String? _normalizarId(dynamic valor) {
    if (valor == null) return null;
    final id = valor.toString().trim();
    return id.isEmpty || id.toLowerCase() == 'null' ? null : id;
  }

  String? _idServico(dynamic servico) {
    if (servico is! Map) return null;
    return _normalizarId(
      servico['codigo'] ?? servico['codigo_servico'] ?? servico['id'],
    );
  }

  String? _idPet(dynamic pet) {
    if (pet is! Map) return null;
    return _normalizarId(pet['id'] ?? pet['codigo_pet'] ?? pet['codigoPet']);
  }

  List<DropdownMenuItem<String>> get _opcoesServicos {
    final idsIncluidos = <String>{};
    return listaServicos
        .whereType<Map>()
        .map((servico) {
          final id = _idServico(servico);
          if (id == null || !idsIncluidos.add(id)) return null;
          return DropdownMenuItem<String>(
            value: id,
            child: Text(servico['nome']?.toString() ?? 'Serviço'),
          );
        })
        .whereType<DropdownMenuItem<String>>()
        .toList();
  }

  List<DropdownMenuItem<String>> get _opcoesPets {
    final idsIncluidos = <String>{};
    return listaPets
        .whereType<Map>()
        .map((pet) {
          final id = _idPet(pet);
          if (id == null || !idsIncluidos.add(id)) return null;
          return DropdownMenuItem<String>(
            value: id,
            child: Text(pet['nome']?.toString() ?? 'Pet'),
          );
        })
        .whereType<DropdownMenuItem<String>>()
        .toList();
  }

  @override
  void initState() {
    super.initState();
    listarServicos();
    listarPets();
  }

  Future<void> listarServicos() async {
    try {
      final resposta = await http.get(Uri.parse('$baseUrl/api/servicos'));
      if (resposta.statusCode == 200) {
        final dados = jsonDecode(resposta.body);

        if (!mounted) return;

        setState(() {
          listaServicos = dados['servicos'] ?? [];
        });
      }
    } catch (e) {
      print("Erro ao carregar serviços: $e");
    }
  }

  Future<bool> salvarAgendamento() async {
    if (servicoSelecionado == null ||
        petSelecionado == null ||
        dataController.text.isEmpty ||
        horaController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Preencha todos os campos")));
      return false;
    }

    final idPet = int.tryParse(petSelecionado!);
    final idServico = int.tryParse(servicoSelecionado!);
    if (idPet == null || idServico == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Pet ou serviço inválido")));
      return false;
    }

    try {
      final resposta = await http.post(
        Uri.parse('$baseUrl/api/agendamentos'),
        headers: {"Content-Type": "application/json; charset=utf-8"},
        body: jsonEncode({
          "cpf": widget.cpf,
          "codigo_pet": idPet,
          "codigo_servico": idServico,
          "data_agendamento": dataController.text,
          "hora_agendamento": horaController.text,
        }),
      );

      return resposta.statusCode == 200 || resposta.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  Future<void> selecionarData() async {
    DateTime? dataEscolhida = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (dataEscolhida != null) {
      setState(() {
        dataController.text =
            "${dataEscolhida.year}-${dataEscolhida.month.toString().padLeft(2, '0')}-${dataEscolhida.day.toString().padLeft(2, '0')}";
      });
    }
  }

  Future<void> selecionarHora() async {
    TimeOfDay? horaEscolhida = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (horaEscolhida != null) {
      setState(() {
        horaController.text =
            "${horaEscolhida.hour.toString().padLeft(2, '0')}:${horaEscolhida.minute.toString().padLeft(2, '0')}";
      });
    }
  }

  Future<void> listarPets() async {
    try {
      final resposta = await http.get(
        Uri.parse('${baseUrl}/tutor/${widget.cpf}/pets'),
      );
      if (resposta.statusCode == 200) {
        final dados = jsonDecode(resposta.body);

        if (!mounted) return;

        setState(() {
          listaPets = dados['pets'] ?? [];
        });
      }
    } catch (e) {
      print("Erro ao carregar pets: $e");
    }
  }

  InputDecoration _decoracaoCampo({
    required String label,
    required IconData icone,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icone, color: const Color.fromARGB(255, 26, 58, 27)),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color.fromARGB(255, 26, 58, 27),
          width: 2,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 249, 243, 243),
        title: const Text(
          "Novo Agendamento",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(34),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 238, 245, 238),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.calendar_month,
                      color: Color.fromARGB(255, 26, 58, 27),
                      size: 32,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "Escolha o pet, o serviço, a data e o horário para realizar o agendamento.",
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      DropdownButtonFormField<String>(
                        value: servicoSelecionado,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          labelText: "Serviço",
                          prefixIcon: const Icon(Icons.medical_services),
                        ),
                        items: _opcoesServicos,
                        onChanged: (value) {
                          setState(() {
                            servicoSelecionado = value;
                          });
                        },
                      ),

                      const SizedBox(height: 16),

                      DropdownButtonFormField<String>(
                        value: petSelecionado,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          labelText: "Pet",
                          prefixIcon: const Icon(Icons.pets),
                        ),
                        items: _opcoesPets,
                        onChanged: (value) {
                          setState(() {
                            petSelecionado = value;
                          });
                        },
                      ),

                      const SizedBox(height: 16),

                      TextField(
                        controller: dataController,
                        readOnly: true,
                        onTap: selecionarData,
                        decoration: InputDecoration(
                          labelText: "Data",
                          prefixIcon: const Icon(Icons.calendar_today),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      TextField(
                        controller: horaController,
                        readOnly: true,
                        onTap: selecionarHora,
                        decoration: InputDecoration(
                          labelText: "Horário",
                          prefixIcon: const Icon(Icons.access_time),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 160,
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 26, 58, 27),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: salvando
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.check_circle),
                      label: Text(salvando ? "Salvando..." : "Agendar"),
                      onPressed: salvando
                          ? null
                          : () async {
                              setState(() {
                                salvando = true;
                              });

                              final sucesso = await salvarAgendamento();

                              if (!mounted) return;

                              setState(() {
                                salvando = false;
                              });

                              if (sucesso) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Agendamento criado com sucesso!",
                                    ),
                                  ),
                                );

                                Navigator.pop(context, true);
                              }
                            },
                    ),
                  ),

                  const SizedBox(width: 12),

                  SizedBox(
                    width: 120,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade300,
                        foregroundColor: Colors.black87,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text("Cancelar"),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
