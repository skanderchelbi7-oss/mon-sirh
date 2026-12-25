import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/employe.dart';
import '../utils/format.dart';

/// Génération des documents PDF (simulés).
/// Les polices PDF standard ne gèrent que le latin : pas de symboles spéciaux.
class PdfService {
  static final _bleu = PdfColor.fromInt(0xFF1E6FD9);
  static final _bleuClair = PdfColor.fromInt(0xFFEAF3FF);

  static String _tnd(double v) => '${fmtMontant(v, decimales: 3)} TND';

  static pw.Widget _ligne(String a, String b) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 3),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(a, style: const pw.TextStyle(fontSize: 11)),
            pw.Text(b,
                style: pw.TextStyle(
                    fontSize: 11, fontWeight: pw.FontWeight.bold)),
          ],
        ),
      );

  static pw.Widget _cell(String t, {bool gras = false, bool droite = false}) =>
      pw.Padding(
        padding: const pw.EdgeInsets.all(8),
        child: pw.Text(
          t,
          textAlign: droite ? pw.TextAlign.right : pw.TextAlign.left,
          style: pw.TextStyle(
              fontSize: 11,
              fontWeight: gras ? pw.FontWeight.bold : pw.FontWeight.normal),
        ),
      );

  // ---------- Fiche de paie (simulée) ----------
  static Future<Uint8List> fichePaie(Employe e, int mois, int annee) async {
    final brut = e.salaireBrut;
    final cnss = brut * 0.0918; // cotisation salariale CNSS (simulation)
    final irpp = (brut - cnss) * 0.05; // retenue simulée
    final net = brut - cnss - irpp;
    final periode = '${moisLongs[mois - 1]} $annee';

    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                  color: _bleu, borderRadius: pw.BorderRadius.circular(8)),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Carthage Tech',
                      style: const pw.TextStyle(
                          color: PdfColors.white, fontSize: 12)),
                  pw.SizedBox(height: 4),
                  pw.Text('BULLETIN DE PAIE',
                      style: pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 22,
                          fontWeight: pw.FontWeight.bold)),
                  pw.Text('Période : $periode',
                      style: const pw.TextStyle(
                          color: PdfColors.white, fontSize: 12)),
                ],
              ),
            ),
            pw.SizedBox(height: 20),
            pw.Text('Employé',
                style: pw.TextStyle(
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                    color: _bleu)),
            pw.Divider(),
            _ligne('Nom et prénom', e.nom),
            _ligne('Matricule', e.matricule),
            _ligne('Poste', e.poste),
            _ligne('Type de contrat', e.typeContrat),
            _ligne("Date d'embauche", e.dateEmbauche),
            pw.SizedBox(height: 20),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey400),
              columnWidths: {
                0: const pw.FlexColumnWidth(3),
                1: const pw.FlexColumnWidth(1.6),
                2: const pw.FlexColumnWidth(1.6),
              },
              children: [
                pw.TableRow(
                  decoration: pw.BoxDecoration(color: _bleuClair),
                  children: [
                    _cell('Désignation', gras: true),
                    _cell('Gains', gras: true, droite: true),
                    _cell('Retenues', gras: true, droite: true),
                  ],
                ),
                pw.TableRow(children: [
                  _cell('Salaire brut'),
                  _cell(_tnd(brut), droite: true),
                  _cell('', droite: true),
                ]),
                pw.TableRow(children: [
                  _cell('CNSS salariale (9,18 %)'),
                  _cell('', droite: true),
                  _cell(_tnd(cnss), droite: true),
                ]),
                pw.TableRow(children: [
                  _cell('IRPP simulé (5 %)'),
                  _cell('', droite: true),
                  _cell(_tnd(irpp), droite: true),
                ]),
              ],
            ),
            pw.SizedBox(height: 20),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                  color: _bleuClair,
                  borderRadius: pw.BorderRadius.circular(8)),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('NET À PAYER',
                      style: pw.TextStyle(
                          fontSize: 14, fontWeight: pw.FontWeight.bold)),
                  pw.Text(_tnd(net),
                      style: pw.TextStyle(
                          fontSize: 18,
                          fontWeight: pw.FontWeight.bold,
                          color: _bleu)),
                ],
              ),
            ),
            pw.SizedBox(height: 24),
            pw.Text(
                'Document simulé généré par Mon SIRH (projet académique). '
                'Les montants sont fictifs.',
                style: const pw.TextStyle(
                    fontSize: 9, color: PdfColors.grey700)),
          ],
        ),
      ),
    );
    return doc.save();
  }

  // ---------- Attestation de travail ----------
  static Future<Uint8List> attestation(Employe e) async {
    final aujourdhui = fmtDateLongue(DateTime.now());
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(48),
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Carthage Tech',
                style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    color: _bleu)),
            pw.Text('Tunis, Tunisie',
                style: const pw.TextStyle(
                    fontSize: 10, color: PdfColors.grey700)),
            pw.SizedBox(height: 50),
            pw.Center(
              child: pw.Text('ATTESTATION DE TRAVAIL',
                  style: pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                      decoration: pw.TextDecoration.underline)),
            ),
            pw.SizedBox(height: 40),
            pw.Text(
              'Je soussignée, Ines Jebali, Responsable des Ressources '
              'Humaines de la société Carthage Tech, atteste que :',
              style: const pw.TextStyle(fontSize: 13, lineSpacing: 6),
            ),
            pw.SizedBox(height: 16),
            pw.Text(e.nom,
                style: pw.TextStyle(
                    fontSize: 15, fontWeight: pw.FontWeight.bold)),
            pw.Text('Matricule : ${e.matricule}',
                style: const pw.TextStyle(fontSize: 12)),
            pw.SizedBox(height: 16),
            pw.Text(
              'occupe le poste de ${e.poste} au sein de notre société '
              "depuis le ${e.dateEmbauche}, dans le cadre d'un contrat "
              '${e.typeContrat}.',
              style: const pw.TextStyle(fontSize: 13, lineSpacing: 6),
            ),
            pw.SizedBox(height: 16),
            pw.Text(
              "Cette attestation est délivrée à l'intéressé(e), à sa "
              'demande, pour servir et valoir ce que de droit.',
              style: const pw.TextStyle(fontSize: 13, lineSpacing: 6),
            ),
            pw.SizedBox(height: 50),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Fait à Tunis, le $aujourdhui',
                      style: const pw.TextStyle(fontSize: 12)),
                  pw.SizedBox(height: 8),
                  pw.Text('La Direction des Ressources Humaines',
                      style: pw.TextStyle(
                          fontSize: 12, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 40),
                  pw.Text('Signature et cachet',
                      style: const pw.TextStyle(
                          fontSize: 10, color: PdfColors.grey700)),
                ],
              ),
            ),
            pw.Spacer(),
            pw.Text('Document simulé généré par Mon SIRH (projet académique).',
                style: const pw.TextStyle(
                    fontSize: 9, color: PdfColors.grey700)),
          ],
        ),
      ),
    );
    return doc.save();
  }
}
