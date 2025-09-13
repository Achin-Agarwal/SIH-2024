import 'dart:convert';
import 'package:app/components/background.dart';
import 'package:app/components/experience.dart';
import 'package:app/components/job.dart';
import 'package:app/components/mainheading.dart';
import 'package:app/components/profiledetails.dart';
import 'package:app/components/sectionheading.dart';
import 'package:app/components/text.dart';
import 'package:app/panel.dart';
import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Profile extends StatefulWidget {
  final String id;
  final String type;
  const Profile({super.key, required this.id, required this.type});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  late List<String> expertNames = [];

  late String name = "Om Rajpal";
  late int age = 19;
  late String pronouns = "He / Him";
  late String experience = "Beginner";
  late String industry = "1st Reconnaissance Squadron";

  late List skills = [];
  late double profileScore = 5;
  late String currentPosition = "Product Designer";
  late String bestInterviewer = "Flutter Developer";
  late String keySkill = "Node.js Developer";
  late String imgLink = "";
  late String jobId = "";
  bool expanded = false;

  @override
  void initState() {
    getData();
    getPanel();
    super.initState();
  }

  void getData() async {
    print(widget.type);
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String? token = preferences.getString("token");
    print(token);
    http.Response response;
    if (widget.type == "expert") {
      response = await http.get(
          Uri.parse(
              "https://new-backend-9ryof.ondigitalocean.app/expert/${widget.id}?education=true&experience=true"),
          headers: {
            "authorization": "Bearer $token",
            "Content-Type": "application/json",
            "ismobile": "true"
          });
    } else {
      response = await http.get(
          Uri.parse(
              "https://new-backend-9ryof.ondigitalocean.app/candidate/${widget.id}"),
          headers: {
            "authorization": "Bearer $token",
            "Content-Type": "application/json",
            "Accept": "application/json",
            "ismobile": "true"
          });
    }

    var jsonRes = await jsonDecode(response.body);

    if (jsonRes["status"] == "success") {
      print(jsonRes);
      name = jsonRes["data"][widget.type]["name"];
      age = jsonRes["data"][widget.type]["dateOfBirth"] != null
          ? DateTime.now().year -
              DateTime.parse(jsonRes["data"][widget.type]["dateOfBirth"]).year
          : 0;
      pronouns = jsonRes["data"][widget.type]["gender"];
      // currentPosition = jsonRes["data"][widget.type]["currentPosition"];
      // keySkill = jsonRes["data"][widget.type]["currentDepartment"];
      // profileScore = jsonRes["data"][widget.type]["averageProfileScore"];
      jobId = jsonRes["data"][widget.type]["subject"];

      // Process experience data
      List experienceData = jsonRes["data"][widget.type]["skills"];
      List<Map<String, dynamic>> experienceList = experienceData.map((exp) {
        DateTime startDate =
            DateTime.fromMillisecondsSinceEpoch(exp["duration"]);
        DateTime endDate = DateTime.now();
        int yearsWorked = endDate.year - startDate.year;
        if (endDate.month < startDate.month ||
            (endDate.month == startDate.month && endDate.day < startDate.day)) {
          yearsWorked -= 1;
        }

        return {
          "skill": exp["skill"],
          "years": yearsWorked,
        };
      }).toList();

      // Update state with experience list
      setState(() {
        skills = experienceList;
      });
    } else {
      print("Error");
    }
  }

  void getPanel() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String? token = preferences.getString("token");
    var response = await http.get(
      Uri.parse(
          "https://new-backend-9ryof.ondigitalocean.app/candidate/${widget.id}/panel"),
      headers: {
        "Content-Type": "application/json",
        "ismobile": "true",
        "authorization": "Bearer $token"
      },
    );

    var jsonRes = await jsonDecode(response.body);

    if (jsonRes["status"] == "success") {
      // Extract expert names
      List panelData = jsonRes["data"]["panel"];
      List<String> names = panelData.map<String>((panel) {
        return panel["expert"]["name"];
      }).toList();

      setState(() {
        expertNames = names;
      });
    } else {
      print("Error fetching panel data");
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
        body: Background(
      colour: Colors.white54,
      child: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
              height: 165,
              child: Stack(
                children: [
                  Container(
                    color: const Color(0xffD0D0D0),
                    height: 125,
                  ),
                  Positioned(
                    bottom: 0,
                    left: screenWidth * 0.09,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: const Color(0xff6F6F6F),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.25),
                            spreadRadius: 1,
                            blurRadius: 20,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            SizedBox(
              width: screenWidth * 0.85,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Mainheading(text: name),
                      const SizedBox(
                        width: 5,
                      ),
                      Transform.translate(
                        offset: const Offset(0, 3.5),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.black, width: 1),
                          ),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            child: TextData(
                                text: 'Verified',
                                fontSize: 8,
                                fontWeight: FontWeight.w500,
                                color: Color(0xff767676)),
                          ),
                        ),
                      )
                    ],
                  ),
                  Row(
                    children: [
                      ProfileDetails(data: "Unit", value: industry),
                      const SizedBox(
                        width: 10,
                      ),
                      ProfileDetails(data: "Age", value: age.toString())
                    ],
                  ),
                  const SizedBox(
                    height: 3,
                  ),
                  Row(
                    children: [
                      ProfileDetails(data: "Gender", value: pronouns),
                      const SizedBox(
                        width: 10,
                      ),
                      ProfileDetails(data: "Experience", value: experience)
                    ],
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  SizedBox(
                    width: 80,
                    height: 35,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => Panel(
                                id: widget.id,
                                type: 'candidate',
                                subjectId: jobId,
                              ),
                            ));
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          )),
                      child: const Text(
                        "Select Panel",
                        style: TextStyle(
                            fontSize: 11,
                            color: Colors.white,
                            fontWeight: FontWeight.w400),
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  const Sectionheading(text: "Top Skills"),
                  Row(
                    children: [
                      TextData(
                          text: currentPosition,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xff7e7e7e)),
                      const SizedBox(
                        width: 3,
                      ),
                      const Icon(
                        Icons.beach_access,
                        size: 8,
                      ),
                      const SizedBox(
                        width: 3,
                      ),
                      TextData(
                          text: keySkill,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xff3c3c3c))
                    ],
                  ),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: skills.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Experience(
                          skill: skills[index]["skill"],
                          percentage: skills[index]["years"],
                        ),
                      );
                    },
                  ),
                  const SizedBox(
                    height: 25,
                  ),
                  const Sectionheading(text: "Scheduled Interviews"),
                  const SizedBox(
                    height: 8,
                  ),
                  const Job(
                    jobTitle: "Node.js Developer",
                    daysLeft: 2,
                    applicants: 101,
                    id: '',
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  const Job(
                    jobTitle: "Node.js Developer",
                    daysLeft: 2,
                    applicants: 101,
                    id: '',
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  const Job(
                    jobTitle: "Node.js Developer",
                    daysLeft: 2,
                    applicants: 101,
                    id: '',
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  Row(
                    children: [
                      const TextData(
                          text: "3+ more...",
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: Color(0xff7e7e7e)),
                      const SizedBox(
                        width: 5,
                      ),
                      InkWell(
                        onTap: () {
                          print("View All");
                        },
                        child: const TextData(
                            text: "View All",
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xff3c3c3c)),
                      )
                    ],
                  ),
                  const SizedBox(
                    height: 25,
                  ),
                  ExpansionTile(
                    title: const TextData(
                        text: "View Your Panel",
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Color(0xff202020)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    collapsedShape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    backgroundColor: const Color(0xff9CAFB7),
                    collapsedTextColor: const Color(0xff535353),
                    childrenPadding: const EdgeInsets.all(10),
                    textColor: const Color(0xff202020),
                    onExpansionChanged: (value) {
                      setState(() {
                        expanded = value;
                      });
                    },
                    trailing: AnimatedRotation(
                      turns: expanded ? -0.125 : 0.0,
                      duration: const Duration(milliseconds: 100),
                      child: const Icon(
                        Icons.add,
                        size: 18,
                      ),
                    ),
                    children: [
                      ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: expertNames.length,
                          itemBuilder: (context, index) {
                            return Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: TextData(
                                    text: expertNames[index],
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black54));
                          }),
                    ],
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  const Sectionheading(text: "Profile Score"),
                  const SizedBox(
                    height: 8,
                  ),
                  SizedBox(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        CircularPercentIndicator(
                          radius: 53,
                          lineWidth: 14,
                          percent: profileScore / 10.0,
                          animateToInitialPercent: true,
                          animationDuration: 1000,
                          progressColor: const Color(0xffDE8F6E),
                          backgroundColor: const Color(0xff2C2C34),
                          animation: true,
                          reverse: true,
                          circularStrokeCap: CircularStrokeCap.round,
                        ),
                        const SizedBox(
                          height: 75,
                          child: VerticalDivider(
                            width: 10,
                            color: Color(0xffCECECE),
                            thickness: 1,
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            TextData(
                                text: "$profileScore / 10",
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xff2C2C34)),
                            const SizedBox(
                              height: 13,
                            ),
                            Column(
                              children: [
                                const TextData(
                                    text: "Best interviewer for",
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xff7E7E7E)),
                                TextData(
                                    text: bestInterviewer,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xff3C3C3C))
                              ],
                            )
                          ],
                        )
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: 8,
                  ),
                  
                  const SizedBox(
                    height: 30,
                  )
                ],
              ),
            )
          ],
        ),
      ),
    ));
  }
}
