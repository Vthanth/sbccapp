import 'dart:io';

import 'package:app_models/models.dart';
import 'package:flutter/material.dart';
import 'package:sbccapp/core/design_system/src/theme_colors.dart';
import 'package:sbccapp/core/design_system/src/theme_fonts.dart';
import 'package:sbccapp/helper/challan_multi_image_uploader_helper.dart';
import 'package:sbccapp/pages/widgets/add_item_dialog.dart';
import 'package:sbccapp/pages/widgets/image_upload_section.dart';
import 'package:sbccapp/pages/widgets/items_section.dart';
import 'package:sbccapp/shared_widgets/theme_button.dart';
import 'package:sbccapp/shared_widgets/theme_text_field.dart';

class ServiceChallanPage extends StatefulWidget {
  final String ticketUuid;

  const ServiceChallanPage({super.key, required this.ticketUuid});

  @override
  State<ServiceChallanPage> createState() => _ServiceChallanPageState();
}

class _ServiceChallanPageState extends State<ServiceChallanPage> {
  final _serviceTypeController = TextEditingController();
  final _contactPersonNameController = TextEditingController();
  final _paymentTypeController = TextEditingController();
  final _paymentStatusController = TextEditingController();
  final _logController = TextEditingController();
  final _unitModelNumberController = TextEditingController();
  final _unitSrNoController = TextEditingController();
  final _serviceDescriptionController = TextEditingController();
  final _refrigerantController = TextEditingController();
  final _voltageController = TextEditingController();
  final _ampRController = TextEditingController();
  final _ampYController = TextEditingController();
  final _ampBController = TextEditingController();
  final _standingPressureController = TextEditingController();
  final _suctionPressureController = TextEditingController();
  final _dischargePressureController = TextEditingController();
  final _suctionTempController = TextEditingController();
  final _dischargeTempController = TextEditingController();
  final _exvOpeningController = TextEditingController();
  final _chilledWaterInController = TextEditingController();
  final _chilledWaterOutController = TextEditingController();
  final _waterTankTempController = TextEditingController();
  final _conWaterInController = TextEditingController();
  final _conWaterOutController = TextEditingController();
  final _cabinetTempController = TextEditingController();
  final _roomTempController = TextEditingController();
  final _roomSupplyAirTempController = TextEditingController();
  final _roomReturnAirTempController = TextEditingController();
  final _lpSettingController = TextEditingController();
  final _hpSettingController = TextEditingController();
  final _aftController = TextEditingController();
  final _thermostatSettingController = TextEditingController();

  ServiceChallanData? _challanData;
  String? _errorMessage;
  final List<Item> _items = [];
  final List<File> _images = [];
  bool _imagesUploaded = false;

  // Dropdown values
  String? _selectedServiceType;
  String? _selectedPaymentType;
  String? _selectedPaymentStatus;

  // Dropdown options
  final List<String> _serviceTypeOptions = ['Equipment Testing', 'Commissioning', 'Service Report'];
  final List<String> _paymentTypeOptions = ['Warranty', 'AMC', 'CAMC', 'Paid'];
  final List<String> _paymentStatusOptions = ['Pending', 'Paid'];

  @override
  void initState() {
    super.initState();
    _setupControllers();
  }

  void _setupControllers() {
    _contactPersonNameController.addListener(_updateChallanData);
    _logController.addListener(_updateChallanData);
    _unitModelNumberController.addListener(_updateChallanData);
    _unitSrNoController.addListener(_updateChallanData);
    _serviceDescriptionController.addListener(_updateChallanData);
    _refrigerantController.addListener(_updateChallanData);
    _voltageController.addListener(_updateChallanData);
    _ampRController.addListener(_updateChallanData);
    _ampYController.addListener(_updateChallanData);
    _ampBController.addListener(_updateChallanData);
    _standingPressureController.addListener(_updateChallanData);
    _suctionPressureController.addListener(_updateChallanData);
    _dischargePressureController.addListener(_updateChallanData);
    _suctionTempController.addListener(_updateChallanData);
    _dischargeTempController.addListener(_updateChallanData);
    _exvOpeningController.addListener(_updateChallanData);
    _chilledWaterInController.addListener(_updateChallanData);
    _chilledWaterOutController.addListener(_updateChallanData);
    _waterTankTempController.addListener(_updateChallanData);
    _conWaterInController.addListener(_updateChallanData);
    _conWaterOutController.addListener(_updateChallanData);
    _cabinetTempController.addListener(_updateChallanData);
    _roomTempController.addListener(_updateChallanData);
    _roomSupplyAirTempController.addListener(_updateChallanData);
    _roomReturnAirTempController.addListener(_updateChallanData);
    _lpSettingController.addListener(_updateChallanData);
    _hpSettingController.addListener(_updateChallanData);
    _aftController.addListener(_updateChallanData);
    _thermostatSettingController.addListener(_updateChallanData);
  }

