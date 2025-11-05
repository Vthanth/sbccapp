import 'dart:convert';

import 'package:app_models/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';
import 'package:sbccapp/core/design_system/src/theme_colors.dart';
import 'package:sbccapp/core/design_system/src/theme_fonts.dart';
import 'package:sbccapp/core/service_locator.dart';
import 'package:sbccapp/pages/side_drawer.dart';
import 'package:sbccapp/shared_widgets/theme_button.dart';
import 'package:sbccapp/stores/order_details.store.dart';
import 'package:sbccapp/utils.dart';

class OrderDetailsPage extends StatefulWidget {
  final String ticketUuid;
  const OrderDetailsPage({super.key, required this.ticketUuid});

  @override
  State<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage> {
  final _store = locator<OrderDetailsStore>();
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _store.loadTicketDetails(widget.ticketUuid);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: ThemeColors.primarySand,
      appBar: _OrderDetailsAppBar(onBackPressed: () => context.pop()),
      drawer: const SideDrawer(isHomeSelected: false),
      body: Observer(
        builder: (_) {
          return _store.ticket.maybeWhen(
            (ticket) => _TicketDetailsContent(
              ticket: ticket,
              onStartDelivery: () {
                _store.startDeliveryTicket(context: context, ticketUuid: ticket.uuid);
              },
              onEndDelivery: (deliveryChallanData) {
                _store.endDeliveryTicket(
                  context: context,
                  ticketUuid: ticket.uuid,
                  deliveryChallanData: deliveryChallanData,
                );
              },
              onStartService: () {
                _store.startServiceTicket(context: context, ticketUuid: ticket.uuid);
              },
              onEndService: (serviceChallanData) {
                _store.endServiceTicket(
                  context: context,
                  ticketUuid: ticket.uuid,
                  serviceChallanData: serviceChallanData,
                );
              },
              isUpdatingTicket: _store.isUpdatingTicket,
            ),
            loading: () => const _LoadingView(),
            error: (error, stackTrace) => _ErrorView(error: error.toString()),
            orElse: () => const _EmptyStateView(),
          );
        },
      ),
    );
  }
}

/// Custom AppBar for order details
class _OrderDetailsAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onBackPressed;

  const _OrderDetailsAppBar({required this.onBackPressed});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: ThemeColors.themeBlue,
      foregroundColor: ThemeColors.white,
      elevation: 0,
      leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: onBackPressed),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Ticket Details', style: ThemeFonts.text16Bold(textColor: ThemeColors.white)),
          Text('View and manage ticket', style: ThemeFonts.text12(textColor: ThemeColors.white.withOpacity(0.8))),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

/// Main content area for ticket details
class _TicketDetailsContent extends StatelessWidget {
  final Ticket ticket;
  final VoidCallback onStartDelivery;
  final VoidCallback onStartService;
  final Function(DeliveryChallanData) onEndDelivery;
  final Function(ServiceChallanData) onEndService;
  final bool isUpdatingTicket;

