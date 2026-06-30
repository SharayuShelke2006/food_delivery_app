import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:food_delivery_app/pages/add_address_dialog.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class SelectAddressDialog extends StatefulWidget {
  const SelectAddressDialog({super.key});

  @override
  State<SelectAddressDialog> createState() =>
      _SelectAddressDialogState();
}

class _SelectAddressDialogState
    extends State<SelectAddressDialog> {
  final String userId =
      FirebaseAuth.instance.currentUser!.uid;

  bool loadingLocation = false;

  String? selectedAddressId;
  Map<String, dynamic>? selectedAddress;

  Future<void> useCurrentLocation() async {
    try {
      setState(() {
        loadingLocation = true;
      });

      bool serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                "Please enable location services."),
          ),
        );

        setState(() {
          loadingLocation = false;
        });

        return;
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission =
            await Geolocator.requestPermission();
      }

      if (permission ==
              LocationPermission.denied ||
          permission ==
              LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                "Location permission denied."),
          ),
        );

        setState(() {
          loadingLocation = false;
        });

        return;
      }

      Position position =
          await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      List<Placemark> placemarks =
          await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      Placemark place = placemarks.first;

      String address =
          "${place.name ?? ""}, "
          "${place.street ?? ""}, "
          "${place.locality ?? ""}, "
          "${place.administrativeArea ?? ""}, "
          "${place.postalCode ?? ""}";

      Map<String, dynamic> currentLocationData = {
        "title": "Current Location",
        "address": address,
        "landmark": "",
        "city": place.locality ?? "",
        "state": place.administrativeArea ?? "",
        "pincode": place.postalCode ?? "",
        "latitude": position.latitude,
        "longitude": position.longitude,
        "isDefault": false,
        "createdAt": FieldValue.serverTimestamp(),
      };

     final addressCollection = FirebaseFirestore.instance
    .collection("users")
    .doc(userId)
    .collection("addresses");

// Check if a Current Location address already exists
final existing = await addressCollection
    .where("title", isEqualTo: "Current Location")
    .limit(1)
    .get();

if (existing.docs.isNotEmpty) {
  // Update existing document
  await existing.docs.first.reference.update(currentLocationData);

  setState(() {
    selectedAddressId = existing.docs.first.id;
    selectedAddress = currentLocationData;
  });
} else {
  // Create new document
  DocumentReference doc =
      await addressCollection.add(currentLocationData);

  setState(() {
    selectedAddressId = doc.id;
    selectedAddress = currentLocationData;
  });
}

      setState(() {
        selectedAddress = currentLocationData;
        loadingLocation = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              "Current location added successfully."),
        ),
      );
    } catch (e, stackTrace) {
  print("ERROR: $e");
  print(stackTrace);

  setState(() {
    loadingLocation = false;
  });

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(e.toString()),
    ),
  );
}
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Select Delivery Address"),
      content: SizedBox(
        width: 450,
        height: 500,
                child: Column(
          children: [
            /// CURRENT LOCATION
            Card(
              elevation: 2,
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xffFF5C30),
                  child: Icon(
                    Icons.my_location,
                    color: Colors.white,
                  ),
                ),
                title: const Text(
                  "Use Current Location",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: const Text(
                  "Detect automatically using GPS",
                ),
                trailing: loadingLocation
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.chevron_right),
                onTap: loadingLocation
                    ? null
                    : useCurrentLocation,
              ),
            ),

            const SizedBox(height: 10),

            /// ADD NEW ADDRESS
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text("Add New Address"),
                onPressed: () async {
                  await showDialog(
                    context: context,
                    builder: (_) =>
                        const AddAddressDialog(),
                  );

                  setState(() {});
                },
              ),
            ),

            const Divider(height: 25),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Saved Addresses",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("users")
                    .doc(userId)
                    .collection("addresses")
                    .orderBy(
                      "createdAt",
                      descending: true,
                    )
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(
                      child:
                          CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text(
                        "No Saved Addresses",
                        style: TextStyle(
                          fontSize: 16,
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount:
                        snapshot.data!.docs.length,
                    itemBuilder:
                        (context, index) {
                      DocumentSnapshot ds =
                          snapshot
                              .data!.docs[index];

                      Map<String, dynamic> data =
                          ds.data()
                              as Map<String, dynamic>;

                      return Card(
                        margin:
                            const EdgeInsets.only(
                          bottom: 10,
                        ),
                        child: RadioListTile<String>(
                          value: ds.id,
                          groupValue:
                              selectedAddressId,
                          activeColor:
                              const Color(
                                  0xffFF5C30),
                          title: Text(
                            data["title"] ??
                                "Address",
                            style: const TextStyle(
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            "${data["address"]}\n"
                            "${data["city"]} ${data["pincode"]}",
                          ),
                          onChanged: (value) {
                            setState(() {
                              selectedAddressId =
                                  value;
                              selectedAddress =
                                  data;
                            });
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style:
                    ElevatedButton.styleFrom(
                  backgroundColor:
                      const Color(
                          0xffFF5C30),
                ),
                onPressed: selectedAddress == null
                    ? null
                    : () {
                        Navigator.pop(
                          context,
                          selectedAddress,
                        );
                      },
                child: const Text(
                  "Continue",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight:
                        FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}