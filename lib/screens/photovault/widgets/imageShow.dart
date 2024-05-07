import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/styles/consts.dart';
import 'package:nyoko/providers/photovault.dart';
import 'package:nyoko/providers/portfolio_p.dart';
import 'package:nyoko/providers/upload.dart';
import 'package:nyoko/screens/photovault/viewPicture.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class ImageShowElement extends StatefulWidget {
  //id and image url
  final String id;
  final int deliverableId;
  final String url;
  final String thumbnail;
  final String bookingStatus;
  const ImageShowElement(
      {super.key,
      required this.id,
      required this.bookingStatus,
      required this.deliverableId,
      required this.url,
      required this.thumbnail});

  @override
  State<ImageShowElement> createState() => _PortfolioElementState();
}

class _PortfolioElementState extends State<ImageShowElement> {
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
            height: 135,
            child: CachedNetworkImage(
              imageUrl: widget.url,
              placeholder: (context, url) => Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  image: DecorationImage(
                    image: widget.thumbnail != ''
                        ? NetworkImage(widget.thumbnail)
                        : const NetworkImage('https://via.placeholder.com/150'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              imageBuilder: (context, imageProvider) => Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  image: DecorationImage(
                    image: imageProvider,
                    fit: BoxFit.cover,
                    opacity: is_selected ? 0.5 : 1,
                  ),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.grey[300],
                ),
                child: const Center(
                  child: Icon(
                    Icons.error,
                    color: ColorConsts.kCardsColor,
                  ),
                ),
              ),
            ),
          ),
          is_selected && widget.bookingStatus == 'Confirmed'
              ? Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    height: 50,
                    width: 50,
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(66, 255, 255, 255),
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
                              Provider.of<PhotoVaultP>(context, listen: false)
                                  .deleteFile(
                                    //convert to int
                                    widget.deliverableId, int.parse(widget.id),
                                  )
                                  .then((value) => {
                                        setState(() {
                                          is_loading = false;
                                          is_selected = false;
                                        }),
                                      })
                            },
                          ),
                  ),
                )
              : Container(),
          Positioned(
              bottom: 0,
              left: 0,
              child: Text(
                widget.url.split('/').last,
                style: const TextStyle(
                  overflow: TextOverflow.ellipsis,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  fontFamily: kFontFamily,
                ),
              ))
        ],
      ),
    );
  }
}
