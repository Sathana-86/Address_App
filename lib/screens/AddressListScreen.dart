import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../models/Address_Model.dart';
import '../services/ApiService.dart';

class AddressListScreen extends StatefulWidget {
  @override
  AddressListScreenState createState() => AddressListScreenState();
}

class AddressListScreenState extends State<AddressListScreen> {
  List<Address> addresses = [];
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    loadAddresses();
  }

  Future<void> loadAddresses() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = '';
      });
      final fetchedAddresses = await ApiService.getAddresses();
      setState(() {
        addresses = fetchedAddresses;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = 'Failed to load addresses';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading addresses: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> deleteAddress(String id) async {
    try {
      await ApiService.deleteAddress(id);
      setState(() {
        addresses.removeWhere((address) => address.id == id);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Address deleted successfully'),
          backgroundColor: Colors.teal,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete address: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void editAddress(Address address) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditAddressScreen(
          address: address,
          onSaveAddress: updateAddress,
        ),
      ),
    );
  }

  Future<void> addNewAddress(Address newAddress) async {
    try {
      final savedAddress = await ApiService.addAddress(newAddress);
      setState(() {
        addresses.add(savedAddress);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Address added successfully'),
          backgroundColor: Colors.teal,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to add address: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> updateAddress(Address updatedAddress) async {
    try {
      final savedAddress = await ApiService.updateAddress(updatedAddress);
      setState(() {
        final index = addresses.indexWhere((addr) => addr.id == savedAddress.id);
        if (index != -1) {
          addresses[index] = savedAddress;
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Address updated successfully'),
          backgroundColor: Colors.teal,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update address: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void navigateToAddAddress() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditAddressScreen(
          onSaveAddress: addNewAddress,
        ),
      ),
    );
  }

  Widget buildAddressCard(Address address) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.9),
            Colors.white.withOpacity(0.7),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Dismissible(
        key: Key(address.id),
        direction: DismissDirection.horizontal,
        background: buildSwipeBackground(true),
        secondaryBackground: buildSwipeBackground(false),
        confirmDismiss: (direction) async {
          if (direction == DismissDirection.endToStart) {
            await deleteAddress(address.id);
            return false;
          } else {
            editAddress(address);
            return false;
          }
        },
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF008080),
                          Color(0xFF006666),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      address.type.toUpperCase(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.location_on_rounded,
                    color: Color(0xFF008080),
                    size: 18,
                  ),
                ],
              ),
              SizedBox(height: 12),
              Text(
                address.name,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 2),
              Text(
                address.phone,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 13,
                ),
              ),
              SizedBox(height: 8),
              Text(
                address.address,
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: 14,
                  height: 1.3,
                ),
              ),
              SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.place_rounded, size: 12, color: Colors.grey),
                  SizedBox(width: 4),
                  Text(
                    '${address.city}, ${address.state} - ${address.pincode}',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildSwipeBackground(bool isEdit) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: isEdit ? Alignment.centerLeft : Alignment.centerRight,
          end: isEdit ? Alignment.centerRight : Alignment.centerLeft,
          colors: isEdit
              ? [Color(0xFF008080), Color(0xFF006666)]
              : [Color(0xFFf44336), Color(0xFFda190b)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Align(
        alignment: isEdit ? Alignment.centerLeft : Alignment.centerRight,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: isEdit ? MainAxisAlignment.start : MainAxisAlignment.end,
            children: [
              Icon(
                isEdit ? Icons.edit_rounded : Icons.delete_rounded,
                color: Colors.white,
                size: 20,
              ),
              SizedBox(width: 6),
              Text(
                isEdit ? 'Edit' : 'Delete',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FF),
      body: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF008080), Color(0xFF006666)],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(35),
                bottomRight: Radius.circular(35),
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          height: 38,
                          width: 38,
                          child: IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: Icon(Icons.arrow_back_ios_rounded, size: 15),
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 16),
                        Text(
                          'My Addresses',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Manage your addresses',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator(color: Colors.teal))
                : errorMessage.isNotEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 60, color: Colors.grey[400]),
                  SizedBox(height: 16),
                  Text(errorMessage, style: TextStyle(fontSize: 16, color: Colors.grey[600])),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: loadAddresses,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                    child: Text('Retry',style: TextStyle(color: Colors.white),),
                  ),
                ],
              ),
            )
                : addresses.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.location_on_outlined, size: 80, color: Colors.grey[400]),
                  SizedBox(height: 16),
                  Text('No addresses saved', style: TextStyle(fontSize: 16, color: Colors.grey[600])),
                  SizedBox(height: 6),
                  Text('Add your first address to get started', style: TextStyle(color: Colors.grey[500], fontSize: 13)),
                ],
              ),
            )
                : RefreshIndicator(
              onRefresh: loadAddresses,
              color: Colors.teal,
              child: ListView.builder(
                padding: EdgeInsets.symmetric(vertical: 12),
                itemCount: addresses.length,
                itemBuilder: (context, index) => buildAddressCard(addresses[index]),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: navigateToAddAddress,
        backgroundColor: Color(0xFF008080),
        child: Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }
}

