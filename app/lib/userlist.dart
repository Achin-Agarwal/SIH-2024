import 'dart:convert';
import 'package:app/components/background.dart';
import 'package:app/components/mainheading.dart';
import 'package:app/components/numberts.dart';
import 'package:app/components/search.dart';
import 'package:app/components/sectionheading.dart';
import 'package:app/components/sortnsearch.dart';
import 'package:app/components/userdetails.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class UserList extends StatefulWidget {
  final String pageType;
  const UserList({super.key, required this.pageType});

  @override
  State<UserList> createState() => _UserListState();
}

class _UserListState extends State<UserList> {
  String? selectedValue;
  List originalData = []; // To keep the original unfiltered list
  List filteredData = []; // To display the filtered list
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    searchController.addListener(_filterUsers); // Add listener to the controller
    getUserList();
    super.initState();
  }

  @override
  void dispose() {
    searchController.removeListener(_filterUsers); // Remove listener
    searchController.dispose();
    super.dispose();
  }

  void getUserList() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    String? token = sharedPreferences.getString("token");

    var response = await http
        .get(Uri.parse("https://new-backend-9ryof.ondigitalocean.app/${widget.pageType}"), headers: {
      "Content-Type": "application/json",
      "ismobile": "true",
      "authorization": "Bearer $token"
    });

    var jsonRes = await jsonDecode(response.body);

    if (jsonRes["status"] == "success") {
      List userData = jsonRes["data"]["${widget.pageType}s"];
      List<Map<dynamic, dynamic>> userList = userData.map((exp) {
        return {
          "name": exp["name"],
          "age": exp["dateOfBirth"] != null
              ? DateTime.now().year - DateTime.parse(exp["dateOfBirth"]).year
              : 0,
          "work": widget.pageType == "expert" ? exp["currentPosition"] : exp["gender"],
          "id": exp["_id"]
        };
      }).toList();

      setState(() {
        originalData = userList; // Set the original data
        filteredData = userList; // Initially, filteredData is the same
      });
    }
  }

  void _filterUsers() {
    final query = searchController.text.toLowerCase();

    setState(() {
      if (query.isEmpty) {
        filteredData = originalData; // Reset to original data
      } else {
        filteredData = originalData
            .where((user) => user["name"].toLowerCase().contains(query)) // Filter by name
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Background(
            child: Center(
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.85,
        height: MediaQuery.of(context).size.height,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                height: 50,
              ),
              Mainheading(
                  text:
                      (widget.pageType == "expert") ? "Experts" : "Candidates"),
              const SizedBox(
                height: 20,
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Numbers(
                      label: (widget.pageType == "expert")
                          ? "All Experts"
                          : "All Candidates",
                      value: "11.26 K"),
                  const Numbers(label: "Male", value: "518"),
                  const Numbers(label: "Female", value: "1009"),
                ],
              ),
              const SizedBox(
                height: 36,
              ),
              SizedBox(height: 32, child: Search(controller: searchController)),
              const SizedBox(
                height: 8,
              ),
              const Sort(),
              const SizedBox(
                height: 20,
              ),
              const Divider(
                color: Color(0xffB8B8B8),
                indent: 20,
                endIndent: 20,
              ),
              const SizedBox(
                height: 15,
              ),
              Sectionheading(
                  text: (widget.pageType == "expert")
                      ? "Top Experts"
                      : "Top Candidates"),
              const SizedBox(
                height: 8,
              ),
              ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredData.length,
                  itemBuilder: (context, index) {
                    print(widget.pageType);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: UserDetail(
                          name: filteredData[index]["name"],
                          age: filteredData[index]["age"].toString(),
                          work: filteredData[index]["work"],
                          id: filteredData[index]["id"],
                          type: widget.pageType,
                          percent: 0.76),
                    );
                  }),
            ],
          ),
        ),
      ),
    )));
  }
}