  const _TicketDetailsContent({
    required this.ticket,
    required this.onStartDelivery,
    required this.onStartService,
    required this.onEndDelivery,
    required this.onEndService,
    required this.isUpdatingTicket,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Header Section
          _TicketHeaderCard(ticket: ticket),
          const SizedBox(height: 16),

          // Customer Section
          if (ticket.customer != null) ...[_CustomerInfoCard(customer: ticket.customer!), const SizedBox(height: 16)],

          if (ticket.orderProduct != null) ...[
            // Product Section
            _ProductInfoCard(orderProduct: ticket.orderProduct!),
            const SizedBox(height: 16),
          ],

          // Ticket Info Section
          _TicketInfoCard(ticket: ticket),

          // Action Button
          if (ticket.state == TicketState.start || ticket.state == TicketState.inProgress) ...[
            const SizedBox(height: 24),
            _ActionButton(
              ticket: ticket,
              isUpdatingTicket: isUpdatingTicket,
              onStartDelivery: onStartDelivery,
              onEndDelivery: onEndDelivery,
              onStartService: onStartService,
              onEndService: onEndService,
            ),
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

/// Ticket header card with modern design
class _TicketHeaderCard extends StatelessWidget {
  final Ticket ticket;

  const _TicketHeaderCard({required this.ticket});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ThemeColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: ThemeColors.opacitiesBlack10, blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product and Customer Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _InfoRowWithIcon(
                        icon: Icons.inventory_2_outlined,
                        label: 'Product',
                        value: ticket.orderProduct?.product.name ?? '',
                        iconColor: ThemeColors.themeBlue,
                      ),
                      const SizedBox(height: 12),
                      _InfoRowWithIcon(
                        icon: Icons.person_outline,
                        label: 'Customer',
                        value: ticket.customer?.name ?? '',
                        iconColor: ThemeColors.themeBlue,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                _StatusBadges(ticket: ticket),
              ],
            ),

            // Time Information
            if (ticket.start != null || ticket.end != null) ...[
              const SizedBox(height: 20),
              const _Divider(),
              const SizedBox(height: 16),
              _TimeInfoRow(ticket: ticket),
            ],
          ],
        ),
      ),
    );
  }
}

/// Status badges for ticket type and state
class _StatusBadges extends StatelessWidget {
  final Ticket ticket;

  const _StatusBadges({required this.ticket});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _StatusBadge(text: ticket.type),
            const SizedBox(width: 8),
            _StatusBadge(text: ticket.state.displayName),
          ],
        ),
        const SizedBox(height: 8),
        _OrderDateHeader(createdAt: ticket.createdAt),
      ],
    );
  }
}

/// Individual status badge
class _StatusBadge extends StatelessWidget {
  final String text;

  const _StatusBadge({required this.text});

  @override
  Widget build(BuildContext context) {
    final textColor = ThemeColors.themeBlue;
    final backgroundColor = textColor.withOpacity(0.1);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: textColor.withOpacity(0.3)),
      ),
      child: Text(text, style: ThemeFonts.text12Bold(textColor: textColor)),
    );
  }
}

/// Order date header
class _OrderDateHeader extends StatelessWidget {
  final DateTime createdAt;

  const _OrderDateHeader({required this.createdAt});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          Utils.formatDateToLocalFromDateTime(createdAt),
          style: ThemeFonts.text12Bold(textColor: ThemeColors.midGrey),
        ),
        Text(Utils.formatTimeToLocalFromDateTime(createdAt), style: ThemeFonts.text12(textColor: ThemeColors.midGrey)),
      ],
    );
  }
}

/// Time information row
class _TimeInfoRow extends StatelessWidget {
  final Ticket ticket;

  const _TimeInfoRow({required this.ticket});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (ticket.start != null) ...[
          Expanded(
            child: _TimeInfoItem(
              label: 'Start Time',
              time: Utils.formatDateTimeToLocalFromDateTime(ticket.start!),
              icon: Icons.play_circle_outline,
              color: ThemeColors.themeBlue,
            ),
          ),
        ],
        if (ticket.start != null && ticket.end != null) ...[const SizedBox(width: 16)],
        if (ticket.end != null) ...[
          Expanded(
            child: _TimeInfoItem(
              label: 'End Time',
              time: Utils.formatDateTimeToLocalFromDateTime(ticket.end!),
              icon: Icons.stop_circle_outlined,
              color: ThemeColors.notificationRed,
            ),
          ),
        ],
      ],
    );
  }
}

/// Individual time info item
class _TimeInfoItem extends StatelessWidget {
  final String label;
  final String time;
  final IconData icon;
  final Color color;

