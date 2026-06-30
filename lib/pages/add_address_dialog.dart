import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AddAddressDialog extends StatefulWidget {
  const AddAddressDialog({super.key});

  @override
  State<AddAddressDialog> createState() =>
      _AddAddressDialogState();
}

class _AddAddressDialogState
    extends State<AddAddressDialog> {
  final _formKey = GlobalKey<FormState>();

  final addressController =
      TextEditingController();

  final landmarkController =
      TextEditingController();

  final cityController =
      TextEditingController();

  final pincodeController =
      TextEditingController();

  bool isDefault = false;

  bool loading = false;

  final String userId =
      FirebaseAuth.instance.currentUser!.uid;

  Future<void> saveAddress() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      // If new address is default,
      // remove default from previous addresses.
      if (isDefault) {
        QuerySnapshot snapshot =
            await FirebaseFirestore.instance
                .collection("users")
                .doc(userId)
                .collection("addresses")
                .get();

        for (var doc in snapshot.docs) {
          await doc.reference.update({
            "isDefault": false,
          });
        }
      }

      await FirebaseFirestore.instance
          .collection("users")
          .doc(userId)
          .collection("addresses")
          .add({
        "address": addressController.text.trim(),
        "landmark": landmarkController.text.trim(),
        "city": cityController.text.trim(),
        "pincode": pincodeController.text.trim(),
        "isDefault": isDefault,
        "createdAt": FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Address Saved"),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Add Address"),

      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              TextFormField(
                controller: addressController,
                decoration: const InputDecoration(
                  labelText: "Address",
                ),
                validator: (value) =>
                    value!.isEmpty
                        ? "Enter Address"
                        : null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: landmarkController,
                decoration: const InputDecoration(
                  labelText: "Landmark",
                ),
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: cityController,
                decoration: const InputDecoration(
                  labelText: "City",
                ),
                validator: (value) =>
                    value!.isEmpty
                        ? "Enter City"
                        : null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: pincodeController,
                keyboardType:
                    TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Pincode",
                ),
                validator: (value) =>
                    value!.isEmpty
                        ? "Enter Pincode"
                        : null,
              ),

              const SizedBox(height: 20),

              CheckboxListTile(
                value: isDefault,
                contentPadding:
                    EdgeInsets.zero,
                title:
                    const Text("Set as Default"),
                onChanged: (value) {
                  setState(() {
                    isDefault = value!;
                  });
                },
              )
            ],
          ),
        ),
      ),

      actions: [

        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text("Cancel"),
        ),

        ElevatedButton(
          onPressed:
              loading ? null : saveAddress,
          style: ElevatedButton.styleFrom(
            backgroundColor:
                const Color(0xffFF5C30),
          ),
          child: loading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child:
                      CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : const Text(
                  "Save",
                  style: TextStyle(
                    color: Colors.white,
                  ),
                ),
        )
      ],
    );
  }
}