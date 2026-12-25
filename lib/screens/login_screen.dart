import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';
import '../widgets/responsive.dart';
import '../widgets/ui.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _mdp = TextEditingController();
  bool _cache = true;

  @override
  void dispose() {
    _email.dispose();
    _mdp.dispose();
    super.dispose();
  }

  void _seConnecter() {
    FocusScope.of(context).unfocus();
    context.read<AuthProvider>().login(_email.text, _mdp.text);
  }

  void _remplir(CompteDemo c) {
    setState(() {
      _email.text = c.email;
      _mdp.text = c.mdp;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FondDegrade(
        child: SafeArea(
          child: Centre(
            maxWidth: 440,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: const BoxDecoration(
                        color: kPrimary, shape: BoxShape.circle),
                    child: const Icon(Icons.groups_rounded,
                        color: Colors.white, size: 38),
                  ),
                  const SizedBox(height: 16),
                  const Text('Mon SIRH',
                      style:
                          TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  const Text('Connectez-vous à votre compte',
                      style: TextStyle(color: kMuted)),
                  const SizedBox(height: 28),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      hintText: 'nom@carthagetech.tn',
                      prefixIcon: Icon(Icons.mail_outline),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _mdp,
                    obscureText: _cache,
                    onSubmitted: (_) => _seConnecter(),
                    decoration: InputDecoration(
                      labelText: 'Mot de passe',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(_cache
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined),
                        onPressed: () => setState(() => _cache = !_cache),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Consumer<AuthProvider>(
                    builder: (_, auth, __) => Column(
                      children: [
                        if (auth.erreur != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(auth.erreur!,
                                style: const TextStyle(
                                    color: Color(0xFFD93A3A),
                                    fontWeight: FontWeight.w600)),
                          ),
                        ElevatedButton(
                          onPressed: auth.chargement ? null : _seConnecter,
                          child: auth.chargement
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2.5))
                              : const Text('Se connecter'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () =>
                        ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text(
                              'Contactez le service RH pour réinitialiser votre mot de passe.')),
                    ),
                    child: const Text('Mot de passe oublié ?'),
                  ),
                  Consumer<AuthProvider>(
                    builder: (_, auth, _) => auth.supporteInitialisation
                        ? Column(
                            children: [
                              TextButton.icon(
                                icon: const Icon(Icons.cloud_upload_outlined),
                                label: const Text(
                                    'Initialiser les données de démonstration'),
                                onPressed: auth.chargement
                                    ? null
                                    : auth.initialiserDemo,
                              ),
                              if (auth.info != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(auth.info!,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          color: Color(0xFF1E9E5A),
                                          fontWeight: FontWeight.w600)),
                                ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 20),
                  carte(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Comptes de démonstration',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        const Text('Touchez un profil pour remplir le formulaire.',
                            style: TextStyle(fontSize: 12, color: kMuted)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final c in AuthService.comptesDemo)
                              ActionChip(
                                label: Text(c.libelle),
                                onPressed: () => _remplir(c),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
