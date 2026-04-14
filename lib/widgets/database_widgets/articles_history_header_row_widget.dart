import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:myapp/style/colors.dart';

class ArticlesHistoryHeaderRowWidget extends StatelessWidget {
 

  const ArticlesHistoryHeaderRowWidget({super.key});

  @override
  Widget build(BuildContext context) {
    Widget rowTableSpacer = Expanded(
      flex: 1,
      child: FractionallySizedBox(
        widthFactor: 0.05,
        heightFactor: 0.7,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.0),
                Colors.black.withOpacity(0.5),
                Colors.black.withOpacity(0.0),
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        ),
      ),
    );

    TextStyle headerRowTextStyle = TextStyle(
      fontSize: 15,
      fontFamily: 'TT Days Sans',
      fontWeight: FontWeight.w600,
      color: mainBlue,
    );

    return Expanded(
      flex: 1,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double containerHeight = constraints.maxHeight;
          final double blurRadius = containerHeight * 0.1;
          final double spreadRadius = containerHeight * 0.05;
          return Container(
            decoration: BoxDecoration(
              color: mainGrey,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: blurRadius,
                  spreadRadius: spreadRadius,
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(flex: 1, child: Container()),

                Expanded(
                  flex: 2,
                  child: Center(child: Text("№", style: headerRowTextStyle)),
                ),

                rowTableSpacer,

                Expanded(
                  flex: 6,
                  child: Center(
                    child: 
                    Text("Lot", style: headerRowTextStyle),
                  ),
                ),

                rowTableSpacer,

                Expanded(
                  flex: 40,
                  child: Center(
                    child: 
                    Text( 
                      "Поставщик",
                      style: headerRowTextStyle,
                    ),
                  ),
                ),

                rowTableSpacer,

                Expanded(
                  flex: 8,
                  child: Center(
                    child: Text("Бренд", style: headerRowTextStyle),
                  ),
                ),

                rowTableSpacer,

                Expanded(
                  flex: 10,
                  child: Center(
                    child: Text("Количество", style: headerRowTextStyle),
                  ),
                ),

                rowTableSpacer,

                Expanded(
                  flex: 4,
                  child: Center(child: Text("Цена", style: headerRowTextStyle)),
                ),

                rowTableSpacer,

                Expanded(
                  flex: 10,
                  child: Center(
                    child: Text("Дата", style: headerRowTextStyle),
                  ),
                ),

                Expanded(flex: 1, child: Container()),
              ],
            ),
          );
        },
      ),
    );
  }
}
