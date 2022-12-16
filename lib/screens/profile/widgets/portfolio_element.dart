import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/providers/portfolio_p.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class PortfolioElement extends StatefulWidget {
  //id and image url
  final String id;
  final String url;
  const PortfolioElement({super.key, required this.id, required this.url});

  @override
  State<PortfolioElement> createState() => _PortfolioElementState();
}

class _PortfolioElementState extends State<PortfolioElement> {
  bool is_selected = false;
  bool is_loading = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () => {
        setState(() {
          is_selected = !is_selected;
        })
      },
      onDoubleTap: () => {
        setState(() {
          if (is_selected) {
            is_selected = false;
            is_loading = false;
          }
        })
      },
      child: Stack(
        children: [
          Container(
            height: 300,
            width: 350,
            decoration: BoxDecoration(
              color: kPortfolioButtonColor,
              borderRadius: BorderRadius.circular(20),
              image: DecorationImage(
                image: NetworkImage(
                  widget.url,
                ),
                opacity: is_selected ? 0.5 : 1,
                fit: BoxFit.cover,
              ),
            ),
          ),
          is_selected
              ? Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    height: 50,
                    width: 50,
                    decoration: BoxDecoration(
                      color: Color.fromARGB(66, 255, 255, 255),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: is_loading
                        ? Center(
                            child: Shimmer.fromColors(
                              baseColor: Colors.white,
                              highlightColor: Colors.grey,
                              child: const Icon(
                                Icons.delete_outline,
                                color: Colors.white,
                              ),
                            ),
                          )
                        : IconButton(
                            icon: const Icon(Icons.delete_outline),
                            color: Colors.white,
                            onPressed: () => {
                              setState(() {
                                is_loading = true;
                              }),
                              Provider.of<Portfolio_P>(context, listen: false)
                                  .deletePortfolio(
                                //convert to int
                                int.parse(widget.id),
                              )
                            },
                          ),
                  ),
                )
              : Container(),
        ],
      ),
    );
  }
}
