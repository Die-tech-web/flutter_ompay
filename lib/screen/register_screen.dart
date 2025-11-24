import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/register_cubit.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomCtrl = TextEditingController(text: 'Fatou');
  final _prenomCtrl = TextEditingController(text: 'Fall');
  final _emailCtrl = TextEditingController(text: 'dieniang@esp.sn');
  final _phoneCtrl = TextEditingController(text: '779999999');
  final _pinCtrl = TextEditingController(text: '1234');

  @override
  void dispose() {
    _nomCtrl.dispose();
    _prenomCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inscription'), backgroundColor: Colors.orange),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: BlocConsumer<RegisterCubit, RegisterState>(
          listener: (context, state) {
            if (state.success) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Inscription réussie')));
              Navigator.pop(context);
            } else if (state.error != null) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.error!)));
            }
          },
          builder: (context, state) {
            return Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    TextFormField(controller: _nomCtrl, decoration: const InputDecoration(labelText: 'Nom'), validator: (v) => (v==null||v.isEmpty)?'Requis':null),
                    const SizedBox(height: 8),
                    TextFormField(controller: _prenomCtrl, decoration: const InputDecoration(labelText: 'Prénom'), validator: (v) => (v==null||v.isEmpty)?'Requis':null),
                    const SizedBox(height: 8),
                    TextFormField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'Email'), keyboardType: TextInputType.emailAddress),
                    const SizedBox(height: 8),
                    TextFormField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'Téléphone'), keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly], validator: (v) => (v==null||v.isEmpty)?'Requis':null),
                    const SizedBox(height: 8),
                    TextFormField(controller: _pinCtrl, decoration: const InputDecoration(labelText: 'Code PIN'), obscureText: true, keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly], validator: (v) => (v==null||v.isEmpty)?'Requis':null),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: state.loading
                          ? null
                          : () {
                              if (_formKey.currentState!.validate()) {
                                context.read<RegisterCubit>().register(phone: _phoneCtrl.text.trim(), pin: _pinCtrl.text.trim(), nom: _nomCtrl.text.trim(), prenom: _prenomCtrl.text.trim(), email: _emailCtrl.text.trim());
                              }
                            },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24)),
                      child: state.loading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('Créer un compte'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
