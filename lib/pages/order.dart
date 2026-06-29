import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:food_delivery_app/widget/widget_support.dart';
import 'package:intl/intl.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  final String userId = FirebaseAuth.instance.currentUser!.uid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          "My Orders",
          style: AppWidget.boldTextFeildStyle(),
        ),
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [

            /// Pending Orders
            ExpansionTile(
              initiallyExpanded: true,
              leading: const Icon(
                Icons.access_time,
                color: Colors.orange,
              ),
              title: const Text(
                "Pending Orders",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              children: [
                buildOrdersList("Pending"),
              ],
            ),

            /// Delivered Orders
            ExpansionTile(
              leading: const Icon(
                Icons.check_circle,
                color: Colors.green,
              ),
              title: const Text(
                "Delivered Orders",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              children: [
                buildOrdersList("Delivered"),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildOrdersList(String status) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("orders")
          .where("userId", isEqualTo: userId)
          .where("status", isEqualTo: status)
          .orderBy("createdAt", descending: true)
          .snapshots(),
      builder: (context, snapshot) {

        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Text(snapshot.error.toString()),
          );
        }

        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: CircularProgressIndicator(),
          );
        }

        if (!snapshot.hasData ||
            snapshot.data!.docs.isEmpty) {
          return Padding(
            padding: const EdgeInsets.only(
              bottom: 20,
            ),
            child: Text(
              "No $status Orders",
              style: const TextStyle(
                color: Colors.grey,
              ),
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics:
              const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            return orderCard(
              snapshot.data!.docs[index],
            );
          },
        );
      },
    );
  }

  Widget orderCard(DocumentSnapshot ds) {
    Timestamp? timestamp = ds["createdAt"];

    String date = "";

    if (timestamp != null) {
      date = DateFormat("dd MMM yyyy")
          .format(timestamp.toDate());
    }

    List items = ds["items"];

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 10,
      ),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            blurRadius: 8,
            color: Colors.black12,
          )
        ],
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [

          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [

              Text(
                "Order #${ds["orderId"].substring(0, 6)}",
                style: AppWidget
                    .semiBoldTextFeildStyle(),
              ),

              Chip(
                backgroundColor:
                    ds["status"] == "Pending"
                        ? Colors.orange.shade100
                        : Colors.green.shade100,
                label: Text(
                  ds["status"],
                  style: TextStyle(
                    color:
                        ds["status"] == "Pending"
                            ? Colors.orange
                            : Colors.green,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Text(
            "${items.length} Item(s)",
            style:
                AppWidget.LightTextFeildStyle(),
          ),

          const SizedBox(height: 10),

          Text(
            "₹ ${ds["totalAmount"]}",
            style: const TextStyle(
              color: Color(0xffFF5C30),
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),

          const SizedBox(height: 15),

          Row(
            children: [

              const Icon(
                Icons.calendar_month,
                size: 18,
                color: Colors.grey,
              ),

              const SizedBox(width: 6),

              Text(date),
            ],
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    const Color(0xffFF5C30),
              ),
              onPressed: () {
                // We'll implement this next
              },
              child: const Text(
                "View Details",
                style: TextStyle(
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}