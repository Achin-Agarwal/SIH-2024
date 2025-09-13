import 'dart:convert';

import 'package:app/components/background.dart';
import 'package:app/components/button.dart';
import 'package:app/components/expertpanel.dart';
import 'package:app/components/mainheading.dart';
import 'package:app/components/numberts.dart';
import 'package:app/components/search.dart';
import 'package:app/components/sortnsearch.dart';
import 'package:app/dashboard.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class Panel extends StatefulWidget {
  final String id;
  final String subjectId;
  final String type;
  const Panel({super.key, required this.id, required this.type, required this.subjectId});

  @override
  State<Panel> createState() => _PanelState();
}

List originalData = []; // To keep the original unfiltered list
List filteredData = []; // To display the filtered list
List<String> selectedUserIds = [];

class _PanelState extends State<Panel> {
  TextEditingController controller = TextEditingController();
  bool isChecked = false;

  void handleSelection(String id, bool isSelected) {
    setState(() {
      if (isSelected) {
        selectedUserIds.add(id); // Add ID if checked
      } else {
        selectedUserIds.remove(id); // Remove ID if unchecked
      }
    });
  }

  void getUserList() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    String? token = sharedPreferences.getString("token");
    print(widget.id);
    print(token);

    var response = await http.get(
        Uri.parse(
            "https://new-backend-9ryof.ondigitalocean.app/subject/6759dec07f5c01a59850caf5/sorteddata"),
        headers: {
          "Content-Type": "application/json",
          "ismobile": "true",
          "authorization": "Bearer $token"
        });

    var jsonRes = await jsonDecode(response.body);

    if (jsonRes["status"] == "success") {
      List userData = jsonRes["data"]["sortedData"]["experts"];
      List<Map<dynamic, dynamic>> userList = userData.map((exp) {
        return {
          "name": exp["id"]["name"],
          "age": exp["id"]["dateOfBirth"] != null
              ? DateTime.now().year -
                  DateTime.parse(exp["id"]["dateOfBirth"]).year
              : 0,
          "work": exp["id"]["currentPosition"],
          "id": exp["id"]["_id"],
          "gender": exp["id"]["gender"]
        };
      }).toList();

      print(userData);

      setState(() {
        originalData = userList;
        filteredData = userList;
      });
    }
  }

  void updateJobPanel() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    String? token = sharedPreferences.getString("token");

    var body = jsonEncode({"expertIds": selectedUserIds});
    var response = await http.post(
        Uri.parse(
            "https://new-backend-9ryof.ondigitalocean.app/candidate/${widget.id}/panel"),
        headers: {
          "Content-Type": "application/json",
          "ismobile": "true",
          "authorization": "Bearer $token"
        },
        body: body);

    var jsonRes = await jsonDecode(response.body);
    print(jsonRes);

    if (jsonRes["status"] == "success") {
      print("Panel updated successfully");
      Navigator.push(context, MaterialPageRoute(builder: (context) => const Dashboard()));
    }
    else{
      print("Failed to update panel");
    }
  }

  @override
  void initState() {
    getUserList();
    super.initState();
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
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  height: 50,
                ),
                const Mainheading(text: "Select your panel"),
                const SizedBox(
                  height: 20,
                ),
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Numbers(label: "Total Experts", value: "11.26 K"),
                    Numbers(label: "Male", value: "518"),
                    Numbers(label: "Female", value: "1009"),
                  ],
                ),
                const SizedBox(
                  height: 36,
                ),
                SizedBox(height: 32, child: Search(controller: controller)),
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
                ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredData.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ExpertPanel(
                          name: filteredData[index]["name"],
                          age: filteredData[index]["age"].toString(),
                          unit: filteredData[index]["work"],
                          pronouns: filteredData[index]["gender"],
                          experience: "B.Tech",
                          onSelectionChange: handleSelection,
                          id: filteredData[index]["id"],
                        ),
                      );
                    }),
                const SizedBox(
                  height: 20,
                ),
                Button(
                    onPressed: () {
                      updateJobPanel();
                      print(selectedUserIds);
                    },
                    text: "Save Panel",
                    width: 110),
                const SizedBox(
                  height: 20,
                )
              ],
            ),
          ),
        ),
      ),
    )));
  }
}
