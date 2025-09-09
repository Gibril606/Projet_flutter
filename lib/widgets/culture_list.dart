import 'package:agricalc/models/culture.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
// Liste des cultures avec leurs détails financiers
class CultureListItem extends StatelessWidget {
  final Culture culture;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

   CultureListItem({
    Key? key,
    required this.culture,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

  // Formater les nombres avec séparateurs de milliers
  final NumberFormat numberFormat = NumberFormat.decimalPattern('fr_FR');

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  culture.nom,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, size: 20),
                      onPressed: onEdit,
                      color: Colors.blue,
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, size: 20),
                      onPressed: onDelete,
                      color: Colors.red,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildInfoItem('Surface', '${numberFormat.format(culture.surface)} ha'),
                const SizedBox(width: 15),
                _buildInfoItem('Rendement', '${numberFormat.format(culture.rendement)} kg/ha'),
                const SizedBox(width: 15),
                _buildInfoItem('Prix', '${numberFormat.format(culture.prixVente)} FCFA/kg'),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildAmountItem('Coût total', culture.coutTotal),
                _buildAmountItem('Recette', culture.recette),
                _buildAmountItem('Marge brute', culture.margeBrute, isMargin: true),
              ],
            ),
            if (culture.couts.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                'Détail des coûts:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              ...culture.couts.map((cout) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Text(
                  '• ${cout.type}: ${numberFormat.format(cout.montant)} FCFA',
                  style: const TextStyle(fontSize: 14),
                ),
              )).toList(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildAmountItem(String label, double amount, {bool isMargin = false}) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        Text(
          '${numberFormat.format(amount)} FCFA',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: isMargin
                ? amount >= 0
                    ? Colors.green
                    : Colors.red
                : Colors.black,
          ),
        ),
        if (isMargin) ...[
          const SizedBox(height: 4),
          Text(
            '(${numberFormat.format(culture.margePourcentage)}%)',
            style: TextStyle(
              fontSize: 12,
              color: amount >= 0 ? Colors.green : Colors.red,
            ),
          ),
        ],
      ],
    );
  }
}
