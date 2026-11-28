import 'package:flutter/material.dart';
import 'package:flutter_application_1/config/app_config.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

Future<void> enviarAvaliacao(BuildContext context, int servicoId, int nota) async {
 
  final url = Uri.parse('${AppConfig.baseUrl}/api/avaliacoes');

  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'servico_id': servicoId,
        'nota': nota, // 1 (Ruim), 2 (Bom), 3 (Excelente)
      }),
    );

    // Garante que o widget/diálogo ainda está ativo na tela antes de interagir com o contexto
    if (!context.mounted) return;

    if (response.statusCode == 200 || response.statusCode == 201) {
      Navigator.of(context).pop(); // Fecha o pop-up de avaliação
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Obrigado pela sua avaliação!')),
      );
    } else {
      // RF06: mensagem de erro COM opcao de nova tentativa
      _mostrarErroComRetry(
        context,
        'Erro ao enviar (${response.statusCode}).',
        () => enviarAvaliacao(context, servicoId, nota),
      );
    }
  } catch (e) {
    if (!context.mounted) return;
    // RNF04: falha de conexao tratada sem fechar o app
    _mostrarErroComRetry(
      context,
      'Erro de conexão. Verifique sua internet.',
      () => enviarAvaliacao(context, servicoId, nota),
    );
  }
}

/// Mostra a mensagem de erro com o botao "Tentar novamente" (RF06).
void _mostrarErroComRetry(
    BuildContext context, String mensagem, VoidCallback aoTentar) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(mensagem),
      duration: const Duration(seconds: 6),
      action: SnackBarAction(
        label: 'Tentar novamente',
        onPressed: aoTentar,
      ),
    ),
  );
}

void mostrarPopupAvaliacao(BuildContext context, int servicoId) {
  showDialog(
    context: context,
    barrierDismissible: false, // Impede fechar clicando fora sem avaliar
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: const Text('Como você avalia nosso atendimento?'),
        content: const Text('O seu atendimento foi concluído. Por favor, avalie a sua experiência:'),
        actions: [
          TextButton(
            onPressed: () => enviarAvaliacao(dialogContext, servicoId, 1),
            child: const Text('Ruim', style: TextStyle(color: Colors.red)),
          ),
          TextButton(
            onPressed: () => enviarAvaliacao(dialogContext, servicoId, 2),
            child: const Text('Bom', style: TextStyle(color: Colors.orange)),
          ),
          ElevatedButton(
            onPressed: () => enviarAvaliacao(dialogContext, servicoId, 3),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Excelente', style: TextStyle(color: Colors.white)),
          ),
        ],
      );
    },
  );
}
