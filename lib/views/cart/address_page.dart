import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/address.dart';
import '../../viewmodels/cart_view_model.dart';
import '../../widgets/app_panel.dart';
import 'checkout_payment_page.dart';

class AddressPage extends StatefulWidget {
  const AddressPage({super.key});

  @override
  State<AddressPage> createState() => _AddressPageState();
}

class _AddressPageState extends State<AddressPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _streetController;
  late final TextEditingController _cityController;
  late final TextEditingController _stateController;
  late final TextEditingController _zipController;
  late final TextEditingController _countryController;

  @override
  void initState() {
    super.initState();
    final Address? address = context.read<CartProvider>().deliveryAddress;
    _nameController = TextEditingController(text: address?.fullName ?? '');
    _phoneController = TextEditingController(text: address?.phone ?? '');
    _emailController = TextEditingController(text: address?.email ?? '');
    _streetController = TextEditingController(text: address?.street ?? '');
    _cityController = TextEditingController(text: address?.city ?? '');
    _stateController = TextEditingController(text: address?.state ?? '');
    _zipController = TextEditingController(text: address?.zipCode ?? '');
    _countryController = TextEditingController(text: address?.country ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Address'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: AppPanel(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Step 2 of 4 • Address',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 18),
                _Field(controller: _nameController, label: 'Full name'),
                _Field(controller: _phoneController, label: 'Phone number'),
                _Field(controller: _emailController, label: 'Email address'),
                _Field(controller: _streetController, label: 'Street address'),
                _Field(controller: _cityController, label: 'City'),
                _Field(controller: _stateController, label: 'State / Region'),
                _Field(controller: _zipController, label: 'ZIP code'),
                _Field(controller: _countryController, label: 'Country'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    if (!_formKey.currentState!.validate()) {
                      return;
                    }
                    context.read<CartProvider>().setAddress(
                          Address(
                            fullName: _nameController.text.trim(),
                            phone: _phoneController.text.trim(),
                            email: _emailController.text.trim(),
                            street: _streetController.text.trim(),
                            city: _cityController.text.trim(),
                            state: _stateController.text.trim(),
                            zipCode: _zipController.text.trim(),
                            country: _countryController.text.trim(),
                          ),
                        );
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const CheckoutPaymentPage(),
                      ),
                    );
                  },
                  child: const Text('Continue to Payment Options'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
  });

  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        validator: (String? value) {
          if (value == null || value.trim().isEmpty) {
            return 'Required';
          }
          return null;
        },
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}