  const _TimeInfoItem({required this.label, required this.time, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(label, style: ThemeFonts.text12(textColor: ThemeColors.midGrey)),
          ],
        ),
        const SizedBox(height: 4),
        Text(time, style: ThemeFonts.text14Bold(textColor: ThemeColors.primaryBlack)),
      ],
    );
  }
}

/// Customer information card
class _CustomerInfoCard extends StatelessWidget {
  final Customer customer;

  const _CustomerInfoCard({required this.customer});

  @override
  Widget build(BuildContext context) {
    return _InfoCard(
      title: 'Customer Information',
      icon: Icons.person_outline,
      iconColor: ThemeColors.themeBlue,
      children: [
        _InfoRow(label: 'Name', value: customer.name),
        _InfoRow(label: 'Company', value: customer.companyName),
        _InfoRow(label: 'Phone', value: customer.phoneNumber),
        _InfoRow(label: 'Email', value: customer.email),
        _InfoRow(label: 'Address', value: customer.address),
      ],
    );
  }
}

/// Product information card
class _ProductInfoCard extends StatelessWidget {
  final OrderProduct orderProduct;

  const _ProductInfoCard({required this.orderProduct});

  Map<String, dynamic> _parseConfigurations(String configJson) {
    try {
      return Map<String, dynamic>.from(json.decode(configJson));
    } catch (e) {
      return {};
    }
  }

  @override
  Widget build(BuildContext context) {
    final configurations = _parseConfigurations(orderProduct.configurations);

    return _InfoCard(
      title: 'Product Information',
      icon: Icons.inventory_2_outlined,
      iconColor: ThemeColors.themeBlue,
      children: [
        _InfoRow(label: 'Product', value: orderProduct.product.name),
        _InfoRow(label: 'Model', value: orderProduct.product.modelNumber),
        _InfoRow(label: 'Serial Number', value: orderProduct.serialNumber),
        if (configurations.isNotEmpty) ...[
          const SizedBox(height: 16),
          _ConfigurationsSection(configurations: configurations),
        ],
      ],
    );
  }
}

/// Configurations section
class _ConfigurationsSection extends StatelessWidget {
  final Map<String, dynamic> configurations;

  const _ConfigurationsSection({required this.configurations});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.settings_outlined, size: 16, color: ThemeColors.midGrey),
            const SizedBox(width: 6),
            Text('Configurations', style: ThemeFonts.text14Bold(textColor: ThemeColors.primaryBlack)),
          ],
        ),
        const SizedBox(height: 12),
        ...configurations.entries.map(
          (entry) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _InfoRow(label: entry.key, value: entry.value.toString()),
          ),
        ),
      ],
    );
  }
}

/// Ticket information card
class _TicketInfoCard extends StatelessWidget {
  final Ticket ticket;

  const _TicketInfoCard({required this.ticket});

  @override
  Widget build(BuildContext context) {
    return _InfoCard(
      title: 'Ticket Information',
      icon: Icons.receipt_outlined,
      iconColor: ThemeColors.themeBlue,
      children: [
        _InfoRow(label: 'UUID', value: ticket.uuid),
        _InfoRow(label: 'Created', value: Utils.formatDateTimeToLocalFromDateTime(ticket.createdAt)),
        _InfoRow(label: 'Updated', value: Utils.formatDateTimeToLocalFromDateTime(ticket.updatedAt)),
        if (ticket.start != null) ...[
          _InfoRow(label: 'Start Time', value: Utils.formatDateTimeToLocalFromDateTime(ticket.start!)),
        ],
        if (ticket.end != null) ...[
          _InfoRow(label: 'End Time', value: Utils.formatDateTimeToLocalFromDateTime(ticket.end!)),
        ],
      ],
    );
  }
}

