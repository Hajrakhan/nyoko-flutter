import 'package:flutter/material.dart';
import 'package:nyoko/models/portfolio.dart';
import 'package:nyoko/providers/portfolio_p.dart';
import 'package:nyoko/screens/profile/widgets/p_add_btn.dart';
import 'package:nyoko/screens/profile/widgets/portfolio_element.dart';
import 'package:provider/provider.dart';

class PotfolioWidget extends StatelessWidget {
  const PotfolioWidget({super.key});

  @override
  Widget build(BuildContext context) {
    List<PortfolioModel> portfolio =
        Provider.of<Portfolio_P>(context).getPortfolio;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SingleChildScrollView(
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: portfolio.length + 1,
          gridDelegate: //auto increase the main axis count
              const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 300,
            childAspectRatio: 1 / 1,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
          ),
          itemBuilder: (context, index) {
            if (index == 0) {
              return PortfolioButton(context);
            }
            return PortfolioElement(
              url: portfolio[index - 1].file,
              id: portfolio[index - 1].id.toString(),
            );
          },
        ),
      ),
    );
  }
}