class AddEditAddressScreen extends StatefulWidget {
  final Address? address;
  final Future<void> Function(Address)? onSaveAddress;

  const AddEditAddressScreen({Key? key, this.address, this.onSaveAddress}) : super(key: key);

  @override
  AddEditAddressScreenState createState() => AddEditAddressScreenState();
}

class AddEditAddressScreenState extends State<AddEditAddressScreen> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final pincodeController = TextEditingController();
  String selectedType = 'Home';
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.address != null) {
      nameController.text = widget.address!.name;
      phoneController.text = widget.address!.phone;
      addressController.text = widget.address!.address;
      cityController.text = widget.address!.city;
      stateController.text = widget.address!.state;
      pincodeController.text = widget.address!.pincode;
      selectedType = widget.address!.type;
    }
  }

  Future<void> submitForm() async {
    if (!formKey.currentState!.validate()) return;

    final newAddress = Address(
      id: widget.address?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: nameController.text,
      phone: phoneController.text,
      address: addressController.text,
      city: cityController.text,
      state: stateController.text,
      pincode: pincodeController.text,
      type: selectedType,
    );

    if (widget.onSaveAddress != null) {
      try {
        setState(() => isSaving = true);
        await widget.onSaveAddress!(newAddress);
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save address: $e'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        setState(() => isSaving = false);
      }
    }
  }

  Widget buildFormField({
    required String label,
    required TextEditingController controller,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black87)),
          SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))],
            ),
            child: TextFormField(
              controller: controller,
              keyboardType: keyboardType,
              maxLines: maxLines,
              decoration: InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.all(14)),
              validator: validator,
              cursorColor: Colors.teal,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FF),
      body: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF008080), Color(0xFF006666)]),
              borderRadius: BorderRadius.only(
                bottomRight: Radius.circular(30),
                bottomLeft: Radius.circular(30),
              )
            ),
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), 
                        borderRadius: BorderRadius.circular(10),),
                      height: 32,width: 32,
                      child: IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(Icons.arrow_back_ios_rounded, size: 15),
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: 12),
                    Text(widget.address == null ? 'Add Address' : 'Edit Address',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: Form(
                key: formKey,
                child: Column(
                  children: [
                    Container(
                      margin: EdgeInsets.only(bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Address Type', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black87)),
                          SizedBox(height: 6),
                          Row(
                            children: ['Home', 'Work', 'Other'].map((type) {
                              return Expanded(
                                child: Container(
                                  margin: EdgeInsets.only(right: 6),
                                  child: ElevatedButton(
                                    onPressed: () => setState(() => selectedType = type),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: selectedType == type ? Color(0xFF008080) : Colors.grey[200],
                                      foregroundColor: selectedType == type ? Colors.white : Colors.grey[700],
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                      elevation: 0,
                                      padding: EdgeInsets.symmetric(vertical: 10),
                                    ),
                                    child: Text(type, style: TextStyle(fontSize: 13)),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    buildFormField(label: 'Full Name', controller: nameController, validator: (value) => value!.isEmpty ? 'Enter name' : null),
                    buildFormField(
                      label: 'Phone Number',
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Enter phone';
                        if (value.length != 10) return 'Enter valid 10-digit number';
                        return null;
                      },
                    ),
                    buildFormField(label: 'Complete Address', controller: addressController, maxLines: 3, validator: (value) => value!.isEmpty ? 'Enter address' : null),
                    Row(
                      children: [
                        Expanded(child: buildFormField(label: 'City', controller: cityController, validator: (value) => value!.isEmpty ? 'Enter city' : null)),
                        SizedBox(width: 12),
                        Expanded(child: buildFormField(label: 'State', controller: stateController, validator: (value) => value!.isEmpty ? 'Enter state' : null)),
                      ],
                    ),
                    buildFormField(
                      label: 'Pincode',
                      controller: pincodeController,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Enter pincode';
                        if (value.length != 6) return 'Enter valid 6-digit pincode';
                        return null;
                      },
                    ),
                    SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        if (isSaving) return;
                        submitForm();
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: Size(double.infinity, 50),
                        backgroundColor: Color(0xFF008080),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: isSaving ? SpinKitThreeBounce(color: Colors.white, size: 22) : Text(widget.address == null ? 'Add Address' : 'Update Address', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600,color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
