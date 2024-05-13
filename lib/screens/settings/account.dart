import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/account/blocked.dart';
import 'package:nyoko/screens/account/change_currency.dart';
import 'package:nyoko/screens/account/change_email.dart';
import 'package:nyoko/screens/account/change_password.dart';
import 'package:nyoko/screens/account/change_username.dart';
import 'package:nyoko/screens/account/delete_account.dart';
import 'package:nyoko/screens/account/revenue.dart';
import 'package:nyoko/screens/common/invite.dart';
import 'package:nyoko/screens/settings/widgets/settingTile.dart';
import 'package:nyoko/widgets/backbutton_icon.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';

class AccountScreen extends StatelessWidget {
  static const routeName = 'account';
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    bool isLogedIn = Provider.of<Authentication>(context).isAuth;
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
    return Scaffold(
      appBar: AppBar(
        leading: backButton((context)),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(
              left: AlignmentConstants.horizontalPadding,
              right: AlignmentConstants.horizontalPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                height: 20,
              ),
              const Text(
                'YOUR ACCOUNT',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: ColorConsts.kBodyTextColor,
                ),
              ),
              const SizedBox(
                height: 40,
              ),
              if (isPhotographer)
                settingTile(
                    title: 'Revenue',
                    icon: const Icon(
                      Icons.attach_money_outlined,
                      color: ColorConsts.kBodyTextColor,
                    ),
                    onTap: () {
                      PersistentNavBarNavigator.pushNewScreen(context,
                          screen: RevenueScreen());
                      // GoRouter.of(context).push('/${RevenueScreen.routeName}');
                    }),
              if (isPhotographer)
                const Divider(
                  color: ColorConsts.kCardsColor,
                  thickness: 0.3,
                ),
              settingTile(
                  title: 'Change Email',
                  icon: const Icon(
                    Icons.email_outlined,
                    color: ColorConsts.kBodyTextColor,
                  ),
                  onTap: () {
                    PersistentNavBarNavigator.pushNewScreen(context,
                        screen: ChangeEmail());
                    // GoRouter.of(context).push('/${ChangeEmail.routeName}');
                  }),
              const Divider(
                color: ColorConsts.kCardsColor,
                thickness: 0.3,
              ),
              settingTile(
                  title: 'Change Password',
                  icon: const Icon(
                    Icons.lock_outlined,
                    weight: 0.001,
                    color: ColorConsts.kBodyTextColor,
                  ),
                  onTap: () {
                    PersistentNavBarNavigator.pushNewScreen(context,
                        screen: ChangePassword());
                    // GoRouter.of(context).push('/${ChangePassword.routeName}');
                  }),
              const Divider(
                color: ColorConsts.kCardsColor,
                thickness: 0.3,
              ),
              settingTile(
                  title: 'Change Username',
                  icon: const Icon(
                    Icons.person_outline,
                    color: ColorConsts.kBodyTextColor,
                  ),
                  onTap: () {
                    PersistentNavBarNavigator.pushNewScreen(context,
                        screen: ChangeUsername());
                    // GoRouter.of(context).push('/${ChangeUsername.routeName}');
                  }),
              const Divider(
                color: ColorConsts.kCardsColor,
                thickness: 0.3,
              ),
              settingTile(
                  title: 'Change Currency',
                  icon: const Icon(
                    Icons.attach_money_outlined,
                    color: ColorConsts.kBodyTextColor,
                  ),
                  onTap: () {
                    PersistentNavBarNavigator.pushNewScreen(context,
                        screen: ChangeCurrency());
                    // GoRouter.of(context).push('/${ChangeCurrency.routeName}');
                  }),
              const Divider(
                color: ColorConsts.kCardsColor,
                thickness: 0.3,
              ),
              settingTile(
                  title: 'Blocked',
                  icon: const Icon(
                    Icons.block,
                    color: ColorConsts.kBodyTextColor,
                  ),
                  onTap: () {
                    PersistentNavBarNavigator.pushNewScreen(context,
                        screen: BlockedUsers());
                    // GoRouter.of(context).push('/${BlockedUsers.routeName}');
                  }),
              const Divider(
                color: ColorConsts.kCardsColor,
                thickness: 0.3,
              ),
              settingTile(
                  title: 'Delete Account',
                  icon: const Icon(
                    Icons.delete,
                    color: ColorConsts.kBodyTextColor,
                  ),
                  onTap: () {
                    PersistentNavBarNavigator.pushNewScreen(context,
                        screen: DeleteAccount());
                    // GoRouter.of(context).push('/${DeleteAccount.routeName}');
                  }),
              const Divider(
                color: ColorConsts.kCardsColor,
                thickness: 0.3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
