import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseMethods {
  Future addUserDetail(Map<String, dynamic> userInfoMap, String id) async {
    return await FirebaseFirestore.instance
        .collection('users')
        .doc(id)
        .set(userInfoMap);
  }
  Future<QuerySnapshot> getUserByEmail(String email) async {
  return await FirebaseFirestore.instance
      .collection("users")
      .where("Email", isEqualTo: email)
      .get();
}
  Future updateProfileImage(
    String image, String id) async {
  return await FirebaseFirestore.instance
      .collection("users")
      .doc(id)
      .update({
    "Profile": image,
  });
}

  // Future UpdateUserwallet(String id, String amount) async {
  //   return await FirebaseFirestore.instance
  //       .collection("users")
  //       .doc(id)
  //       .update({"Wallet": amount});
  // }
}