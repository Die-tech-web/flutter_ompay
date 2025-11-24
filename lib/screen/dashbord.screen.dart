import 'package:flutter/material.dart';

import '../models/compte.dart';
import '../models/transaction.dart';
import '../service/TransactionService.dart';
import '../service/CompteService.dart';
import 'om_home_screen.dart';

class DashbordScreen extends StatefulWidget {
  final Compte? compte;
  final bool showLoginSuccess;

  const DashbordScreen({Key? key, this.compte, this.showLoginSuccess = false}) : super(key: key);

  @override
  State<DashbordScreen> createState() => _DashbordScreenState();
}

class _DashbordScreenState extends State<DashbordScreen> {
  bool _showBalance = false;
  late Compte _compte;
  bool _isPayer = true;
  final TextEditingController _targetCtrl = TextEditingController();
  final TextEditingController _amountCtrl = TextEditingController();
  final TransactionService _txService = TransactionService();
  final CompteService _compteService = CompteService();
  // Drawer states
  bool _darkMode = true;
  bool _scannerEnabled = true;
  String _language = 'Français';

  String _formatAmount(double amount) {
    // Simple thousands separator formatter for integers/whole CFA amounts
    final val = amount.toInt().abs();
    final s = val.toString();
    final chars = s.split('').reversed.toList();
    final parts = <String>[];
    for (var i = 0; i < chars.length; i += 3) {
      parts.add(chars.skip(i).take(3).toList().reversed.join());
    }
    final joined = parts.reversed.join(',');
    return (amount < 0 ? '-' : '') + joined;
  }

