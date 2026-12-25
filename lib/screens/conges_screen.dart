import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/conge.dart';
import '../models/user.dart';
import '../providers/auth_provider.dart';
import '../providers/conge_provider.dart';
import '../utils/format.dart';
import '../widgets/responsive.dart';
import '../widgets/ui.dart';

class CongesScreen extends StatelessWidget {
  const CongesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final u = context.watch<AuthProvider>().user!;
    final cp = context.watch<CongeProvider>();
    final liste = cp.pourUtilisateur(u);
    final titre = switch (u.role) {
      Role.employe => 'Mes congés',
      Role.manager => 'Congés de mon équipe',
      Role.rhAdmin => 'Toutes les demandes',
    };

    return Centre(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              children: [
                Text(titre,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 14),
                carte(
                  Row(
                    children: [
                      const Icon(Icons.account_balance_wallet_outlined,
                          color: kPrimary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                            'Mon solde : ${cp.solde(u.email)} jours sur ${CongeProvider.soldeInitial}',
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  color: kPaleBlue,
                ),
                if (liste.isEmpty)
                  carte(const Text('Aucune demande de congé.')),
                for (final c in liste) _CarteConge(c: c, user: u),
              ],
            ),
          ),
          Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Nouvelle demande'),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const NouvelleDemandeScreen()),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CarteConge extends StatelessWidget {
  final Conge c;
  final User user;
  const _CarteConge({required this.c, required this.user});

  @override
  Widget build(BuildContext context) {
    final cp = context.read<CongeProvider>();
    final valide = cp.peutValider(user, c);
    final afficheNom = user.role != Role.employe;
    return carte(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(c.type,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15)),
              ),
              StatutBadge(c.statut),
            ],
          ),
          if (afficheNom) ...[
            const SizedBox(height: 4),
            Text(c.employeNom,
                style: const TextStyle(color: kPrimary, fontSize: 13)),
          ],
          const SizedBox(height: 6),
          Text('${fmtPeriode(c.debut, c.fin)} · ${c.duree} jour'
              '${c.duree > 1 ? 's' : ''}',
              style: const TextStyle(color: kMuted, fontSize: 13)),
          if (c.commentaire.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(c.commentaire,
                style: const TextStyle(fontSize: 13)),
          ],
          if (valide) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFD93A3A),
                        minimumSize: const Size.fromHeight(44)),
                    onPressed: () =>
                        cp.changerStatut(c.id, StatutConge.refusee),
                    child: const Text('Refuser'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44)),
                    onPressed: () =>
                        cp.changerStatut(c.id, StatutConge.approuvee),
                    child: const Text('Approuver'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class NouvelleDemandeScreen extends StatefulWidget {
  const NouvelleDemandeScreen({super.key});

  @override
  State<NouvelleDemandeScreen> createState() => _NouvelleDemandeState();
}

class _NouvelleDemandeState extends State<NouvelleDemandeScreen> {
  DateTime? _debut;
  DateTime? _fin;
  String? _type;
  final _commentaire = TextEditingController();
  String? _erreur;

  @override
  void dispose() {
    _commentaire.dispose();
    super.dispose();
  }

  Future<void> _choisir(bool debut) async {
    final auj = sansHeure(DateTime.now());
    final init = (debut ? _debut : _fin) ?? _debut ?? auj;
    final d = await showDatePicker(
      context: context,
      initialDate: init.isBefore(auj) ? auj : init,
      firstDate: auj,
      lastDate: DateTime(auj.year + 2),
      locale: const Locale('fr', 'FR'),
    );
    if (d == null) return;
    setState(() {
      if (debut) {
        _debut = d;
        if (_fin != null && _fin!.isBefore(d)) _fin = d;
      } else {
        _fin = d;
      }
      _erreur = null;
    });
  }

  void _envoyer() {
    final u = context.read<AuthProvider>().user!;
    final cp = context.read<CongeProvider>();
    if (_type == null || _debut == null || _fin == null) {
      setState(() => _erreur = 'Veuillez remplir le type et les deux dates.');
      return;
    }
    final err = cp.valider(
        email: u.email, type: _type!, debut: _debut!, fin: _fin!);
    if (err != null) {
      setState(() => _erreur = err);
      return;
    }
    cp.ajouter(Conge(
      id: cp.nouvelId(),
      employeEmail: u.email,
      employeNom: u.nom,
      type: _type!,
      debut: sansHeure(_debut!),
      fin: sansHeure(_fin!),
      commentaire: _commentaire.text.trim(),
    ));
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Demande envoyée : en attente de validation')),
    );
  }

  Widget _champDate(String label, DateTime? v, bool debut) {
    return InkWell(
      onTap: () => _choisir(debut),
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
        ),
        child: Text(v == null ? 'Choisir' : fmtDate(v),
            style: TextStyle(color: v == null ? kMuted : kInk)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final u = context.watch<AuthProvider>().user!;
    final cp = context.watch<CongeProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Nouvelle demande')),
      body: Centre(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            carte(
              Text('Solde disponible : ${cp.solde(u.email)} jours',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              color: kPaleBlue,
            ),
            DropdownButtonFormField<String>(
              initialValue: _type,
              isExpanded: true,
              hint: const Text('Sélectionnez un type'),
              decoration: const InputDecoration(labelText: 'Type de congé'),
              items: [
                for (final t in typesConge)
                  DropdownMenuItem(value: t, child: Text(t)),
              ],
              onChanged: (v) => setState(() {
                _type = v;
                _erreur = null;
              }),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: _champDate('Début', _debut, true)),
                const SizedBox(width: 10),
                Expanded(child: _champDate('Fin', _fin, false)),
              ],
            ),
            if (_debut != null && _fin != null && !_fin!.isBefore(_debut!))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('Durée : ${nbJours(_debut!, _fin!)} jour(s)',
                    style: const TextStyle(color: kMuted, fontSize: 13)),
              ),
            const SizedBox(height: 14),
            TextField(
              controller: _commentaire,
              maxLines: 3,
              decoration: const InputDecoration(
                  labelText: 'Commentaire (facultatif)'),
            ),
            if (_erreur != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(_erreur!,
                    style: const TextStyle(
                        color: Color(0xFFD93A3A), fontWeight: FontWeight.w600)),
              ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _envoyer, child: const Text('Envoyer')),
          ],
        ),
      ),
    );
  }
}