  void _updateChallanData() {
    setState(() {
      _errorMessage = null;
      _challanData = ServiceChallanData(
        serviceType: _selectedServiceType?.toLowerCase().replaceAll(' ', '_'),
        contactPersonName: _contactPersonNameController.text,
        paymentType: _selectedPaymentType?.toLowerCase().replaceAll(' ', '_'),
        paymentStatus: _selectedPaymentStatus?.toLowerCase().replaceAll(' ', '_'),
        log: _logController.text,
        unitModelNumber: _unitModelNumberController.text,
        unitSrNo: _unitSrNoController.text,
        serviceDescription: _serviceDescriptionController.text,
        refrigerant: _refrigerantController.text,
        voltage: double.tryParse(_voltageController.text),
        ampR: double.tryParse(_ampRController.text),
        ampY: double.tryParse(_ampYController.text),
        ampB: double.tryParse(_ampBController.text),
        standingPressure: double.tryParse(_standingPressureController.text),
        suctionPressure: double.tryParse(_suctionPressureController.text),
        dischargePressure: double.tryParse(_dischargePressureController.text),
        suctionTemp: double.tryParse(_suctionTempController.text),
        dischargeTemp: double.tryParse(_dischargeTempController.text),
        exvOpening: double.tryParse(_exvOpeningController.text),
        chilledWaterIn: double.tryParse(_chilledWaterInController.text),
        chilledWaterOut: double.tryParse(_chilledWaterOutController.text),
        waterTankTemp: double.tryParse(_waterTankTempController.text),
        conWaterIn: double.tryParse(_conWaterInController.text),
        conWaterOut: double.tryParse(_conWaterOutController.text),
        cabinetTemp: double.tryParse(_cabinetTempController.text),
        roomTemp: double.tryParse(_roomTempController.text),
        roomSupplyAirTemp: double.tryParse(_roomSupplyAirTempController.text),
        roomReturnAirTemp: double.tryParse(_roomReturnAirTempController.text),
        lpSetting: double.tryParse(_lpSettingController.text),
        hpSetting: double.tryParse(_hpSettingController.text),
        aft: double.tryParse(_aftController.text),
        thermostatSetting: double.tryParse(_thermostatSettingController.text),
        items: _items,
      );
    });
  }

  Future<void> _showAddItemDialog() async {
    final item = await AddItemDialog.show(context);
    if (item != null) {
      setState(() => _items.add(item));
    }
  }

  bool _validateData() {
    if (_selectedServiceType == null) {
      setState(() => _errorMessage = 'Please select service type');
      return false;
    }
    if (_contactPersonNameController.text.isEmpty) {
      setState(() => _errorMessage = 'Please enter contact person name');
      return false;
    }
    if (_unitModelNumberController.text.isEmpty) {
      setState(() => _errorMessage = 'Please enter unit model number');
      return false;
    }
    if (_unitSrNoController.text.isEmpty) {
      setState(() => _errorMessage = 'Please enter unit serial number');
      return false;
    }
    return true;
  }

  Future<void> _uploadImages() async {
    await ChallanMultiImageUploaderHelper.uploadImages(
      context: context,
      images: _images,
      ticketUuid: widget.ticketUuid,
      onImagesUploaded: () {
        setState(() {
          _imagesUploaded = true;
        });
      },
    );
  }

