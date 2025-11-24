import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../screen/register_screen.dart';
import '../service/CompteService.dart';
import 'dashbord.screen.dart';
import '../models/transaction.dart';
import '../models/compte.dart';
import '../bloc/register_cubit.dart';

class OmHomeScreen extends StatelessWidget {
  const OmHomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context).size;
    final headerHeight = media.height * 0.32;

    return Scaffold(
      backgroundColor: Colors.white,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state.error != null) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.error!)));
          }
          if (state.success) {
            // fetch account info and navigate to dashboard
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Connexion réussie')));
            // perform fetch without blocking the listener
            CompteService().getMonCompte().then((api) {
                if (api.success && api.data != null) {
                final data = api.data!;
                final parts = data.nomComplet.split(' ');
                final nom = parts.isNotEmpty ? parts.first : '';
                final prenom = parts.length > 1 ? parts.sublist(1).join(' ') : '';
                final txs = data.transactions.map((t) {
                  return Transaction(
                    id: t.reference,
                    compteId: data.numeroCompte,
                    type: t.type,
                    montant: t.montant,
                    libelle: null,
                    description: null,
                    numeroDestinataire: t.numeroDestinataire,
                    codeMarchand: null,
                    reference: t.reference,
                    dateTransaction: t.date,
                    statut: t.statut,
                    expediteur: t.expediteur,
                  );
                }).toList();

                final compteObj = Compte(
                  id: data.numeroCompte,
                  idClient: '',
                  numeroCompte: data.numeroCompte,
                  type: '',
                  dateCreation: '',
                  statut: '',
                  metadata: null,
                  codeQr: data.codeQr,
                  nom: nom,
                  prenom: prenom,
                  telephone: data.telephone,
                  transactions: txs,
                  solde: data.solde,
                );

                // Navigate to dashboard and instruct it to show success message
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => DashbordScreen(compte: compteObj, showLoginSuccess: true)),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Impossible de récupérer le compte: ${api.message}')));
              }
            }).catchError((e) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur lors du chargement du compte')));
            });
          }
        },
        child: Stack(
          children: [
            // Fullscreen background image
            Positioned.fill(
              child: Image.asset(
                'assets/images/fem.jpg',
                fit: BoxFit.cover,
                color: Colors.black.withOpacity(0.35),
                colorBlendMode: BlendMode.darken,
                errorBuilder: (c, e, s) => Container(color: Colors.orange),
              ),
            ),

            // Foreground: login card anchored to the bottom so background remains visible on top
            Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                child: SingleChildScrollView(
                  reverse: true,
                  padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
                  child: Padding(
                    padding: EdgeInsets.only(left: 16, right: 16, bottom: media.height * 0.04),
                    child: Material(
                      elevation: 6,
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Keep the existing logo at top of the card
                            Center(child: Image.asset('assets/images/logo.jpg', width: 160, height: 48, errorBuilder: (c, e, s) => const SizedBox.shrink())),
                            const SizedBox(height: 8),
                            const Text('Bienvenue sur OM Pay !', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                            const SizedBox(height: 8),
                            const Text('Entrez vos informations pour vous connecter', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey.shade300),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      Image.asset('assets/images/logo.jpg', width: 24, height: 16, errorBuilder: (c, e, s) => const SizedBox.shrink()),
                                      const SizedBox(width: 8),
                                      const Text('+221', style: TextStyle(fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(child: _PhoneField()),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const _PinField(),
                            const SizedBox(height: 20),
                            BlocBuilder<AuthBloc, AuthState>(
                              builder: (context, state) {
                                return ElevatedButton(
                                  onPressed: state.isSubmitting
                                      ? null
                                      : () {
                                          context.read<AuthBloc>().add(LoginSubmitted());
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.orange,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                  ),
                                  child: state.isSubmitting ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('Se connecter'),
                                );
                              },
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () {
                                // navigate to register screen
                                Navigator.push(context, MaterialPageRoute(builder: (_) => BlocProvider.value(value: context.read<RegisterCubit>(), child: const RegisterScreen())));
                              },
                              child: const Text("S'inscrire", style: TextStyle(color: Colors.orange)),
                            ),
                            const SizedBox(height: 6),
                            const Text('© Orange Money Group, tous droits réservés', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.black54)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhoneField extends StatefulWidget {
  @override
  State<_PhoneField> createState() => _PhoneFieldState();
}

class _PhoneFieldState extends State<_PhoneField> {
  late final TextEditingController _ctrl;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    final state = context.read<AuthBloc>().state;
    _ctrl = TextEditingController(text: state.phone.isNotEmpty ? state.phone : '770000000');
    _focusNode = FocusNode();
    // Request focus after the first frame so the keyboard opens automatically on mobile
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) FocusScope.of(context).requestFocus(_focusNode);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _ctrl,
      keyboardType: TextInputType.phone,
      focusNode: _focusNode,
      autofocus: true,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(
        hintText: 'Saisir mon numéro',
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
      ),
      onChanged: (v) => context.read<AuthBloc>().add(PhoneChanged(v)),
    );
  }
}

// Custom clipper that draws a smooth wave/arc at the bottom of the header.
class _HeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 40);

    // Draw a smooth quadratic bezier curve from bottom-left to bottom-right
    // with a control point below the bottom edge to create an outward arc.
    path.quadraticBezierTo(
      size.width / 2,
      size.height + 40,
      size.width,
      size.height - 40,
    );

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _PinField extends StatefulWidget {
  const _PinField({Key? key}) : super(key: key);

  @override
  State<_PinField> createState() => _PinFieldState();
}

class _PinFieldState extends State<_PinField> {
  bool _obscure = true;
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    final state = context.read<AuthBloc>().state;
    _ctrl = TextEditingController(text: state.pin.isNotEmpty ? state.pin : '1234');
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(builder: (context, state) {
      return TextField(
        controller: _ctrl,
        keyboardType: TextInputType.number,
        obscureText: _obscure,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          hintText: 'Code PIN',
          suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => _obscure = !_obscure)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
        ),
        onChanged: (v) => context.read<AuthBloc>().add(PinChanged(v)),
      );
    });
  }
}
