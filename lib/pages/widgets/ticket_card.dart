import 'package:app_models/models.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sbccapp/core/design_system/src/theme_colors.dart';
import 'package:sbccapp/utils.dart';

class OrderCard extends StatelessWidget {
  final Ticket order;
  const OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      color: ThemeColors.themeBlue.withOpacity(0.05),
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push('/order-details/${order.uuid}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (order.orderProduct?.product != null)
                          _ProductInfo(product: order.orderProduct!.product, theme: theme),
                        const SizedBox(height: 8),
                        if (order.customer != null) _CustomerInfo(customer: order.customer!, theme: theme),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _OrderDateHeader(createdAt: order.createdAt, theme: theme),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _TypeLabel(type: order.type, theme: theme),
                          const SizedBox(width: 8),
                          _StateLabel(state: order.state, theme: theme),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderDateHeader extends StatelessWidget {
  final DateTime createdAt;
  final ThemeData theme;
  const _OrderDateHeader({required this.createdAt, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          Utils.formatDateToLocalFromDateTime(createdAt),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.8),
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          Utils.formatTimeToLocalFromDateTime(createdAt),
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.6)),
        ),
      ],
    );
  }
}

class _ProductInfo extends StatelessWidget {
  final Product product;
  final ThemeData theme;
  const _ProductInfo({required this.product, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.inventory_2, size: 16, color: ThemeColors.themeBlue),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            product.name,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

class _CustomerInfo extends StatelessWidget {
  final Customer customer;
  final ThemeData theme;
  const _CustomerInfo({required this.customer, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.person_outline, size: 16, color: theme.colorScheme.secondary),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                customer.name,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                customer.phoneNumber,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.7)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TypeLabel extends StatelessWidget {
  final String type;
  final ThemeData theme;
  const _TypeLabel({required this.type, required this.theme});

  @override
  Widget build(BuildContext context) {
    final textColor = ThemeColors.themeBlue;
    final backgroundColor = textColor.withOpacity(0.1);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: textColor.withOpacity(0.3), width: 1),
      ),
      child: Text(type, style: TextStyle(color: textColor, fontWeight: FontWeight.w600, fontSize: 11)),
    );
  }
}

class _StateLabel extends StatelessWidget {
  final TicketState state;
  final ThemeData theme;
  const _StateLabel({required this.state, required this.theme});

  @override
  Widget build(BuildContext context) {
    final textColor = ThemeColors.themeBlue;
    final backgroundColor = textColor.withOpacity(0.1);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: textColor.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 4, height: 4, decoration: BoxDecoration(color: textColor, shape: BoxShape.circle)),
          const SizedBox(width: 4),
          Text(state.displayName, style: TextStyle(color: textColor, fontWeight: FontWeight.w600, fontSize: 11)),
        ],
      ),
    );
  }
}
