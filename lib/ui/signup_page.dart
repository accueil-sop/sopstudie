import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // INDISPENSABLE pour le Profil
import 'package:sopstudie/data/database/sopstudie_database.dart';
import 'package:sopstudie/app/routes.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();

  // Contrôleurs pour récupérer les saisies
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  final _etablissementController = TextEditingController();
  final _filiereController = TextEditingController();

  bool _isObscure = true;
  bool _isLoading = false;

  // LOGIQUE : Inscription + Transmission vers Profil
  Future<void> _handleSignUp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // 1. Enregistrement en base de données SQL
      await SopstudieDatabase.instance.registerUser(
        _nameController.text.trim(),
        _emailController.text.trim(),
        _passController.text,
      );

      // 2. TRANSMISSION : On stocke tout dans SharedPreferences pour ProfilePage
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userName', _nameController.text.trim());
      await prefs.setString('userEmail', _emailController.text.trim());
      await prefs.setString('userSchool', _etablissementController.text.trim());
      await prefs.setString('userField', _filiereController.text.trim());

      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Compte créé ! Vos infos sont enregistrées."),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        // On retourne à l'écran précédent (Login)
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      String errorMsg = e.toString().contains("UNIQUE")
          ? "Cet email est déjà utilisé."
          : "Erreur technique : ${e.toString()}";

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMsg), backgroundColor: Colors.redAccent, behavior: SnackBarBehavior.floating),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // On retire le resize pour éviter les débordements quand le clavier sort
      resizeToAvoidBottomInset: true,
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.deepPurple.shade900, Colors.deepPurple.shade500],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  const Icon(Icons.person_add_rounded, size: 80, color: Colors.white),
                  const SizedBox(height: 20),
                  const Text(
                    "REJOINDRE SOPSTUDIE",
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 2
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Champs de saisie optimisés
                  _buildInputField(_nameController, "Nom complet", Icons.person_outline),
                  const SizedBox(height: 18),
                  _buildInputField(_emailController, "Email", Icons.alternate_email, isEmail: true),
                  const SizedBox(height: 18),
                  _buildInputField(_etablissementController, "Université / Lycée", Icons.account_balance_rounded),
                  const SizedBox(height: 18),
                  _buildInputField(_filiereController, "Filière ou Classe", Icons.auto_stories_rounded),
                  const SizedBox(height: 18),

                  TextFormField(
                    controller: _passController,
                    obscureText: _isObscure,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                    validator: (v) => v!.length < 6 ? "Minimum 6 caractères" : null,
                    decoration: _inputStyle("Mot de passe", Icons.lock_outline).copyWith(
                      suffixIcon: IconButton(
                        icon: Icon(_isObscure ? Icons.visibility_off : Icons.visibility, color: Colors.white70),
                        onPressed: () => setState(() => _isObscure = !_isObscure),
                      ),
                    ),
                  ),

                  const SizedBox(height: 50),

                  _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Container(
                    decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 15, offset: const Offset(0, 5))
                        ]
                    ),
                    child: ElevatedButton(
                      onPressed: _handleSignUp,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.deepPurple.shade700,
                        minimumSize: const Size(double.infinity, 65),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        elevation: 0,
                      ),
                      child: const Text("CRÉER MON PROFIL", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                    ),
                  ),

                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Déjà inscrit ? Connectez-vous ici", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w500)),
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField(TextEditingController ctrl, String label, IconData icon, {bool isEmail = false}) {
    return TextFormField(
      controller: ctrl,
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      validator: (v) {
        if (v!.isEmpty) return "Champ requis";
        if (isEmail && !v.contains("@")) return "Format email incorrect";
        return null;
      },
      decoration: _inputStyle(label, icon),
    );
  }

  InputDecoration _inputStyle(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white70, fontSize: 13),
      prefixIcon: Icon(icon, color: Colors.white70, size: 22),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.1),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Colors.white24)
      ),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Colors.white, width: 1.5)
      ),
      errorStyle: const TextStyle(color: Colors.orangeAccent),
    );
  }
}