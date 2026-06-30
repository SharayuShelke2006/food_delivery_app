import 'package:flutter/material.dart';
import 'package:food_delivery_app/services/shared_pref.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:food_delivery_app/pages/login.dart';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:food_delivery_app/services/database.dart';
import 'package:food_delivery_app/pages/order.dart';
import 'package:food_delivery_app/pages/add_address_dialog.dart';
import 'package:food_delivery_app/pages/address_page.dart';

Uint8List? imageBytes;
XFile? pickedImage;

final ImagePicker picker = ImagePicker();

final cloudinary = CloudinaryPublic(
  'dbl6yxhl6',
  'fooddeliveryapp',
  cache: false,
);

bool isUploading = false;

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {

  String? name;
  String? email;
  String? image;

  @override
  void initState() {
    super.initState();
    loadUserData();
  }
  Future<void> logout() async {
  try {
    // Firebase Logout
    await FirebaseAuth.instance.signOut();

    // Clear SharedPreferences
    await SharedPreferenceHelper().clearUserData();

    // Go to Login Screen
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const Login(),
      ),
      (route) => false,
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Logout Failed: $e"),
      ),
    );
  }
}
Future<void> uploadProfileImage() async {
 
  if (pickedImage == null) return;

  try {
    setState(() {
      isUploading = true;
    });

    CloudinaryResponse response =
        await cloudinary.uploadFile(
      CloudinaryFile.fromFile(
        pickedImage!.path,
        resourceType: CloudinaryResourceType.Image,
      ),
    );

    String imageUrl = response.secureUrl;

    // Update Firestore
    await DatabaseMethods().updateProfileImage(
      imageUrl,
      await SharedPreferenceHelper().getUserId() ?? "",
    );

    // Save locally
    await SharedPreferenceHelper()
        .saveUserProfile(imageUrl);

    setState(() {
      image = imageUrl;
      isUploading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Profile picture updated"),
      ),
    );
  } catch (e, stackTrace) {
  print("Cloudinary Error: $e");
  print(stackTrace);

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(e.toString()),
    ),
  );
}
}
Future<void> pickImage() async {
  final image = await picker.pickImage(
    source: ImageSource.gallery,
  );

  if (image != null) {
    pickedImage = image;
    imageBytes = await image.readAsBytes();

    setState(() {});

    uploadProfileImage();
  }
}
  Future loadUserData() async {
    name = await SharedPreferenceHelper().getUserName();
    email = await SharedPreferenceHelper().getUserEmail();
    image = await SharedPreferenceHelper().getUserProfile();

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xffFF5C30),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Profile",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [

            /// Top Orange Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(bottom: 30),
              decoration: const BoxDecoration(
                color: Color(0xffFF5C30),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(35),
                  bottomRight: Radius.circular(35),
                ),
              ),
              child: Column(
                children: [

                  const SizedBox(height: 20),
Stack(
  alignment: Alignment.bottomRight,
  children: [

    CircleAvatar(
      radius: 60,
      backgroundColor: Colors.white,
      backgroundImage:
          image != null && image!.isNotEmpty
              ? NetworkImage(image!)
              : null,
      child: image == null || image!.isEmpty
          ? const Icon(
              Icons.person,
              size: 55,
              color: Colors.grey,
            )
          : null,
    ),

    GestureDetector(
      onTap: isUploading ? null : pickImage,
      child: CircleAvatar(
        radius: 18,
        backgroundColor: const Color(0xffFF5C30),
        child: isUploading
            ? const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(
                Icons.camera_alt,
                color: Colors.white,
                size: 18,
              ),
      ),
    ),
  ],
),

                  const SizedBox(height: 15),

                  Text(
                    name ?? "Guest User",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    email ?? "",
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

             buildTile(
  Icons.shopping_bag_outlined,
  "My Orders",
  () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const OrdersPage(),
      ),
    );
  },
),

            buildTile(
              Icons.location_on_outlined,
              "Saved Address",
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AddressPage(),
                  ),
                );
              },
            ),

            buildTile(
              Icons.payment_outlined,
              "Payment Methods",
            ),

            buildTile(
              Icons.support_agent,
              "Help & Support",
            ),

            buildTile(
              Icons.settings_outlined,
              "Settings",
            ),

            const SizedBox(height: 30),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: () async {
  bool? shouldLogout = await showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text("Logout"),
        content: const Text(
          "Are you sure you want to logout?",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, false);
            },
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () {
              Navigator.pop(context, true);
            },
            child: const Text(
              "Logout",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      );
    },
  );

  if (shouldLogout == true) {
    logout();
  }
},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  icon: const Icon(
                    Icons.logout,
                    color: Colors.white,
                  ),
                  label: const Text(
                    "Logout",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

 Widget buildTile(
  IconData icon,
  String title, [
  VoidCallback? onTap,
]) {
  return Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: 16,
      vertical: 7,
    ),
    child: Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xffFFF1EC),
          child: Icon(
            icon,
            color: const Color(0xffFF5C30),
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 18,
        ),
        onTap: onTap,
      ),
    ),
  );
}
}