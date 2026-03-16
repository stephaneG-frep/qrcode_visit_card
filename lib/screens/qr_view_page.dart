import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:qrcode_visit_card/models/contact_model.dart';


// Supprimez l'import de image_gallery_saver
// import 'package:image_gallery_saver/image_gallery_saver.dart';

class QRViewPage extends StatefulWidget {
  final Contact contact;

  const QRViewPage({super.key, required this.contact});

  @override
  State<QRViewPage> createState() => _QRViewPageState();
}

class _QRViewPageState extends State<QRViewPage> {
  final GlobalKey _qrKey = GlobalKey();
  bool _isSaving = false;
  bool _isSharing = false;

  // Sauvegarder le QR Code dans le dossier de l'application
  Future<void> _saveQRCode() async {
    setState(() {
      _isSaving = true;
    });

    try {
      // Pour Android 10+, on utilise le dossier Documents
      final status = await Permission.storage.request();
      if (!status.isGranted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Permission de stockage requise'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Capturer le QR Code
      final boundary =
      _qrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3.0); // Augmenter la qualité
      final byteData = await image.toByteData(format: ImageByteFormat.png);
      final buffer = byteData!.buffer.asUint8List();

      // Obtenir le dossier Documents
      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'qrcode_${widget.contact.nom}_${widget.contact.prenom}_${DateTime.now().millisecondsSinceEpoch}.png';
      final filePath = '${directory.path}/$fileName';
      final file = File(filePath);

      // Sauvegarder le fichier
      await file.writeAsBytes(buffer);

      // Pour iOS, on peut utiliser le partage pour sauvegarder dans les photos
      if (Platform.isIOS) {
        await Share.shareXFiles(
          [XFile(filePath)],
          text: 'Sauvegarder dans vos photos',
        );
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('QR Code sauvegardé dans: ${directory.path}'),
          backgroundColor: Theme.of(context).colorScheme.primary,
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  // Partager le QR Code
  Future<void> _shareQRCode() async {
    setState(() {
      _isSharing = true;
    });

    try {
      final boundary =
      _qrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ImageByteFormat.png);
      final buffer = byteData!.buffer.asUint8List();

      // Créer un fichier temporaire
      final tempDir = await getTemporaryDirectory();
      final fileName = 'qrcode_${widget.contact.nom}_${widget.contact.prenom}.png';
      final filePath = '${tempDir.path}/$fileName';
      final file = File(filePath);
      await file.writeAsBytes(buffer);

      // Partager le fichier
      await Share.shareXFiles(
        [XFile(filePath)],
        text: 'QR Code de ${widget.contact.prenom} ${widget.contact.nom}',
        subject: 'QR Code Carte de Visite',
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur de partage: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isSharing = false;
      });
    }
  }

  // Envoyer par email (version améliorée)
  Future<void> _sendByEmail() async {
    final contact = widget.contact;
    final subject =
        'QR Code de carte de visite - ${contact.nom} ${contact.prenom}';

    // Préparer le corps du message
    final body = '''
Carte de Visite - ${contact.prenom} ${contact.nom}

INFORMATIONS :
• Nom : ${contact.nom}
• Prénom : ${contact.prenom}
• Date de naissance : ${contact.formattedDateNaissance}
• Adresse : ${contact.adresse}
• Téléphone : ${contact.telephone}
• Email : ${contact.email}
• Métier : ${contact.metier}
${contact.notes.isNotEmpty ? '• Notes : ${contact.notes}\n' : ''}
Ce QR Code a été généré le ${contact.timestamp.toLocal().toString().split(' ')[0]}.

---
Généré avec QR Code Carte de Visite App
''';

    final emailUri = Uri(
      scheme: 'mailto',
      path: '',
      queryParameters: {
        'subject': subject,
        'body': body,
      },
    ).toString();

    final encodedUri = Uri.encodeFull(emailUri);

    if (await canLaunchUrl(Uri.parse(encodedUri))) {
      await launchUrl(Uri.parse(encodedUri));
    } else {
      // Alternative : copier les informations dans le presse-papier
      await Clipboard.setData(ClipboardData(text: body));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aucune application email trouvée. Les informations ont été copiées dans le presse-papier.'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final contact = widget.contact;
    final jsonData = contact.toJsonString();

    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Code Généré'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.email),
            onPressed: _sendByEmail,
            tooltip: 'Envoyer par email',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Carte d'information
            _buildInfoCard(contact),

            const SizedBox(height: 32),

            // QR Code
            _buildQRCodeCard(jsonData),

            const SizedBox(height: 32),

            // Boutons d'action
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(Contact contact) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.person,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${contact.prenom} ${contact.nom}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow('📅 Date de naissance', contact.formattedDateNaissance),
            _buildInfoRow('📍 Adresse', contact.adresse),
            _buildInfoRow('📞 Téléphone', contact.maskedTelephone),
            _buildInfoRow('📧 Email', contact.maskedEmail),
            _buildInfoRow('💼 Métier', contact.metier),
            if (contact.notes.isNotEmpty)
              _buildInfoRow('📝 Notes', contact.notes),
            const SizedBox(height: 8),
            Text(
              'Généré le ${contact.timestamp.toLocal().toString().split(' ')[0]} à '
                  '${contact.timestamp.toLocal().toString().split(' ')[1].substring(0, 5)}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value.isEmpty ? 'Non renseigné' : value,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQRCodeCard(String jsonData) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text(
              'QR Code',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            RepaintBoundary(
              key: _qrKey,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: QrImageView(
                  data: jsonData,
                  version: QrVersions.auto,
                  size: 200,
                  backgroundColor: Colors.white,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: Color(0xFF1E88E5),
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: Color(0xFF333333),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Scannez ce QR Code pour récupérer les informations',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Contient : ${jsonData.length} caractères',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        ElevatedButton.icon(
          onPressed: _isSaving ? null : _saveQRCode,
          icon: _isSaving
              ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          )
              : const Icon(Icons.save),
          label: Text(_isSaving ? 'Sauvegarde...' : 'Sauvegarder QR Code'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _isSharing ? null : _shareQRCode,
          icon: _isSharing
              ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
            ),
          )
              : const Icon(Icons.share),
          label: Text(_isSharing ? 'Partage...' : 'Partager QR Code'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.edit),
          label: const Text('Modifier les informations'),
        ),
      ],
    );
  }
}