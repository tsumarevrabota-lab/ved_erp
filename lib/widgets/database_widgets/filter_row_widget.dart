import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:myapp/style/colors.dart';

class FilterRowWidet extends StatelessWidget {
  const FilterRowWidet({super.key});

  @override
  Widget build(BuildContext context) {
    BoxDecoration tableFilterDecoration = BoxDecoration(
      color: addGreyLight,
      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 2)],
      borderRadius: BorderRadius.circular(3),
      border: Border.all(width: 1, color: mainBlue),
    );

    TextStyle tableActionsTextStyle = TextStyle(
      fontSize: 14,
      fontFamily: 'TT Days Sans',
      color: mainBlue,
    );

    Widget rowFilterSpacer = Expanded(flex: 1, child: Container());

    return Expanded(
      flex: 1,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints){
          final double containerHeight = constraints.maxHeight;
          final double blurRadius = containerHeight * 0.1;
      final double spreadRadius = containerHeight * 0.05; 

        return Container(
          decoration: BoxDecoration(
            color: addGreyLight,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: blurRadius,
                spreadRadius: spreadRadius,
          
              )
            ],
            borderRadius: BorderRadius.only(topLeft: Radius.circular(containerHeight * 0.1), topRight: Radius.circular(containerHeight * 0.1)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              rowFilterSpacer,
          
              Expanded(
                flex: 7,
                child: FractionallySizedBox(
                  heightFactor: 0.5,
                  alignment: Alignment.center,
                  child: Container(
                    decoration: tableFilterDecoration,
                    child: Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: Center(
                            child: FractionallySizedBox(
                              heightFactor: 0.5,
                              child: AspectRatio(
                                aspectRatio: 1,
                                child: Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(width: 1, color: mainBlue),
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
          
                        Expanded(
                          flex: 8,
                          child: Center(
                            child: Text(
                              "Выбрать действие",
                              style: tableActionsTextStyle,
                            ),
                          ),
                        ),
          
                        Expanded(flex: 1, child: Icon(Icons.keyboard_arrow_down)),
                      ],
                    ),
                  ),
                ),
              ),
          
              Expanded(child: Container(), flex: 30),
          
              Expanded(
                flex: 4,
                child: FractionallySizedBox(
                  heightFactor: 0.5,
                  alignment: Alignment.center,
                  child: Container(
                    decoration: tableFilterDecoration,
                    child: Row(
                      children: [
                        Expanded(flex: 1, child: Center(child: Icon(Icons.search))),
          
                        Expanded(
                          flex: 4,
                          child: Center(
                            child: Text("Фильтры", style: tableActionsTextStyle),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          
              rowFilterSpacer,
          
              Expanded(
                flex: 6,
                child: FractionallySizedBox(
                  heightFactor: 0.5,
                  alignment: Alignment.center,
                  child: Container(
                    decoration: tableFilterDecoration,
                    child: Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: Image.asset("assets/images/excel_icon.png"),
                        ),
          
                        Expanded(
                          flex: 4,
                          child: Center(
                            child: Text(
                              "Экспорт в EXCEL",
                              style: tableActionsTextStyle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          
              rowFilterSpacer,
            ],
          ),
        );
        }
      ),
    );
  }
}
