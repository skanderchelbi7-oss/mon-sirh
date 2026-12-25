import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../models/employe.dart';
import '../services/pdf_service.dart';
import '../utils/format.dart';
import '../widgets/responsive.dart';
import '../widgets/ui.dart';

class _Doc {
  final String titre;
  final String sousTitre;
  final String fichier;
  final Future<Uint8List> Function() generer;
  const _Doc(this.titre, this.sousTitre, this.fichier, this.generer);
}

class DocumentsScreen extends StatelessWidget {
  final Employe employe;
  const DocumentsScreen({super.key, required this.employe});

  List<_Doc> _documents() {
    // Les 3 derniers bulletins (mois précédents)
    final auj = DateTime.now();
    final docs = <_Doc>[];
    for (var i = 1; i <= 3; i++) {
      final d = DateTime(auj.year, auj.month - i, 1);
      docs.add(_Doc(
        'Fiche de paie · ${moisLongs[d.month - 1]} ${d.year}',
        'Bulletin simulé',
        'fiche_paie_${d.year}_${d.month.toString().padLeft(2, '0')}.pdf',
        () => PdfService.fichePaie(employe, d.month, d.year),
      ));
    }
    docs.add(_Doc(
      'Attestation de travail',
      'Signée par la Direction RH',
      'attestation_travail.pdf',
      () => PdfService.attestation(employe),
    ));
    return docs;
  }

  Future<void> _action(
      BuildContext context, _Doc doc, String action) async {
    try {
      final bytes = await doc.generer();
      if (action == 'apercu') {
        await Printing.layoutPdf(onLayout: (_) async => bytes, name: doc.fichier);
      } else {
        // Télécharge sur le web, ouvre la feuille de partage sur mobile
        await Printing.sharePdf(bytes: bytes, filename: doc.fichier);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Impossible de générer le PDF : $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final docs = _documents();
    return Scaffold(
      appBar: AppBar(title: const Text('Mes documents')),
      body: Centre(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(employe.nom,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800)),
            const Text('Documents générés à la demande (simulation)',
                style: TextStyle(color: kMuted, fontSize: 13)),
            const SizedBox(height: 16),
            for (final d in docs)
              carte(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.picture_as_pdf,
                            color: Color(0xFFD93A3A)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(d.titre,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                              Text(d.sousTitre,
                                  style: const TextStyle(
                                      fontSize: 12, color: kMuted)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        TextButton.icon(
                          icon: const Icon(Icons.visibility_outlined, size: 18),
                          label: const Text('Aperçu'),
                          onPressed: () => _action(context, d, 'apercu'),
                        ),
                        TextButton.icon(
                          icon: const Icon(Icons.download_outlined, size: 18),
                          label: const Text('Télécharger'),
                          onPressed: () => _action(context, d, 'telecharger'),
                        ),
                        TextButton.icon(
                          icon: const Icon(Icons.share_outlined, size: 18),
                          label: const Text('Partager'),
                          onPressed: () => _action(context, d, 'partager'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
