import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/bookmark.dart';

Widget SaveUserTile(BookmarkedUserModel user, BuildContext context) {
  return GestureDetector(
    onTap: () {
      Navigator.pushNamed(context, '/photographer',
          arguments: user.bookmarkedUser.id);
    },
    child: Container(
      margin: EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(10),
      ),
      //user image cover image full name and location
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  image: DecorationImage(
                    image: user.bookmarkedUser.coverPhoto != null
                        ? NetworkImage(user.bookmarkedUser.coverPhoto!)
                        : const NetworkImage(
                            'https://images.unsplash.com/photo-1610000000000-000000000000?ixid=MnwxMjA3fDB8MHx0b3BpYy1mZWVkfDEwfE1hY3JvLURpZ2l0YWx8ZW58MHx8MHx8&ixlib=rb-1.2.1'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                bottom: 10,
                left: 10,
                right: 10,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: kAccentColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Container(
                        height: 50,
                        width: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          image: DecorationImage(
                            image:
                                NetworkImage(user.bookmarkedUser.profilePhoto!),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${user.bookmarkedUser.firstName} ${user.bookmarkedUser.lastName}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${user.bookmarkedUser.homeLocation}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
