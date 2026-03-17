import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sopstudie/logic/theme_provider.dart';
import 'package:sopstudie/app/routes.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _userName = "Sopkoutie cyrille";
  String _userEmail = "etudiant@sopstudie.fr";
  String _userSchool = "Université Marie-Louis-Pasteur";
  String _userField = "Master Produits Multimedia";
  String? _photoPath;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _userName = prefs.getString('userName') ?? "Sopkoutie cyrille";
        _userEmail = prefs.getString('userEmail') ?? "etudiant@sopstudie.fr";
        _userSchool = prefs.getString('userSchool') ?? "Université Marie-Louis-Pasteur";
        _userField = prefs.getString('userField') ?? "Master Produits Multimedia";
        _photoPath = prefs.getString('userPhoto');
      });
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userPhoto', pickedFile.path);
      setState(() => _photoPath = pickedFile.path);
    }
  }

  Future<void> _saveInfo(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
    _loadUserData();
  }

  Future<void> _deconnexion() async {
    final bool? confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: const Text("Déconnexion", style: TextStyle(fontWeight: FontWeight.w900)),
        content: const Text("Es-tu sûre de vouloir quitter SOPSTUDIE ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("ANNULER")),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text("QUITTER", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(Routes.splashScreen, (route) => false);
      }
    }
  }

  void _showEditDialog(String title, String key, String currentValue) {
    TextEditingController controller = TextEditingController(text: currentValue);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.cardTheme.color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: Text("Modifier $title", style: TextStyle(fontWeight: FontWeight.w900, color: cs.onSurface)),
        content: TextField(
          controller: controller,
          style: TextStyle(color: cs.onSurface),
          decoration: InputDecoration(
            hintText: "Entrez votre $title",
            filled: true,
            fillColor: cs.onSurface.withValues(alpha: 0.05),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("ANNULER")),
          ElevatedButton(
            onPressed: () {
              _saveInfo(key, controller.text.trim());
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: cs.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text("VALIDER", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            backgroundColor: cs.primary,
            elevation: 0,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [cs.primary, cs.primary.withValues(alpha: 0.7)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    _buildAvatar(cs.primary, cs),
                    const SizedBox(height: 15),
                    Text(_userName, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                    Text(_userEmail, style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13)),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionHeader("PARCOURS ACADÉMIQUE"),
                  const SizedBox(height: 15),
                  _buildProfileCard(context, [
                    _ProfileItem(Icons.school_rounded, "Établissement", _userSchool, () => _showEditDialog("l'établissement", "userSchool", _userSchool)),
                    _ProfileItem(Icons.auto_stories_rounded, "Filière / Master", _userField, () => _showEditDialog("la filière", "userField", _userField)),
                  ]),

                  const SizedBox(height: 35),
                  _sectionHeader("APPARENCE"),
                  const SizedBox(height: 15),
                  _buildProfileCard(context, [
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: cs.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                        child: Icon(themeProvider.isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded, color: cs.primary, size: 20),
                      ),
                      title: Text("Mode Sombre", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: cs.onSurface)),
                      trailing: Switch(
                        value: themeProvider.isDarkMode,
                        onChanged: (val) => themeProvider.toggleTheme(),
                        activeThumbColor: cs.primary, // FIX : Utilisation du nouveau paramètre
                        activeTrackColor: cs.primary.withValues(alpha: 0.3),
                      ),
                    ),
                  ]),

                  const SizedBox(height: 35),
                  _sectionHeader("COMPTE"),
                  const SizedBox(height: 15),
                  _buildProfileCard(context, [
                    _ProfileItem(Icons.email_outlined, "Email", _userEmail, () => _showEditDialog("l'email", "userEmail", _userEmail)),
                    _ProfileItem(Icons.translate_rounded, "Langue", "Français", null),
                  ]),

                  const SizedBox(height: 50),

                  // FIX : Remplacement de iconStyleFrom par styleFrom
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _deconnexion,
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text("SE DÉCONNECTER", style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.redAccent,
                        side: const BorderSide(color: Colors.redAccent, width: 1.5),
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 120),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(Color color, ColorScheme cs) {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(color: cs.surface, shape: BoxShape.circle),
          child: CircleAvatar(
            radius: 55,
            backgroundColor: color.withValues(alpha: 0.2),
            backgroundImage: _photoPath != null ? FileImage(File(_photoPath!)) : null,
            child: _photoPath == null ? const Icon(Icons.person_rounded, size: 50, color: Colors.white) : null,
          ),
        ),
        GestureDetector(
          onTap: _pickImage,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: cs.surface, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10)]),
            child: Icon(Icons.camera_alt_rounded, color: color, size: 18),
          ),
        ),
      ],
    );
  }

  Widget _sectionHeader(String title) {
    return Text(title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.5));
  }

  Widget _buildProfileCard(BuildContext context, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Column(children: children),
    );
  }
}

class _ProfileItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final VoidCallback? onTap;

  const _ProfileItem(this.icon, this.title, this.value, this.onTap);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: cs.primary.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: cs.primary, size: 20),
      ),
      title: Text(title, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 10, fontWeight: FontWeight.bold)),
      subtitle: Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: cs.onSurface)),
      trailing: onTap != null ? Icon(Icons.edit_outlined, size: 18, color: cs.onSurfaceVariant) : null,
    );
  }
}