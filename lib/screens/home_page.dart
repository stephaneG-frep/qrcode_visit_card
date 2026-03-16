import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:qrcode_visit_card/models/contact_model.dart';
import 'package:qrcode_visit_card/screens/qr_view_page.dart';
import 'package:qrcode_visit_card/utils/validators.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _adresseController = TextEditingController();
  final TextEditingController _telephoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _metierController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _dateNaissanceController = TextEditingController();

  DateTime? _selectedDate;
  bool _isGenerating = false;

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _adresseController.dispose();
    _telephoneController.dispose();
    _emailController.dispose();
    _metierController.dispose();
    _notesController.dispose();
    _dateNaissanceController.dispose();
    super.dispose();
  }

  void _updateDateDisplay() {
    // Cette méthode met à jour l'affichage de la date
  }

  // Sélectionner la date de naissance
  // Sélectionner la date de naissance
  Future<void> _selectDate(BuildContext context) async {
    final DateTime initialDate;

    // Définir une date initiale raisonnable (il y a 30 ans)
    final now = DateTime.now();
    initialDate = DateTime(now.year - 30, now.month, now.day);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      locale: const Locale('fr', 'FR'),
      initialEntryMode: DatePickerEntryMode.calendar,
      helpText: 'Sélectionnez votre date de naissance',
      cancelText: 'Annuler',
      confirmText: 'Valider',
      errorFormatText: 'Format invalide',
      errorInvalidText: 'Date hors limites',
      fieldLabelText: 'Date de naissance',
      fieldHintText: 'JJ/MM/AAAA',
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        // Mettre à jour le contrôleur avec la date formatée
        _dateNaissanceController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  // Effacer tous les champs
  void _clearAllFields() {
    setState(() {
      _nomController.clear();
      _prenomController.clear();
      _adresseController.clear();
      _telephoneController.clear();
      _emailController.clear();
      _metierController.clear();
      _notesController.clear();
      _dateNaissanceController.clear();
      _selectedDate = null;
    });
  }

  // Générer le contact et naviguer vers la page QR
  void _generateQRCode() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isGenerating = true;
      });

      final contact = Contact(
        nom: _nomController.text.trim(),
        prenom: _prenomController.text.trim(),
        dateNaissance: _selectedDate,
        adresse: _adresseController.text.trim(),
        telephone: _telephoneController.text.trim(),
        email: _emailController.text.trim(),
        metier: _metierController.text.trim(),
        notes: _notesController.text.trim(),
      );

      // Simulation d'un délai pour l'animation
      Future.delayed(const Duration(milliseconds: 500), () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => QRViewPage(contact: contact),
          ),
        ).then((_) {
          setState(() {
            _isGenerating = false;
          });
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Créer une Carte de Visite'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AboutPage(),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // En-tête
              _buildHeader(),
              const SizedBox(height: 24),

              // Formulaire
              _buildForm(),

              // Boutons d'action
              const SizedBox(height: 32),
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Icon(
          Icons.contact_page,
          size: 64,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 16),
        Text(
          'Informations Personnelles',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Remplissez tous les champs pour générer votre QR Code',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildForm() {
    return Column(
      children: [
        // Nom et Prénom
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _nomController,
                decoration: const InputDecoration(
                  labelText: 'Nom *',
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) =>
                    Validators.validateRequired(value, 'nom'),
                textInputAction: TextInputAction.next,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: _prenomController,
                decoration: const InputDecoration(
                  labelText: 'Prénom *',
                ),
                validator: (value) =>
                    Validators.validateRequired(value, 'prénom'),
                textInputAction: TextInputAction.next,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Date de naissance
        TextFormField(
          controller: _dateNaissanceController,
          decoration: InputDecoration(
            labelText: 'Date de naissance',
            prefixIcon: const Icon(Icons.cake),
            suffixIcon: IconButton(
              icon: const Icon(Icons.calendar_today),
              onPressed: () => _selectDate(context),
            ),
            hintText: 'JJ/MM/AAAA',
          ),
          readOnly: true, // Empêche la saisie clavier
          onTap: () => _selectDate(context), // Ouvre le sélecteur de date au tap
        ),
        const SizedBox(height: 16),

        // Adresse
        TextFormField(
          controller: _adresseController,
          decoration: const InputDecoration(
            labelText: 'Adresse',
            prefixIcon: Icon(Icons.location_on),
          ),
          maxLines: 2,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),

        // Téléphone
        TextFormField(
          controller: _telephoneController,
          decoration: const InputDecoration(
            labelText: 'Téléphone *',
            prefixIcon: Icon(Icons.phone),
            hintText: '06 12 34 56 78',
          ),
          keyboardType: TextInputType.phone,
          validator: Validators.validatePhone,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
          ],
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),

        // Email
        TextFormField(
          controller: _emailController,
          decoration: const InputDecoration(
            labelText: 'Email',
            prefixIcon: Icon(Icons.email),
            hintText: 'exemple@email.com',
          ),
          keyboardType: TextInputType.emailAddress,
          validator: Validators.validateEmail,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),

        // Métier
        TextFormField(
          controller: _metierController,
          decoration: const InputDecoration(
            labelText: 'Métier/Profession',
            prefixIcon: Icon(Icons.work),
          ),
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),

        // Notes
        TextFormField(
          controller: _notesController,
          decoration: const InputDecoration(
            labelText: 'Notes supplémentaires',
            prefixIcon: Icon(Icons.note),
            alignLabelWithHint: true,
          ),
          maxLines: 5,
          minLines: 3,
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        ElevatedButton(
          onPressed: _isGenerating ? null : _generateQRCode,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: _isGenerating
              ? const SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          )
              : const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.qr_code),
              SizedBox(width: 8),
              Text('Générer QR Code'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: _clearAllFields,
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.delete_outline),
              SizedBox(width: 8),
              Text('Effacer tout'),
            ],
          ),
        ),
      ],
    );
  }
}

// Page À propos
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('À propos'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Icon(
                      Icons.info,
                      size: 48,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'QR Code Carte de Visite',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Version 1.0.0',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Instructions d\'utilisation :',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildInstruction(
              '1. Remplissez tous les champs du formulaire',
              Icons.edit,
            ),
            _buildInstruction(
              '2. Cliquez sur "Générer QR Code"',
              Icons.qr_code,
            ),
            _buildInstruction(
              '3. Partagez votre QR Code ou envoyez-le par email',
              Icons.share,
            ),
            _buildInstruction(
              '4. Scannez le QR Code pour récupérer les informations',
              Icons.qr_code_scanner,
            ),
            const SizedBox(height: 32),
            const Text(
              'Informations de sécurité :',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '• Les données sont encodées localement dans le QR Code\n'
                  '• Aucune donnée n\'est envoyée sur nos serveurs\n'
                  '• Les informations sensibles sont masquées partiellement\n'
                  '• Le QR Code contient uniquement les informations que vous fournissez',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstruction(String text, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: Colors.indigoAccent,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}