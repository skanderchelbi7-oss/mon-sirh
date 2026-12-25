import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/conge.dart';
import '../providers/auth_provider.dart';
import '../providers/conge_provider.dart';
import '../utils/format.dart';
import '../widgets/responsive.dart';
import '../widgets/ui.dart';

Color couleurType(String type) {
  switch (type) {
    case 'Congé annuel payé':
      return kPrimary;
    case 'Congé exceptionnel':
      return const Color(0xFF7C4DDB);
    case 'Congé maladie':
      return const Color(0xFFE88A00);
    default:
      return const Color(0xFF8A94A6);
  }
}

class CalendrierScreen extends StatefulWidget {
  const CalendrierScreen({super.key});

  @override
  State<CalendrierScreen> createState() => _CalendrierScreenState();
}

class _CalendrierScreenState extends State<CalendrierScreen> {
  DateTime _focus = DateTime.now();
  DateTime? _selection;

  @override
  Widget build(BuildContext context) {
    final u = context.watch<AuthProvider>().user!;
    final cp = context.watch<CongeProvider>();
    // Les demandes refusées n'apparaissent pas sur le calendrier d'absences
    final conges = cp
        .pourUtilisateur(u)
        .where((c) => c.statut != StatutConge.refusee)
        .toList();

    List<Conge> duJour(DateTime d) => conges.where((c) => c.couvre(d)).toList();

    final jourAffiche = _selection;
    final liste = jourAffiche != null
        ? duJour(jourAffiche)
        : conges
            .where((c) => c.chevauche(DateTime(_focus.year, _focus.month, 1),
                DateTime(_focus.year, _focus.month + 1, 0)))
            .toList();
    liste.sort((a, b) => a.debut.compareTo(b.debut));
    final ferie = jourAffiche == null ? null : nomFerie(jourAffiche);

    return Centre(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(4, 4, 4, 12),
            child: Text('Calendrier des absences',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          ),
          carte(
            TableCalendar<Conge>(
              locale: 'fr_FR',
              firstDay: DateTime.utc(2024, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: _focus,
              startingDayOfWeek: StartingDayOfWeek.monday,
              availableCalendarFormats: const {CalendarFormat.month: 'Mois'},
              headerStyle: const HeaderStyle(
                  formatButtonVisible: false, titleCentered: true),
              selectedDayPredicate: (d) =>
                  _selection != null && isSameDay(_selection, d),
              eventLoader: duJour,
              onDaySelected: (sel, foc) => setState(() {
                _selection =
                    _selection != null && isSameDay(_selection, sel) ? null : sel;
                _focus = foc;
              }),
              onPageChanged: (foc) => setState(() {
                _focus = foc;
                _selection = null;
              }),
              calendarStyle: const CalendarStyle(
                outsideDaysVisible: false,
                todayDecoration:
                    BoxDecoration(color: kPaleBlue, shape: BoxShape.circle),
                todayTextStyle: TextStyle(color: kPrimary),
                selectedDecoration:
                    BoxDecoration(color: kPrimary, shape: BoxShape.circle),
              ),
              calendarBuilders: CalendarBuilders<Conge>(
                markerBuilder: (ctx, jour, events) {
                  if (events.isEmpty) return null;
                  return Positioned(
                    bottom: 4,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final t
                            in events.map((e) => e.type).toSet().take(3))
                          Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            decoration: BoxDecoration(
                                color: couleurType(t), shape: BoxShape.circle),
                          ),
                      ],
                    ),
                  );
                },
                defaultBuilder: (ctx, jour, foc) {
                  if (nomFerie(jour) == null) return null;
                  return Center(
                    child: Text('${jour.day}',
                        style: const TextStyle(
                            color: Color(0xFFD93A3A),
                            fontWeight: FontWeight.w800)),
                  );
                },
              ),
            ),
            padding: const EdgeInsets.all(8),
          ),
          carte(
            Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                for (final t in typesConge) _legende(couleurType(t), t),
                _legende(const Color(0xFFD93A3A), 'Jour férié'),
              ],
            ),
            padding: const EdgeInsets.all(12),
          ),
          titreSection(jourAffiche == null
              ? 'Congés du mois'
              : 'Le ${fmtDateLongue(jourAffiche)}'),
          if (ferie != null)
            carte(
              Row(children: [
                const Icon(Icons.flag, color: Color(0xFFD93A3A)),
                const SizedBox(width: 10),
                Expanded(child: Text('Jour férié : $ferie')),
              ]),
              padding: const EdgeInsets.all(12),
            ),
          if (liste.isEmpty && ferie == null)
            carte(const Text('Aucune absence sur cette période.')),
          for (final c in liste)
            carte(
              Row(
                children: [
                  Container(
                      width: 6,
                      height: 40,
                      decoration: BoxDecoration(
                          color: couleurType(c.type),
                          borderRadius: BorderRadius.circular(3))),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            u.role.name == 'employe'
                                ? c.type
                                : '${c.employeNom} · ${c.type}',
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        Text('${fmtPeriode(c.debut, c.fin)} · ${c.duree} j',
                            style: const TextStyle(
                                fontSize: 12, color: kMuted)),
                      ],
                    ),
                  ),
                  StatutBadge(c.statut),
                ],
              ),
              padding: const EdgeInsets.all(12),
            ),
        ],
      ),
    );
  }

  Widget _legende(Color c, String t) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(t, style: const TextStyle(fontSize: 12)),
        ],
      );
}
