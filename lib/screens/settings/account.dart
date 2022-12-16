import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/container.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/screens/settings/widgets/settingTile.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:nyoko/widgets/topbar.dart';

class AccountScreen extends StatelessWidget {
  static const routeName = '/account';
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kBackgroundColor,
        elevation: 0,
        title: TopBar(
          title: 'NYOKO',
          logedIn: false,
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              settingTile(
                  title: 'Revenue',
                  icon: const Icon(
                    Icons.attach_money_outlined,
                    color: Colors.white,
                  ),
                  onTap: () {}),
              const Divider(
                color: Colors.white,
                thickness: 1,
              ),
              settingTile(
                  title: 'Storage',
                  icon: const Icon(
                    Icons.storage_outlined,
                    color: Colors.white,
                  ),
                  onTap: () {}),
              const Divider(
                color: Colors.white,
                thickness: 1,
              ),
              settingTile(
                  title: 'Payment Methods',
                  icon: const Icon(
                    Icons.payment_outlined,
                    color: Colors.white,
                  ),
                  onTap: () {}),
              const Divider(
                color: Colors.white,
                thickness: 1,
              ),
              settingTile(
                  title: 'Change Email',
                  icon: const Icon(
                    Icons.email_outlined,
                    color: Colors.white,
                  ),
                  onTap: () {}),
              const Divider(
                color: Colors.white,
                thickness: 1,
              ),
              settingTile(
                  title: 'Change Password',
                  icon: const Icon(
                    Icons.lock_outlined,
                    color: Colors.white,
                  ),
                  onTap: () {}),
              const Divider(
                color: Colors.white,
                thickness: 1,
              ),
              settingTile(
                  title: 'Change Username',
                  icon: const Icon(
                    Icons.person_outline,
                    color: Colors.white,
                  ),
                  onTap: () {}),
              const Divider(
                color: Colors.white,
                thickness: 1,
              ),
              settingTile(
                  title: 'Change Currency',
                  icon: const Icon(
                    Icons.attach_money_outlined,
                    color: Colors.white,
                  ),
                  onTap: () {}),
              const Divider(
                color: Colors.white,
                thickness: 1,
              ),
              settingTile(
                  title: 'Delete Account',
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.white,
                  ),
                  onTap: () {}),
              const Divider(
                color: Colors.white,
                thickness: 1,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const BottomBar(currentIndex: 3),
    );
  }
}
