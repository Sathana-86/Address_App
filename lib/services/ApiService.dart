import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/Address_Model.dart';

class ApiService {
  static const String baseUrl =
      "https://69199a5e9ccba073ee93649c.mockapi.io/api/v1";

  // GET ALL ADDRESSES
  static Future<List<Address>> getAddresses() async {
    final url = Uri.parse("$baseUrl/addresses");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => Address.fromJson(json)).toList();
    } else {
      throw Exception("Failed to load");
    }
  }

  // ADD Address
  static Future<Address> addAddress(Address address) async {
    final url = Uri.parse("$baseUrl/addresses");
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(address.toJsonForPost()),
    );

    if (response.statusCode == 201) {
      return Address.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Failed to add");
    }
  }

  // UPDATE Address
  static Future<Address> updateAddress(Address address) async {
    final url = Uri.parse("$baseUrl/addresses/${address.id}");
    final response = await http.put(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(address.toJsonForPost()),
    );

    if (response.statusCode == 200) {
      return Address.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Failed to update");
    }
  }

  // DELETE Address
  static Future<void> deleteAddress(String id) async {
    final url = Uri.parse("$baseUrl/addresses/$id");
    final response = await http.delete(url);

    if (response.statusCode != 200) {
      throw Exception("Failed to delete");
    }
  }
}






// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import '../models/Address_Model.dart';
//
// class ApiService {
//   static final _db = FirebaseFirestore.instance;
//
//   static String get userId {
//     final user = FirebaseAuth.instance.currentUser;
//     return user?.uid ?? "";
//   }
//
//   // ----------------- GET ALL ADDRESSES --------------------
//   static Future<List<Address>> getAddresses() async {
//     final snapshot = await _db
//         .collection("users")
//         .doc(userId)
//         .collection("addresses")
//         .get();
//
//     return snapshot.docs
//         .map((doc) => Address.fromJson(doc.data(), doc.id))
//         .toList();
//   }
//
//   // ----------------- ADD ADDRESS ---------------------------
//   static Future<Address> addAddress(Address address) async {
//     final ref = _db
//         .collection("users")
//         .doc(userId)
//         .collection("addresses")
//         .doc();
//
//     await ref.set(address.toJson());
//
//     return Address.fromJson(address.toJson(), ref.id);
//   }
//
//   // ----------------- UPDATE ADDRESS ------------------------
//   static Future<Address> updateAddress(Address address) async {
//     await _db
//         .collection("users")
//         .doc(userId)
//         .collection("addresses")
//         .doc(address.id)
//         .update(address.toJson());
//
//     return address;
//   }
//
//   // ----------------- DELETE ADDRESS ------------------------
//   static Future<void> deleteAddress(String id) async {
//     await _db
//         .collection("users")
//         .doc(userId)
//         .collection("addresses")
//         .doc(id)
//         .delete();
//   }
// }