  void _onSave() async {
    if (_validateData()) {
      if (_images.isNotEmpty) {
        await _uploadImages();
      }
      _challanData = ServiceChallanData(
        serviceType: _selectedServiceType?.toLowerCase().replaceAll(' ', '_'),
        contactPersonName: _contactPersonNameController.text,
        paymentType: _selectedPaymentType?.toLowerCase().replaceAll(' ', '_'),
        paymentStatus: _selectedPaymentStatus?.toLowerCase().replaceAll(' ', '_'),
        log: _logController.text,
        unitModelNumber: _unitModelNumberController.text,
        unitSrNo: _unitSrNoController.text,
        serviceDescription: _serviceDescriptionController.text,
        refrigerant: _refrigerantController.text,
        voltage: double.tryParse(_voltageController.text),
        ampR: double.tryParse(_ampRController.text),
        ampY: double.tryParse(_ampYController.text),
        ampB: double.tryParse(_ampBController.text),
        standingPressure: double.tryParse(_standingPressureController.text),
        suctionPressure: double.tryParse(_suctionPressureController.text),
        dischargePressure: double.tryParse(_dischargePressureController.text),
        suctionTemp: double.tryParse(_suctionTempController.text),
        dischargeTemp: double.tryParse(_dischargeTempController.text),
        exvOpening: double.tryParse(_exvOpeningController.text),
        chilledWaterIn: double.tryParse(_chilledWaterInController.text),
        chilledWaterOut: double.tryParse(_chilledWaterOutController.text),
        waterTankTemp: double.tryParse(_waterTankTempController.text),
        conWaterIn: double.tryParse(_conWaterInController.text),
        conWaterOut: double.tryParse(_conWaterOutController.text),
        cabinetTemp: double.tryParse(_cabinetTempController.text),
        roomTemp: double.tryParse(_roomTempController.text),
        roomSupplyAirTemp: double.tryParse(_roomSupplyAirTempController.text),
        roomReturnAirTemp: double.tryParse(_roomReturnAirTempController.text),
        lpSetting: double.tryParse(_lpSettingController.text),
        hpSetting: double.tryParse(_hpSettingController.text),
        aft: double.tryParse(_aftController.text),
        thermostatSetting: double.tryParse(_thermostatSettingController.text),
        items: _items,
      );
      Navigator.pop(context, _challanData);
    }
  }

  @override
  void dispose() {
    _serviceTypeController.dispose();
    _contactPersonNameController.dispose();
    _paymentTypeController.dispose();
    _paymentStatusController.dispose();
    _logController.dispose();
    _unitModelNumberController.dispose();
    _unitSrNoController.dispose();
    _serviceDescriptionController.dispose();
    _refrigerantController.dispose();
    _voltageController.dispose();
    _ampRController.dispose();
    _ampYController.dispose();
    _ampBController.dispose();
    _standingPressureController.dispose();
    _suctionPressureController.dispose();
    _dischargePressureController.dispose();
    _suctionTempController.dispose();
    _dischargeTempController.dispose();
    _exvOpeningController.dispose();
    _chilledWaterInController.dispose();
    _chilledWaterOutController.dispose();
    _waterTankTempController.dispose();
    _conWaterInController.dispose();
    _conWaterOutController.dispose();
    _cabinetTempController.dispose();
    _roomTempController.dispose();
    _roomSupplyAirTempController.dispose();
    _roomReturnAirTempController.dispose();
    _lpSettingController.dispose();
    _hpSettingController.dispose();
    _aftController.dispose();
    _thermostatSettingController.dispose();
    super.dispose();
  }

