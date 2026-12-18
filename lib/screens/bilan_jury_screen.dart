import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../services/bilan_service.dart';

class BilanJuryScreen extends StatefulWidget {
  final int idEtudiant;
  const BilanJuryScreen({super.key, required this.idEtudiant});

  @override
  State createState() => _BilanJuryScreenState();
}

class _BilanJuryScreenState extends State {
  final BilanService _bilanService = BilanService();
  late Future _bilanFuture;

  @override
  void initState() {
    super.initState();
    _bilanFuture = _bilanService.getBilanJury((widget as BilanJuryScreen).idEtudiant);
  }

  String _calculerDureeTotale(List missions) {
    int totalMinutes = 0;
    for (var m in missions) {
      totalMinutes += (m['duree_minutes'] as int? ?? 0);
    }
    final int heures = totalMinutes ~/ 60;
    final int minutes = totalMinutes % 60;
    return '${heures}h${minutes.toString().padLeft(2, '0')} ($totalMinutes min)';
  }

  Future _genererPdfJury(dynamic data) async {
    try {
      final pdf = pw.Document();
      final stage = data['stage'];
      final List missions = data['missions'];

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) => [
            pw.Header(
              level: 0,
              child: pw.Text(
                'BILAN DE STAGE BTS SIO - DOSSIER JURY',
                style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
              ),
            ),
            pw.SizedBox(height: 10),
            pw.Text('Étudiant : ${stage['prenom']} ${stage['nom']}'),
            pw.Text('Entreprise : ${stage['nom_entreprise']} (${stage['adresse']})'),
            pw.Text('Période : du ${stage['date_debut'].toString().substring(0, 10)} au ${stage['date_fin'].toString().substring(0, 10)}'),
            pw.SizedBox(height: 16),
            pw.Text(
              'Missions validées par le tuteur (${missions.length}) :',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            ...missions.map((m) {
              final List comps = m['competences'] ?? [];
              return pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 10),
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey)),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      '${m['titre']} (${m['duree_minutes']} min)',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                    pw.Text('Technologies : ${m['technologies'] ?? 'Non précisé'}'),
                    pw.Text('Difficultés : ${m['difficultes'] ?? 'Aucune'}'),
                    pw.Text('Solutions : ${m['solutions'] ?? 'Non précisé'}'),
                    if (comps.isNotEmpty)
                      pw.Text('Compétences : ${comps.join(', ')}'),
                  ],
                ),
              );
            }),
          ],
        ),
      );

      await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export PDF indisponible ici : $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bilan Complet Jury'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder(
        future: _bilanFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Erreur de chargement : ${snapshot.error}',
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            );
          }

          final data = snapshot.data;
          final stage = data['stage'];
          final List missions = data['missions'];

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                color: Colors.indigo.shade50,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'DOSSIER DE SYNTHÈSE BTS SIO',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.indigo),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${stage['prenom']} ${stage['nom']}',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text('Entreprise : ${stage['nom_entreprise']} — ${stage['adresse']}'),
                    Text('Période : du ${stage['date_debut'].toString().substring(0, 10)} au ${stage['date_fin'].toString().substring(0, 10)}'),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Missions validées : ${missions.length}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text('Volume : ${_calculerDureeTotale(missions)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo)),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: missions.isEmpty
                    ? const Center(child: Text('Aucune mission validée par le tuteur.'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: missions.length,
                        itemBuilder: (context, index) {
                          final m = missions[index];
                          final List comps = m['competences'] ?? [];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            elevation: 2,
                            child: Padding(
                              padding: const EdgeInsets.all(14.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.verified, color: Colors.green, size: 20),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          m['titre'],
                                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      Chip(
                                        label: Text('${m['duree_minutes']} min'),
                                        backgroundColor: Colors.indigo.shade50,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Du ${m['date_debut'].toString().substring(0, 10)} au ${m['date_fin'].toString().substring(0, 10)}',
                                    style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                                  ),
                                  const Divider(height: 16),
                                  Text('Technologies : ${m['technologies'] ?? 'Non précisé'}'),
                                  const SizedBox(height: 4),
                                  Text('Difficultés : ${m['difficultes'] ?? 'Aucune'}'),
                                  const SizedBox(height: 4),
                                  Text('Solutions apportées : ${m['solutions'] ?? 'Non précisé'}'),
                                  if (comps.isNotEmpty) ...[
                                    const SizedBox(height: 10),
                                    const Text('Compétences BTS SIO mobilisées :', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                    const SizedBox(height: 4),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      children: comps
                                          .map((c) => Chip(
                                                label: Text(c.toString(), style: const TextStyle(fontSize: 12)),
                                                backgroundColor: Colors.green.shade50,
                                              ))
                                          .toList(),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () => _genererPdfJury(data),
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text('Exporter le Bilan en PDF'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}