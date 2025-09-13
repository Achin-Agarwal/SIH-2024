import 'dart:convert';

import 'package:app/components/background.dart';
import 'package:app/components/job.dart';
import 'package:app/components/mainheading.dart';
import 'package:app/components/numberts.dart';
import 'package:app/components/search.dart';
import 'package:app/components/sectionheading.dart';
import 'package:app/components/sortnsearch.dart';
import 'package:app/components/text.dart';
import 'package:app/jobform.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class JobList extends StatefulWidget {
  const JobList({super.key});

  @override
  State<JobList> createState() => _JobListState();
}

class _JobListState extends State<JobList> {
  List originalData = []; // To keep the original unfiltered list
  List filteredData = []; // To display the filtered list
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    searchController.addListener(_filterJobs); // Add listener to the controller
    getData();
  }

  @override
  void dispose() {
    searchController.removeListener(_filterJobs); // Remove listener
    searchController.dispose();
    super.dispose();
  }

  void getData() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    String? token = sharedPreferences.getString("token");
    var response =
        await http.get(Uri.parse("https://new-backend-9ryof.ondigitalocean.app/subject"), headers: {
      "authorization": "Bearer $token",
      "Content-Type": "application/json",
      "ismobile": "true"
    });

    var jsonRes = await jsonDecode(response.body);

    if (jsonRes["status"] == "success") {
      List jobData = jsonRes["data"]["subjects"];
      List<Map<String, dynamic>> jobList = jobData.map((subject) {
        return {
          "title": subject["title"],
          "number": 10,
          "daysLeft": DateTime.parse(subject["createdAt"])
              .difference(DateTime.now())
              .inDays,
          "id": subject["_id"]
        };
      }).toList();

      setState(() {
        originalData = jobList; // Set the original data
        filteredData = jobList; // Initially, filteredData is the same
      });
    }
  }

  void _filterJobs() {
    final query = searchController.text.toLowerCase();

    setState(() {
      if (query.isEmpty) {
        filteredData = originalData; // Reset to original data
      } else {
        filteredData = originalData
            .where((job) =>
                job["title"].toLowerCase().contains(query)) // Filter by title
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
                  const Mainheading(text: "Jobs"),
                  const SizedBox(
                    height: 20,
                  ),
                  const Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Numbers(label: "All Jobs", value: "11.26 K"),
                      Numbers(label: "Opened", value: "518"),
                      Numbers(label: "Closed", value: "1009"),
                    ],
                  ),
                  const SizedBox(
                    height: 15,
                  ),
                  const Sectionheading(text: "Recent Job Openings"),
                  const SizedBox(
                    height: 8,
                  ),
                  const Job(
                    jobTitle: "Node.js Developer",
                    applicants: 101,
                    daysLeft: 2,
                    id: '',
                  ),
                  const SizedBox(
                    height: 8,
                  ),
                  const Job(
                    jobTitle: "Node.js Developer",
                    daysLeft: 2,
                    applicants: 100,
                    id: '',
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  InkWell(
                    onTap: () {
                      print("view more");
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const TextData(
                            text: "View more",
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: Color(0xff7E7E7E)),
                        const SizedBox(
                          width: 3,
                        ),
                        Transform.translate(
                            offset: const Offset(0, 1),
                            child: const TextData(
                                text: ">",
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color.fromARGB(255, 100, 100, 100))),
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: 14,
                  ),
                  Row(
                    children: [
                      SizedBox(
                        height: 35,
                        width: 110,
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xffDE8F6E),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              )),
                          child: const Text(
                            "Close a Job",
                            style: TextStyle(
                                fontSize: 14,
                                color: Colors.black,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      const SizedBox(
                        width: 10,
                      ),
                      SizedBox(
                        height: 35,
                        width: 80,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const JobForm()));
                          },
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              )),
                          child: const Text(
                            "New Job",
                            style: TextStyle(
                                fontSize: 14,
                                color: Colors.white,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 30,
                  ),
                  SizedBox(height: 32, child: Search(controller: searchController)),
                  const SizedBox(
                    height: 8,
                  ),
                  const Sort(),
                  const SizedBox(
                    height: 10,
                  ),
                  const Sectionheading(text: "All Jobs"),
                  const SizedBox(
                    height: 10,
                  ),
                  ListView.builder(
                    itemCount: filteredData.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Job(
                          jobTitle: filteredData[index]["title"],
                          applicants: filteredData[index]["number"],
                          daysLeft: filteredData[index]["daysLeft"],
                          id: filteredData[index]["id"],
                        ),
                      );
                    },
                  )
                  // const Job(jobTitle: "Node.js Developer"),
                  // const SizedBox(
                  //   height: 8,
                  // ),
                  // const Job(jobTitle: "Node.js Developer"),
                  // const SizedBox(
                  //   height: 8,
                  // ),
                  // const Job(jobTitle: "Node.js Developer"),
                  // const SizedBox(
                  //   height: 30,
                  // ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
