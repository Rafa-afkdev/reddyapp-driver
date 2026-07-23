import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class DocumentsPage extends StatelessWidget {
  const DocumentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.fondoApp,
      appBar: AppBar(
        title: const Text('Documentos'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildInfoCard(),
          const SizedBox(height: 24),
          const Text(
            'TUS DOCUMENTOS',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.grisTexto, letterSpacing: 1.2),
          ),
          const SizedBox(height: 12),
          _DocumentItem(
            title: 'Licencia de Conducir',
            expiryDate: 'Expira: 12/12/2026',
            status: 'Verificado',
            statusColor: AppTheme.verdeOnline,
            icon: Icons.badge_outlined,
          ),
          _DocumentItem(
            title: 'SOAT Vigente',
            expiryDate: 'Expira: 05/08/2024',
            status: 'Por vencer',
            statusColor: AppTheme.amarilloAlerta,
            icon: Icons.security_outlined,
          ),
          _DocumentItem(
            title: 'Antecedentes Penales',
            expiryDate: 'Expira: 20/10/2024',
            status: 'En revisión',
            statusColor: AppTheme.naranjaAccento,
            icon: Icons.assignment_ind_outlined,
          ),
          _DocumentItem(
            title: 'Tarjeta de Propiedad',
            expiryDate: 'Cargado el 01/01/2024',
            status: 'Verificado',
            statusColor: AppTheme.verdeOnline,
            icon: Icons.credit_card_outlined,
          ),
          const SizedBox(height: 32),
          _buildUploadSection(),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.rojoPrimario.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.rojoPrimario.withOpacity(0.1)),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline_rounded, color: AppTheme.rojoPrimario, size: 24),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Mantén tus documentos actualizados para evitar la suspensión de tu cuenta.',
              style: TextStyle(fontSize: 13, color: AppTheme.negroTexto, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.blanco,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.grisBorde),
      ),
      child: Column(
        children: [
          const Icon(Icons.cloud_upload_outlined, size: 48, color: AppTheme.grisTexto),
          const SizedBox(height: 12),
          const Text(
            '¿Nuevo documento?',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.negroTexto),
          ),
          const SizedBox(height: 4),
          const Text(
            'Sube una foto clara del documento',
            style: TextStyle(fontSize: 13, color: AppTheme.grisTexto),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppTheme.rojoPrimario),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Subir Documento', style: TextStyle(color: AppTheme.rojoPrimario, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}

class _DocumentItem extends StatelessWidget {
  final String title;
  final String expiryDate;
  final String status;
  final Color statusColor;
  final IconData icon;

  const _DocumentItem({
    required this.title,
    required this.expiryDate,
    required this.status,
    required this.statusColor,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.blanco,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x05000000), blurRadius: 10)],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.grisFondoIcono,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppTheme.negroTexto, size: 24),
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.negroTexto),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(expiryDate, style: const TextStyle(fontSize: 12, color: AppTheme.grisTexto)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  status,
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: statusColor),
                ),
              ),
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppTheme.grisTexto),
        onTap: () {},
      ),
    );
  }
}
