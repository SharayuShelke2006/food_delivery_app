import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminOrdersPage extends StatefulWidget {
  const AdminOrdersPage({super.key});

  @override
  State<AdminOrdersPage> createState() => _AdminOrdersPageState();
}

class _AdminOrdersPageState extends State<AdminOrdersPage> {
  Future<void> markDelivered(String orderId) async {
  await FirebaseFirestore.instance
      .collection("orders")
      .doc(orderId)
      .update({
    "status": "Delivered",
  });

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text("Order Delivered"),
    ),
  );
}
  

  Color getStatusColor(String status) {
    if (status == "Delivered") {
      return Colors.green;
    }
    return Colors.orange;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Manage Orders",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xffFF5C30),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
    .collection("orders")
    .where("status", isEqualTo: "Pending")
    .orderBy("createdAt", descending: true)
    .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(snapshot.error.toString()),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No Orders Found",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              DocumentSnapshot ds =
                  snapshot.data!.docs[index];

              List items = ds["items"];

              return Card(
                margin:
                    const EdgeInsets.only(bottom: 16),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(16),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Order #${ds["orderId"].substring(0, 6)}",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        "Customer: ${ds["userName"]}",
                        style: const TextStyle(
                          fontWeight:
                              FontWeight.w600,
                        ),
                      ),

                      Text(ds["userEmail"]),

                      const SizedBox(height: 10),

                      Text(
                        "Items: ${items.length}",
                      ),

                      Text(
                        "Total: ₹${ds["totalAmount"]}",
                        style: const TextStyle(
                          fontWeight:
                              FontWeight.bold,
                          color:
                              Color(0xffFF5C30),
                          fontSize: 18,
                        ),
                      ),

                      const SizedBox(height: 15),

                      

                     const SizedBox(height: 20),

SizedBox(
  width: double.infinity,
  child: ElevatedButton.icon(
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.green,
      padding: const EdgeInsets.symmetric(vertical: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    onPressed: () async {
      await markDelivered(ds.id);
    },
    icon: const Icon(
      Icons.check_circle,
      color: Colors.white,
    ),
    label: const Text(
      "Mark as Delivered",
      style: TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
    ),
  ),
),
                      
                            
                    

                      const SizedBox(height: 15),

                      Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: getStatusColor(
                                  ds["status"])
                              .withOpacity(0.15),
                          borderRadius:
                              BorderRadius.circular(
                                  30),
                        ),
                        child: Text(
                          ds["status"],
                          style: TextStyle(
                            color:
                                getStatusColor(
                                    ds["status"]),
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}