  void _onClose() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ThemeColors.primarySand,
      appBar: _ServiceChallanAppBar(onClose: _onClose),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Service Information Section
                  _ServiceInformationSection(
                    selectedServiceType: _selectedServiceType,
                    serviceTypeOptions: _serviceTypeOptions,
                    contactPersonNameController: _contactPersonNameController,
                    selectedPaymentType: _selectedPaymentType,
                    paymentTypeOptions: _paymentTypeOptions,
                    selectedPaymentStatus: _selectedPaymentStatus,
                    paymentStatusOptions: _paymentStatusOptions,
                    logController: _logController,
                    onServiceTypeChanged: (value) {
                      setState(() {
                        _selectedServiceType = value;
                        _updateChallanData();
                      });
                    },
                    onPaymentTypeChanged: (value) {
                      setState(() {
                        _selectedPaymentType = value;
                        _updateChallanData();
                      });
                    },
                    onPaymentStatusChanged: (value) {
                      setState(() {
                        _selectedPaymentStatus = value;
                        _updateChallanData();
                      });
                    },
                  ),
                  const SizedBox(height: 24),

                  // Unit Information Section
                  _UnitInformationSection(
                    unitModelNumberController: _unitModelNumberController,
                    unitSrNoController: _unitSrNoController,
                    serviceDescriptionController: _serviceDescriptionController,
                    refrigerantController: _refrigerantController,
                  ),
                  const SizedBox(height: 24),

                  // Electrical Measurements Section
                  _ElectricalMeasurementsSection(
                    voltageController: _voltageController,
                    ampRController: _ampRController,
                    ampYController: _ampYController,
                    ampBController: _ampBController,
                  ),
                  const SizedBox(height: 24),

                  // Pressure Measurements Section
                  _PressureMeasurementsSection(
                    standingPressureController: _standingPressureController,
                    suctionPressureController: _suctionPressureController,
                    dischargePressureController: _dischargePressureController,
                  ),
                  const SizedBox(height: 24),

                  // Temperature Measurements Section
                  _TemperatureMeasurementsSection(
                    suctionTempController: _suctionTempController,
                    dischargeTempController: _dischargeTempController,
                    exvOpeningController: _exvOpeningController,
                    waterTankTempController: _waterTankTempController,
                  ),
                  const SizedBox(height: 24),

                  // Water Measurements Section
                  _WaterMeasurementsSection(
                    chilledWaterInController: _chilledWaterInController,
                    chilledWaterOutController: _chilledWaterOutController,
                    conWaterInController: _conWaterInController,
                    conWaterOutController: _conWaterOutController,
                  ),
                  const SizedBox(height: 24),

                  // Room Conditions Section
                  _RoomConditionsSection(
                    cabinetTempController: _cabinetTempController,
                    roomTempController: _roomTempController,
                    roomSupplyAirTempController: _roomSupplyAirTempController,
                    roomReturnAirTempController: _roomReturnAirTempController,
                  ),
                  const SizedBox(height: 24),

                  // Settings Section
                  _SettingsSection(
                    lpSettingController: _lpSettingController,
                    hpSettingController: _hpSettingController,
                    aftController: _aftController,
                    thermostatSettingController: _thermostatSettingController,
                  ),
                  const SizedBox(height: 24),

                  // Items Section
                  ItemsSection(items: _items, onAddItem: _showAddItemDialog),

                  const SizedBox(height: 24),

                  // Images Section
                  ImageUploadSection(
                    images: _images,
                    onImagesChanged: (images) {
                      setState(() {
                        _images.clear();
                        _images.addAll(images);
                      });
                    },
                    isUploaded: _imagesUploaded,
                  ),

                  if (_errorMessage != null) ...[
                    const SizedBox(height: 16),
                    _ErrorMessageView(errorMessage: _errorMessage!),
                  ],
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
          _SaveButtonSection(onSave: _onSave),
        ],
      ),
    );
  }
}

/// Custom AppBar for service challan
class _ServiceChallanAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onClose;

  const _ServiceChallanAppBar({required this.onClose});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: ThemeColors.themeBlue,
      foregroundColor: ThemeColors.white,
      elevation: 0,
      leading: IconButton(icon: const Icon(Icons.close), onPressed: onClose),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Service Challan', style: ThemeFonts.text16Bold(textColor: ThemeColors.white)),
          Text('Complete service details', style: ThemeFonts.text12(textColor: ThemeColors.white.withOpacity(0.8))),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