/// Reusable info card widget
class _InfoCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final List<Widget> children;

  const _InfoCard({required this.title, required this.icon, required this.iconColor, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ThemeColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: ThemeColors.opacitiesBlack10, blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: iconColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                  child: Icon(icon, size: 20, color: iconColor),
                ),
                const SizedBox(width: 12),
                Text(title, style: ThemeFonts.text16Bold(textColor: ThemeColors.primaryBlack)),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Info row with icon
class _InfoRowWithIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;

  const _InfoRowWithIcon({required this.icon, required this.label, required this.value, required this.iconColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: ThemeFonts.text12(textColor: ThemeColors.midGrey)),
              Text(value, style: ThemeFonts.text14Bold(textColor: ThemeColors.primaryBlack)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Action button for ticket operations
class _ActionButton extends StatelessWidget {
  final Ticket ticket;
  final bool isUpdatingTicket;
  final VoidCallback onStartDelivery;
  final VoidCallback onStartService;
  final Function(DeliveryChallanData) onEndDelivery;
  final Function(ServiceChallanData) onEndService;

  const _ActionButton({
    required this.ticket,
    required this.isUpdatingTicket,
    required this.onStartDelivery,
    required this.onStartService,
    required this.onEndDelivery,
    required this.onEndService,
  });

  @override
  Widget build(BuildContext context) {
    return ThemeButton(
      text: ticket.state == TicketState.start ? 'Start' : 'End',
      onPressed:
          isUpdatingTicket
              ? null
              : () async {
                if (ticket.type.toLowerCase() == 'service') {
                  if (ticket.state == TicketState.start) {
                    onStartService();
                  } else {
                    final challanData = await context.push<ServiceChallanData>('/service-challan/${ticket.uuid}');
                    if (challanData != null) {
                      onEndService(challanData);
                    }
                  }
                } else {
                  if (ticket.state == TicketState.start) {
                    onStartDelivery();
                  } else {
                    final challanData = await context.push<DeliveryChallanData>('/delivery-challan/${ticket.uuid}');
                    if (challanData != null) {
                      onEndDelivery(challanData);
                    }
                  }
                }
              },
      isLoading: isUpdatingTicket,
      leadingIcon: ticket.state == TicketState.start ? Icons.play_arrow : Icons.stop,
    );
  }
}

/// Loading view
class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: ThemeColors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: ThemeColors.themeBlue.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 8)),
              ],
            ),
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(ThemeColors.themeBlue),
              strokeWidth: 3,
            ),
          ),
          const SizedBox(height: 16),
          Text('Loading ticket details...', style: ThemeFonts.text14(textColor: ThemeColors.midGrey)),
        ],
      ),
    );
  }
}

/// Error view
class _ErrorView extends StatelessWidget {
  final String error;

  const _ErrorView({required this.error});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: ThemeColors.notificationRed.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(Icons.error_outline, size: 48, color: ThemeColors.notificationRed),
            ),
            const SizedBox(height: 24),
            Text(
              'Error Loading Ticket',
              style: ThemeFonts.text20Bold(textColor: ThemeColors.primaryBlack),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(error, style: ThemeFonts.text14(textColor: ThemeColors.midGrey), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

/// Empty state view
class _EmptyStateView extends StatelessWidget {
  const _EmptyStateView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: ThemeColors.lightGrey.withOpacity(0.3), shape: BoxShape.circle),
              child: Icon(Icons.receipt_outlined, size: 48, color: ThemeColors.midGrey),
            ),
            const SizedBox(height: 24),
            Text(
              'No Ticket Found',
              style: ThemeFonts.text20Bold(textColor: ThemeColors.primaryBlack),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'The requested ticket could not be found or has been removed.',
              style: ThemeFonts.text14(textColor: ThemeColors.midGrey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom divider
class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.transparent, ThemeColors.lightGrey, Colors.transparent]),
      ),
    );
  }
}

/// Info row widget
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 100, child: Text(label, style: ThemeFonts.text12(textColor: ThemeColors.midGrey))),
          Expanded(child: Text(value, style: ThemeFonts.text14(textColor: ThemeColors.primaryBlack))),
        ],
      ),
    );
  }
}
