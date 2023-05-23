import 'package:flutter/material.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/models/reviews.dart';
import 'package:nyoko/providers/reviewsp.dart';
import 'package:nyoko/screens/reviews/widgets/reviewCard.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';

class ReviewsScreen extends StatefulWidget {
  //optional user id to get reviews for a specific user
  final String? userId;
  const ReviewsScreen({super.key, this.userId});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  List<Review> reviews = [];
  int count = 0;
  double avrage = 0.0;
  bool loading = true;
  @override
  void initState() {
    super.initState();
    Provider.of<ReviewsProvider>(context, listen: false)
        .fetchReviewsCountandAvrage(int.parse(widget.userId!))
        .then((value) {
      setState(() {
        avrage = value[0];
        count = value[1];
        Provider.of<ReviewsProvider>(context, listen: false).reviews = reviews;
        loading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: TopBar(title: "NYOKO", logedIn: true)),
      body: SingleChildScrollView(
        child: loading
            ? Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 10),
                        Text(
                          "Avrage rating: $avrage",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          "Total reviews: $count",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      children: [
                        for (var i = 0; i < reviews.length; i++)
                          reviewCard(reviews[i])
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
