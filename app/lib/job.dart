import 'dart:convert';
import 'package:app/components/background.dart';
import 'package:app/components/keyskills.dart';
import 'package:app/components/sectionheading.dart';
import 'package:app/components/text.dart';
import 'package:app/panel.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class JobDescription extends StatefulWidget {
  final String id;
  const JobDescription({super.key, required this.id});

  @override
  State<JobDescription> createState() => _JobDescriptionState();
}

class _JobDescriptionState extends State<JobDescription> {
  @override
  void initState() {
    getData();
    super.initState();
  }

  List<Map<String, dynamic>> keySkills = [];
  String jobTitle = "";
  String jobDescription = "";
  int length = 0;
  bool isLoading = true;

void getData() async {
  SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
  String? token = sharedPreferences.getString("token");

  try {
    var response = await http.get(
      Uri.parse(
          "https://new-backend-9ryof.ondigitalocean.app/subject/${widget.id}/?applications=true&candidates=true&experts=true&feedbacks=true"),
      headers: {
        "authorization": "Bearer $token",
        "ismobile": "true",
        "Content-Type": "application/json"
      },
    );

    if (response.statusCode == 200) {
      var jsonResponse = jsonDecode(response.body);
      var subject = jsonResponse['data']['subject'];

      setState(() {
        jobTitle = subject['title'] ?? "";
        jobDescription = subject['description'] ?? "";
        keySkills = (subject['recommendedSkills'] as List)
            .map((skill) => {
                  "skill": skill['skill'],
                  "description": skill['description']
                })
            .toList();

        isLoading = false;
      });
    } else {
      print("Failed to fetch data: ${response.statusCode}");
    }
  } catch (e) {
    print("Error: $e");
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Background(
        child: Center(
          child: SizedBox(
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width * 0.85,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(
                    height: 50,
                  ),
                  TextData(
                      text: jobTitle,
                      fontSize: 27,
                      fontWeight: FontWeight.w600,
                      color: Color(0xff2c2c34)),
                  const SizedBox(
                    height: 2,
                  ),
                  TextData(
                      text: "($length Applications)",
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xff646464)),
                  const SizedBox(
                    height: 5,
                  ),
                  const Divider(
                    color: Color(0xffB5B5B5),
                    endIndent: 14,
                  ),
                  const SizedBox(
                    height: 15,
                  ),
                  const Sectionheading(text: "Job Summary"),
                  const SizedBox(
                    height: 5,
                  ),
                  TextData(
                      text:
                          jobDescription,
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xff3f3f3f)),
                  const SizedBox(
                    height: 10,
                  ),
                  const Divider(
                    color: Color(0xffB5B5B5),
                    endIndent: 14,
                  ),
                  const SizedBox(
                    height: 18,
                  ),
                  const Sectionheading(text: "Key Skills"),
                  const SizedBox(
                    height: 7,
                  ),
                  ListView.builder(
                    itemCount: keySkills.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemBuilder: (context, index) {
                    return KeySkills(
                      head: keySkills[index]['skill'],
                      content: keySkills[index]['description'],
                    );
                  },),
                  const SizedBox(
                    height: 8,
                  ),
                  Row(
                    children: [
                      SizedBox(
                        height: 40,
                        width: 110,
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              )),
                          child: const Text(
                            "Edit Job Details",
                            style: TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                                fontWeight: FontWeight.w400),
                          ),
                        ),
                      ),
                      const SizedBox(
                        width: 10,
                      ),
                      SizedBox(
                        height: 40,
                        width: 120,
                        child: ElevatedButton(
                          onPressed: () {
                            print(widget.id);
                            Navigator.push(context, MaterialPageRoute(builder: (context)=>  Panel(id: "", type: 'job', subjectId: widget.id,)));
                          },
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              )),
                          child: const Text(
                            "Select Board Panel",
                            style: TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                                fontWeight: FontWeight.w400),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 35,
                  ),
                  const Sectionheading(text: "Experts"),
                  const SizedBox(
                    height: 10,
                  ),
                  GridView.count(
                    crossAxisCount: 10,
                    crossAxisSpacing: 5,
                    mainAxisSpacing: 5,
                    childAspectRatio: 1 / 1,
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    padding: const EdgeInsets.all(2),
                    children: List.generate(17, (index) {
                      return const CircleAvatar(
                        backgroundColor: Color(0xff9CAFB7),
                      );
                    }),
                  ),
                  const SizedBox(
                    height: 25,
                  ),
                  const Sectionheading(text: "Candidates"),
                  const SizedBox(
                    height: 10,
                  ),
                  GridView.count(
                    crossAxisCount: 10,
                    crossAxisSpacing: 5,
                    mainAxisSpacing: 5,
                    childAspectRatio: 1 / 1,
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    padding: const EdgeInsets.all(2),
                    children: List.generate(27, (index) {
                      return const CircleAvatar(
                        backgroundColor: Color(0xff9CAFB7),
                      );
                    }),
                  ),
                  const SizedBox(
                    height: 30,
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
