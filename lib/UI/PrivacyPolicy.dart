import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hathras/Common/news_format.dart';

import 'Details_News.dart';
import 'TABS/FirstTab.dart';

class Post {
  final String title;
  final String? imageUrl;
  final String content;

  Post({required this.title, this.imageUrl, required this.content});

  factory Post.fromJson(Map<String, dynamic> json) {
    final title = stripWordPressHtml(json['title']?['rendered']);
    final imageUrl =
        json['_embedded']?['wp:featuredmedia']?[0]?['source_url'] ?? null;
    final content = json['content']['rendered'] ?? '';

    return Post(
      title: title,
      imageUrl: imageUrl,
      content: content,
    );
  }
}

class PrivacyPolicy extends StatefulWidget {
  const PrivacyPolicy({super.key});

  @override
  State<PrivacyPolicy> createState() => _PrivacyPolicyState();
}

class _PrivacyPolicyState extends State<PrivacyPolicy> {
  final PostService postService = PostService();
  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;

    return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Image.asset(
                'Assets/Images/app.png',
                height: h * 0.05,
                fit: BoxFit.cover,
              ),
              Spacer(), // This pushes everything to the left
            ],
          ),
          titleSpacing: -40.0,
          leading: Container(),
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(16.0),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              'General',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20.0,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'These Terms and Conditions (“T&C’s” or “Terms & Conditions”) govern your access to and use of this website/(s) (“website” or “site”) operated by. This statement discloses the privacy practices for the websites of having registered office at Indra Nagar Colony, Aligarh Road, Hathras (Uttar Pradesh) - 204101.',
              style: TextStyle(fontSize: 16.0),
            ),
            SizedBox(height: 10),
            Text(
              'As we update, improve, and expand the Services and in light of ever evolving legal and regulatory landscape in the country, this policy may change, so please refer back to it periodically. Our products or services may include third-party products or services. When you use these products or services for which you may have consented, there is a likelihood that they may also collect and use your information to serve you. By accessing the Company website or this Application or otherwise using the Services, you consent to collection, storage, and use of the personal information you provide (including any changes thereto as provided by you) for any of the services that we offer. In case you want to withdraw your consent or seek removal of your personal information from Hamara Hathras News servers, you may do so by writing an email at hamarahathrasnews86@gmail.com.',
              style: TextStyle(fontSize: 16.0),
            ),
            SizedBox(height: 10),
            Text(
              'The Company respects the privacy of the users of the Services and is committed to reasonably protect it in all respects.',
              style: TextStyle(fontSize: 16.0),
            ),
            SizedBox(height: 10),
            Text(
              'Any use of the website/(s) (currently existing and which may be developed in future) owned and managed by Hamara Hathras News shall be construed as your acceptance of this Privacy Policy and if you do not accept the Privacy Policy enumerated herein below, please do not proceed further to use/access the site.',
              style: TextStyle(fontSize: 16.0),
            ),
            SizedBox(height: 20),
            Text(
              'What information do we collect?',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20.0),
            ),
            SizedBox(height: 10),
            Text(
              'A. INFORMATION SUPPLIED BY USERS',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.0),
            ),
            SizedBox(height: 10),
            Text(
              'Registration data\nWhen you register on the website, Application and for the Service, we ask that you provide basic contact Information your name, gender, age, address, pin code, contact number, occupation, interests, and email address etc. When you register using your other accounts like on Facebook, Twitter, Gmail etc. we shall retrieve Information from such account only with your permission to continue to interact with you and to continue providing the Services and not share that any further to any party external to users who can benefit from it directly or indirectly.',
              style: TextStyle(fontSize: 16.0),
            ),
            SizedBox(height: 10),
            Text(
              'Integrated Service Provider and Linked Networks\nYou can elect to sign in or sign up to the Hamara Hathras News Platform through a linked network (i.e., Facebook or Twitter), and you can connect your existing Hamara Hathras News account with certain third-party networks like Facebook, Twitter, and LinkedIn (each a “Linked Network”). If you elect to sign up through or connect a Linked Network, we receive certain profile and account information about you from the Linked Network.',
              style: TextStyle(fontSize: 16.0),
            ),
            SizedBox(height: 10),
            Text(
              'Voluntary information\nWe may collect additional information at other times, including but not limited to, when you provide feedback, change your content or email preferences, respond to a survey, or communicate with us.',
              style: TextStyle(fontSize: 16.0),
            ),
            SizedBox(height: 10),
            Text(
              'Processing of personal data of children and persons with disability:\nHamara Hathras News shall, before processing any personal data of a child or a person with disability who has a lawful guardian obtain verifiable consent of the parent of such child or the lawful guardian.',
              style: TextStyle(fontSize: 16.0),
            ),
            SizedBox(height: 20),
            Text(
              'B. INFORMATION AUTOMATICALLY COLLECTED/ TRACKED WHILE NAVIGATION',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.0),
            ),
            SizedBox(height: 10),
            Text(
              'Cookies/Local Storage\nCookies/Local Storage are small files that a site or its service provider transfers to your computers’ hard drive through your Web browser that enables the sites or service providers systems to recognize your browser and capture and remember certain information.',
              style: TextStyle(fontSize: 16.0),
            ),
            SizedBox(height: 10),
            Text(
              'Your Freedom to Withdraw Your Consent at Any Time\nIf you do not wish to accept cookies/local storage in connection with your use of the ABP Platform, you will need to delete, and block or disable cookies/local storage via your browser settings.',
              style: TextStyle(fontSize: 16.0),
            ),
            Text(
              'Welcome to Hamara Hathras News!',
              style: TextStyle(
                fontSize: 22.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20),
            Text(
              'These Terms and Conditions (“T&C’s” or “Terms & Conditions”) govern your access to and use of this website...',
              style: TextStyle(fontSize: 16.0),
            ),
            // More of the Terms and Conditions content goes here...

            // Contacting Us Section
            SizedBox(height: 40),
            Text(
              'CONTACTING US',
              style: TextStyle(
                fontSize: 22.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'If there are any questions regarding this privacy policy you may contact:',
              style: TextStyle(fontSize: 16.0),
            ),
            SizedBox(height: 20),
            Text(
              'Ayog Deepak – Founder of Hamara Hathras',
              style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'Office address: Indra Nagar Colony, Aligarh Road, Hathras (Uttar Pradesh) - 204101',
              style: TextStyle(fontSize: 16.0),
            ),
            SizedBox(height: 10),
            Text(
              'E-mail: ayogdeepak@gmail.com',
              style: TextStyle(fontSize: 16.0),
            ),
            SizedBox(height: 10),
            Text(
              'Mobile Number: +91 9897466612',
              style: TextStyle(fontSize: 16.0),
            ),
          ]),
        ));
  }
}