/// Service Information Section
class _ServiceInformationSection extends StatelessWidget {
  final String? selectedServiceType;
  final List<String> serviceTypeOptions;
  final TextEditingController contactPersonNameController;
  final String? selectedPaymentType;
  final List<String> paymentTypeOptions;
  final String? selectedPaymentStatus;
  final List<String> paymentStatusOptions;
  final TextEditingController logController;
  final ValueChanged<String?> onServiceTypeChanged;
  final ValueChanged<String?> onPaymentTypeChanged;
  final ValueChanged<String?> onPaymentStatusChanged;

  const _ServiceInformationSection({
    required this.selectedServiceType,
    required this.serviceTypeOptions,
    required this.contactPersonNameController,
    required this.selectedPaymentType,
    required this.paymentTypeOptions,
    required this.selectedPaymentStatus,
    required this.paymentStatusOptions,
    required this.logController,
    required this.onServiceTypeChanged,
    required this.onPaymentTypeChanged,
    required this.onPaymentStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return _FormSection(
      title: 'Service Information',
      icon: Icons.build,
      children: [
        _CustomDropdownField<String>(
          value: selectedServiceType,
          labelText: 'Service Type',
          items: serviceTypeOptions,
          onChanged: onServiceTypeChanged,
        ),
        const SizedBox(height: 16),
        ThemeTextField(
          controller: contactPersonNameController,
          label: 'Contact Person Name',
          hint: 'Enter contact person name',
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _CustomDropdownField<String>(
                value: selectedPaymentType,
                labelText: 'Payment Type',
                items: paymentTypeOptions,
                onChanged: onPaymentTypeChanged,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _CustomDropdownField<String>(
                value: selectedPaymentStatus,
                labelText: 'Payment Status',
                items: paymentStatusOptions,
                onChanged: onPaymentStatusChanged,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ThemeTextField(controller: logController, label: 'Log', hint: 'Enter any notes or remarks', maxLines: 3),
      ],
    );
  }
}

/// Unit Information Section
class _UnitInformationSection extends StatelessWidget {
  final TextEditingController unitModelNumberController;
  final TextEditingController unitSrNoController;
  final TextEditingController serviceDescriptionController;
  final TextEditingController refrigerantController;

  const _UnitInformationSection({
    required this.unitModelNumberController,
    required this.unitSrNoController,
    required this.serviceDescriptionController,
    required this.refrigerantController,
  });

  @override
  Widget build(BuildContext context) {
    return _FormSection(
      title: 'Unit Information',
      icon: Icons.device_hub,
      children: [
        ThemeTextField(controller: unitModelNumberController, label: 'Unit Model Number', hint: 'e.g., ACX-3000'),
        const SizedBox(height: 16),
        ThemeTextField(controller: unitSrNoController, label: 'Unit Sr No', hint: 'e.g., SR12345678'),
        const SizedBox(height: 16),
        ThemeTextField(
          controller: serviceDescriptionController,
          label: 'Service Description',
          hint: 'Enter service description',
          maxLines: 3,
        ),
        const SizedBox(height: 16),
        ThemeTextField(controller: refrigerantController, label: 'Refrigerant', hint: 'e.g., R-410A'),
      ],
    );
  }
}

/// Electrical Measurements Section
class _ElectricalMeasurementsSection extends StatelessWidget {
  final TextEditingController voltageController;
  final TextEditingController ampRController;
  final TextEditingController ampYController;
  final TextEditingController ampBController;

  const _ElectricalMeasurementsSection({
    required this.voltageController,
    required this.ampRController,
    required this.ampYController,
    required this.ampBController,
  });

  @override
  Widget build(BuildContext context) {
    return _FormSection(
      title: 'Electrical Measurements',
      icon: Icons.electric_bolt,
      children: [
        Row(
          children: [
            Expanded(
              child: ThemeTextField(
                controller: voltageController,
                label: 'Voltage',
                hint: 'e.g., 230',
                inputType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ThemeTextField(
                controller: ampRController,
                label: 'Amp R',
                hint: 'e.g., 5.1',
                inputType: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ThemeTextField(
                controller: ampYController,
                label: 'Amp Y',
                hint: 'e.g., 5.0',
                inputType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ThemeTextField(
                controller: ampBController,
                label: 'Amp B',
                hint: 'e.g., 5.2',
                inputType: TextInputType.number,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Pressure Measurements Section
class _PressureMeasurementsSection extends StatelessWidget {
  final TextEditingController standingPressureController;
  final TextEditingController suctionPressureController;
  final TextEditingController dischargePressureController;

  const _PressureMeasurementsSection({
    required this.standingPressureController,
    required this.suctionPressureController,
    required this.dischargePressureController,
  });

  @override
  Widget build(BuildContext context) {
    return _FormSection(
      title: 'Pressure Measurements',
      icon: Icons.speed,
      children: [
        Row(
          children: [
            Expanded(
              child: ThemeTextField(
                controller: standingPressureController,
                label: 'Standing Pressure',
                hint: 'e.g., 140',
                inputType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ThemeTextField(
                controller: suctionPressureController,
                label: 'Suction Pressure',
                hint: 'e.g., 60',
                inputType: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ThemeTextField(
          controller: dischargePressureController,
          label: 'Discharge Pressure',
          hint: 'e.g., 220',
          inputType: TextInputType.number,
        ),
      ],
    );
  }
}

/// Temperature Measurements Section
class _TemperatureMeasurementsSection extends StatelessWidget {
  final TextEditingController suctionTempController;
  final TextEditingController dischargeTempController;
  final TextEditingController exvOpeningController;
  final TextEditingController waterTankTempController;

  const _TemperatureMeasurementsSection({
    required this.suctionTempController,
    required this.dischargeTempController,
    required this.exvOpeningController,
    required this.waterTankTempController,
  });

  @override
  Widget build(BuildContext context) {
    return _FormSection(
      title: 'Temperature Measurements',
      icon: Icons.thermostat,
      children: [
        Row(
          children: [
            Expanded(
              child: ThemeTextField(
                controller: suctionTempController,
                label: 'Suction Temp',
                hint: 'e.g., 15',
                inputType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ThemeTextField(
                controller: dischargeTempController,
                label: 'Discharge Temp',
                hint: 'e.g., 50',
                inputType: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ThemeTextField(
                controller: exvOpeningController,
                label: 'EXV Opening',
                hint: 'e.g., 35',
                inputType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ThemeTextField(
                controller: waterTankTempController,
                label: 'Water Tank Temp',
                hint: 'e.g., 18',
                inputType: TextInputType.number,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Water Measurements Section
class _WaterMeasurementsSection extends StatelessWidget {
  final TextEditingController chilledWaterInController;
  final TextEditingController chilledWaterOutController;
  final TextEditingController conWaterInController;
  final TextEditingController conWaterOutController;

  const _WaterMeasurementsSection({
    required this.chilledWaterInController,
    required this.chilledWaterOutController,
    required this.conWaterInController,
    required this.conWaterOutController,
  });

  @override
  Widget build(BuildContext context) {
    return _FormSection(
      title: 'Water Measurements',
      icon: Icons.water_drop,
      children: [
        Row(
          children: [
            Expanded(
              child: ThemeTextField(
                controller: chilledWaterInController,
                label: 'Chilled Water In',
                hint: 'e.g., 12',
                inputType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ThemeTextField(
                controller: chilledWaterOutController,
                label: 'Chilled Water Out',
                hint: 'e.g., 8',
                inputType: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ThemeTextField(
                controller: conWaterInController,
                label: 'Con Water In',
                hint: 'e.g., 30',
                inputType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ThemeTextField(
                controller: conWaterOutController,
                label: 'Con Water Out',
                hint: 'e.g., 36',
                inputType: TextInputType.number,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Room Conditions Section
class _RoomConditionsSection extends StatelessWidget {
  final TextEditingController cabinetTempController;
  final TextEditingController roomTempController;
  final TextEditingController roomSupplyAirTempController;
  final TextEditingController roomReturnAirTempController;

  const _RoomConditionsSection({
    required this.cabinetTempController,
    required this.roomTempController,
    required this.roomSupplyAirTempController,
    required this.roomReturnAirTempController,
  });

  @override
  Widget build(BuildContext context) {
    return _FormSection(
      title: 'Room Conditions',
      icon: Icons.room,
      children: [
        Row(
          children: [
            Expanded(
              child: ThemeTextField(
                controller: cabinetTempController,
                label: 'Cabinet Temp',
                hint: 'e.g., 20',
                inputType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ThemeTextField(
                controller: roomTempController,
                label: 'Room Temp',
                hint: 'e.g., 24',
                inputType: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ThemeTextField(
                controller: roomSupplyAirTempController,
                label: 'Room Supply Air Temp',
                hint: 'e.g., 22',
                inputType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ThemeTextField(
                controller: roomReturnAirTempController,
                label: 'Room Return Air Temp',
                hint: 'e.g., 25',
                inputType: TextInputType.number,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Settings Section
class _SettingsSection extends StatelessWidget {
  final TextEditingController lpSettingController;
  final TextEditingController hpSettingController;
  final TextEditingController aftController;
  final TextEditingController thermostatSettingController;

  const _SettingsSection({
    required this.lpSettingController,
    required this.hpSettingController,
    required this.aftController,
    required this.thermostatSettingController,
  });

  @override
  Widget build(BuildContext context) {
    return _FormSection(
      title: 'Settings',
      icon: Icons.settings,
      children: [
        Row(
          children: [
            Expanded(
              child: ThemeTextField(
                controller: lpSettingController,
                label: 'LP Setting',
                hint: 'e.g., 65',
                inputType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ThemeTextField(
                controller: hpSettingController,
                label: 'HP Setting',
                hint: 'e.g., 230',
                inputType: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ThemeTextField(
                controller: aftController,
                label: 'AFT',
                hint: 'e.g., 1.2',
                inputType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ThemeTextField(
                controller: thermostatSettingController,
                label: 'Thermostat Setting',
                hint: 'e.g., 21',
                inputType: TextInputType.number,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Error Message View
class _ErrorMessageView extends StatelessWidget {
  final String errorMessage;

  const _ErrorMessageView({required this.errorMessage});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ThemeColors.notificationRed.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ThemeColors.notificationRed.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: ThemeColors.notificationRed, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(errorMessage, style: ThemeFonts.text14(textColor: ThemeColors.notificationRed))),
        ],
      ),
    );
  }
}

/// Save Button Section
class _SaveButtonSection extends StatelessWidget {
  final VoidCallback onSave;

  const _SaveButtonSection({required this.onSave});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16).add(EdgeInsets.only(bottom: 20)),
      decoration: BoxDecoration(
        color: ThemeColors.white,
        boxShadow: [BoxShadow(color: ThemeColors.opacitiesBlack10, blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: ThemeButton(text: 'Save Service Challan', onPressed: onSave, leadingIcon: Icons.save),
    );
  }
}

/// Form Section Container
class _FormSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _FormSection({required this.title, required this.icon, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ThemeColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: ThemeColors.opacitiesBlack10, blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: ThemeColors.themeBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: ThemeColors.themeBlue, size: 20),
              ),
              const SizedBox(width: 12),
              Text(title, style: ThemeFonts.text16Bold(textColor: ThemeColors.primaryBlack)),
            ],
          ),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }
}

/// Custom Dropdown Field
class _CustomDropdownField<T> extends StatelessWidget {
  final T? value;
  final String labelText;
  final List<T> items;
  final ValueChanged<T?> onChanged;

  const _CustomDropdownField({
    required this.value,
    required this.labelText,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      value: value,
      decoration: InputDecoration(
        label: Text(labelText),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: ThemeColors.lightGrey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: ThemeColors.lightGrey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: ThemeColors.themeBlue, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        labelStyle: ThemeFonts.text14(textColor: ThemeColors.midGrey),
      ),
      items:
          items.map((T item) {
            return DropdownMenuItem<T>(value: item, child: Text(item.toString()));
          }).toList(),
      onChanged: onChanged,
      style: ThemeFonts.text14(textColor: ThemeColors.primaryBlack),
      dropdownColor: ThemeColors.white,
    );
  }
}