  @override
  Widget build(BuildContext context) {
  final compte = _compte;
  final userNom = (compte.nom != null && compte.nom!.isNotEmpty) ? compte.nom! : 'Nom';
  final userPrenom = (compte.prenom != null && compte.prenom!.isNotEmpty) ? compte.prenom! : 'Prenom';
  final solde = compte.solde;
    // For the screenshot styling, we use a dark background
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      // Left drawer for profile / settings / logout
      drawer: Drawer(
        backgroundColor: const Color(0xFF2A2A2A),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              Center(
                child: CircleAvatar(
                  radius: 36,
                  backgroundColor: Colors.grey.shade800,
                  child: const Icon(Icons.person, size: 42, color: Colors.white70),
                ),
              ),
              const SizedBox(height: 12),
              Center(child: Text('${userNom} ${userPrenom}', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold))),
              const SizedBox(height: 6),
              Center(child: Text(_compte.telephone ?? '', style: const TextStyle(color: Colors.white70, fontSize: 16))),
              const Divider(color: Colors.white12, height: 24),

              // Sombre toggle
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: ListTile(
                  leading: const Icon(Icons.brightness_6, color: Colors.white70),
                  title: const Text('Sombre', style: TextStyle(color: Colors.white)),
                  trailing: Switch(
                    value: _darkMode,
                    activeColor: Colors.orange,
                    onChanged: (v) {
                      setState(() => _darkMode = v);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(v ? 'Mode sombre activé' : 'Mode clair activé')));
                      // TODO: persist theme or propagate to app theme
                    },
                  ),
                ),
              ),

              // Scanner toggle
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: ListTile(
                  leading: const Icon(Icons.qr_code_scanner, color: Colors.white70),
                  title: const Text('Scanner', style: TextStyle(color: Colors.white)),
                  trailing: Switch(
                    value: _scannerEnabled,
                    activeColor: Colors.orange,
                    onChanged: (v) => setState(() => _scannerEnabled = v),
                  ),
                ),
              ),

              // Langue selector
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: ListTile(
                  leading: const Icon(Icons.language, color: Colors.white70),
                  title: const Text('Langue', style: TextStyle(color: Colors.white)),
                  trailing: DropdownButton<String>(
                    dropdownColor: const Color(0xFF2A2A2A),
                    value: _language,
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: 'Français', child: Text('Français')),
                      DropdownMenuItem(value: 'English', child: Text('English')),
                    ],
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() => _language = v);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Langue: $v')));
                    },
                  ),
                ),
              ),

              const Spacer(),
              // Logout button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.power_settings_new, color: Colors.white),
                  label: const Text('Se déconnecter', style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, padding: const EdgeInsets.symmetric(vertical: 14)),
                  onPressed: () {
                    // Clear token if any
                    try {
                      // ApiService.clearToken(); // enable if desired
                    } catch (_) {}
                    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const OmHomeScreen()), (r) => false);
                  },
                ),
              ),

              // Version text
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Center(child: Text('OMPAY Version - 1.1.0(35)', style: TextStyle(color: Colors.orange.withOpacity(0.9)))),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Fixed top area (does NOT scroll)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top card with greeting and QR
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2B2B2B),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.menu, color: Colors.white70),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () {
                                  Scaffold.of(context).openDrawer();
                                },
                              ),
                              const SizedBox(height: 8),
                              RichText(
                                text: TextSpan(
                                  children: [
                                    const TextSpan(text: 'Bonjour ', style: TextStyle(color: Colors.white70, fontSize: 18)),
                                    TextSpan(text: '$userNom $userPrenom', style: const TextStyle(color: Colors.orange, fontSize: 18, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Text(
                                    _showBalance ? '${_formatAmount(solde)} CFA' : '******',
                                    style: TextStyle(color: Colors.orange.shade200, fontSize: 20, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(''),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    icon: Icon(_showBalance ? Icons.visibility : Icons.visibility_off, color: Colors.white38, size: 18),
                                    onPressed: () => setState(() => _showBalance = !_showBalance),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        // QR: generate locally from phone or account number
                        Container(
                          width: 86,
                          height: 86,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: _buildGeneratedQr(compte),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Card with payment/transfer form
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2B2B2B),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            _toggleOption(true, 'Payer'),
                            const SizedBox(width: 12),
                            _toggleOption(false, 'Transférer'),
                            const Spacer(),
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(color: Colors.orange, shape: BoxShape.circle),
                              child: const Icon(Icons.store, color: Colors.white, size: 18),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _inputField('Saisir le numéro/code marchand', controller: _targetCtrl),
                        const SizedBox(height: 12),
                        _inputField('Saisir le montant', controller: _amountCtrl),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _onSubmit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('Valider'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Pour toute autre opération
                  Text('Pour toute autre opération', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(color: const Color(0xFF3A3A3A), borderRadius: BorderRadius.circular(8)),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(color: Colors.orange, borderRadius: BorderRadius.circular(6)),
                          child: const Text('Max it', style: TextStyle(color: Colors.white)),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(child: Text('Accéder à Max it', style: TextStyle(color: Colors.white70))),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable history area
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListView(
                  children: [
                    // Historique header (inside the scrollable area)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Historique', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        IconButton(onPressed: _refreshTransactions, icon: const Icon(Icons.refresh, color: Colors.orange)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Transactions list (up to 10) — will scroll inside this ListView
                    ..._buildTransactions(compte?.transactions ?? []),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGeneratedQr(Compte? compte) {
    final data = (compte?.telephone ?? '').isNotEmpty ? (compte?.telephone ?? '') : (compte?.numeroCompte ?? '');
    if (data.isEmpty) {
      return const Icon(Icons.qr_code, size: 36, color: Colors.black87);
    }

    try {
      final encoded = Uri.encodeComponent(data);
      final url = 'https://api.qrserver.com/v1/create-qr-code/?size=150x150&data=$encoded';
      return ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.qr_code, size: 36, color: Colors.black87)),
      );
    } catch (_) {
      return const Icon(Icons.qr_code, size: 36, color: Colors.black87);
    }
  }

  Widget _toggleOption(bool selected, String label) {
    // When building, reflect current selection
    final isSelected = _isPayer == selected;
    return GestureDetector(
      onTap: () => setState(() => _isPayer = selected),
      child: Row(
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: isSelected ? Colors.orange : Colors.white54, width: 2),
              color: isSelected ? Colors.orange : Colors.transparent,
            ),
          ),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }

  Widget _inputField(String hint, {TextEditingController? controller}) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white54),
        filled: true,
        fillColor: const Color(0xFF242424),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
      style: const TextStyle(color: Colors.white),
    );
  }

  @override
  void initState() {
    super.initState();
    _compte = widget.compte ?? Compte(id: '', idClient: '', numeroCompte: '', type: '', dateCreation: '', statut: '', metadata: null, codeQr: null, nom: '', prenom: '', telephone: '', transactions: [], solde: 0.0);

    // Show success message if directed from login
    if (widget.showLoginSuccess) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Connexion réussie avec succès !'),
          duration: Duration(seconds: 4),
          backgroundColor: Colors.green,
        ));
      });
    }
  }

  @override
  void dispose() {
    _targetCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    final target = _targetCtrl.text.trim();
    final amountText = _amountCtrl.text.trim();

    if (target.isEmpty || amountText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Veuillez remplir tous les champs')));
      return;
    }

    final montant = double.tryParse(amountText.replaceAll(',', ''));
    if (montant == null || montant <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Montant invalide')));
      return;
    }

    final type = _isPayer ? 'achat' : 'transfert';
    final data = <String, dynamic>{'montant': montant};
    if (_isPayer) {
      data['code_marchand'] = target;
    } else {
      data['numero_telephone'] = target;
    }

    // Call API
    final resp = await _txService.effectuerTransaction(_compte.numeroCompte, type, data);
    if (resp.success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Transaction réalisée avec succès'),
        backgroundColor: Colors.green,
      ));

      // Refresh account (solde and transactions)
      final api = await _compteService.getMonCompte();
      if (api.success && api.data != null) {
        final d = api.data!;
        // map transactions
        final txs = d.transactions.map((t) {
          return Transaction(
            id: t.reference,
            compteId: d.numeroCompte,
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

        setState(() {
          _compte = _compte.copyWith(solde: d.solde, transactions: txs);
        });
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: ${resp.message}')));
    }
  }

  Future<void> _refreshTransactions() async {
    try {
      final api = await _txService.getTransactions(_compte.numeroCompte);
      if (api.success && api.data != null) {
        final dlist = api.data!;
        final txs = dlist.map((t) {
          return Transaction(
            id: t.reference,
            compteId: _compte.numeroCompte,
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

        setState(() {
          _compte = _compte.copyWith(transactions: txs);
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur chargement historique: ${api.message}')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Erreur lors du chargement de l\'historique')));
    }
  }

  List<Widget> _buildTransactions(List<Transaction> txs) {
    final list = <Widget>[];
    final shown = txs.take(10).toList();
    if (shown.isEmpty) {
      list.add(const SizedBox(height: 8));
      list.add(Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Color(0xFF2A2A2A), borderRadius: BorderRadius.circular(8)),
        child: const Center(child: Text('Aucune transaction', style: TextStyle(color: Colors.white70))),
      ));
      return list;
    }

    for (var t in shown) {
      final isCredit = t.montant > 0;
      final amountText = '${isCredit ? '+' : '-'} ${_formatAmount(t.montant.abs())} CFA';
      list.add(Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: const Color(0xFF2A2A2A), borderRadius: BorderRadius.circular(8)),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: Colors.grey.shade800, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.receipt_long, color: Colors.white70),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.libelle ?? _typeToLabel(t.type), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(t.numeroDestinataire ?? t.reference, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(amountText, style: TextStyle(color: isCredit ? Colors.greenAccent : Colors.redAccent, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(_formatDate(t.dateTransaction), style: const TextStyle(color: Colors.white54, fontSize: 12)),
              ],
            ),
          ],
        ),
      ));
    }

    return list;
  }

  String _typeToLabel(String type) {
    switch (type) {
      case 'achat':
        return "Achat";
      case 'transfert':
        return "Transfert d'argent";
      default:
        return type;
    }
  }

  String _formatDate(String date) {
    try {
      final parsed = DateTime.parse(date);
      final dd = parsed.day.toString().padLeft(2, '0');
      final mm = parsed.month.toString().padLeft(2, '0');
      final hh = parsed.hour.toString().padLeft(2, '0');
      final min = parsed.minute.toString().padLeft(2, '0');
      return '$dd/$mm $hh:$min';
    } catch (_) {
      return date;
    }
  }
}
