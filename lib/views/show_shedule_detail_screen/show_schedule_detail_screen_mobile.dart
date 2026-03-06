import 'package:adradio/backend/utils/custom_loading_api.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../utils/basic_screen_imports.dart';
import '../../backend/model/dashboard/show_schedule_model.dart';
import '../../controller/show_schedule_controller/show_schedule_controller.dart';

class ShowScheduleDetailScreenMobile extends StatelessWidget {
  const ShowScheduleDetailScreenMobile({super.key, required this.controller});
  final ShowScheduleController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PrimaryAppBar(
        Strings.schedule,
        appbarSize: Dimensions.appBarHeight * .75,
        centerTitle: false,
      ),
      body: Obx(() => controller.isLoading
          ? const CustomLoadingAPI()
          : _bodyWidget(context)),
    );
  }

  Container _bodyWidget(BuildContext context) {
    Data data = controller.showScheduleModel.data;
    String imagePath = "${data.baseUrl}/${data.imagePath}";
    return Container(
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.paddingHorizontalSize,
        ),
        child: ListView(
          children: [
            Image.network(
                '$imagePath/${controller.selectedSchedule.image}'),

            verticalSpace(Dimensions.paddingVerticalSize * .5),
            Center(
              child: Container(
                  alignment: Alignment.center,
                  height: Dimensions.buttonHeight * .5,
                  padding: EdgeInsets.symmetric(
                      horizontal: Dimensions.paddingHorizontalSize * .2),
                  child: Row(
                    mainAxisAlignment: mainCenter,
                    children: [
                      ...List.generate(
                          controller.selectedSchedule.socialLinks.length, (i) {
                        return InkWell(
                          onTap: () {
                            _launchUrl(controller
                                .selectedSchedule.socialLinks[i].link);
                          },
                          child: SizedBox(
                              height: Dimensions.buttonHeight * .5,
                              child: Container(
                                padding: EdgeInsets.all(4),
                                height: Dimensions.buttonHeight * .5,
                                width: Dimensions.widthSize * 3,
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Theme.of(context)
                                        .scaffoldBackgroundColor,
                                    image: DecorationImage(
                                        image: NetworkImage(
                                            '$imagePath/${controller.selectedSchedule.socialLinks[i].image}'))),
                              )),
                        );
                      })
                    ],
                  )),
            ),
            verticalSpace(Dimensions.paddingVerticalSize * .3),
            Column(
              crossAxisAlignment: crossStart,
              mainAxisAlignment: mainStart,
              children: [
                TitleHeading3Widget(text: controller.selectedSchedule.name),
                TitleHeading4Widget(
                  textAlign: TextAlign.start,
                  padding: EdgeInsets.symmetric(
                    horizontal: Dimensions.paddingHorizontalSize * .2
                  ),
                    text: controller.selectedSchedule.host,
                  color: Theme.of(context).primaryColor,
                ),
              ],
            ),
            verticalSpace(Dimensions.paddingVerticalSize * .3),
            Card(
              elevation: 1,
              shadowColor: Theme.of(context).primaryColor.withValues(alpha: .5),
              color: Theme.of(context).scaffoldBackgroundColor,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    TitleHeading5Widget(
                        text: controller.selectedSchedule.description),
                    // PrimaryButton(
                    //   icon: Icon(
                    //     Icons.email_outlined,
                    //     size: Dimensions.iconSizeDefault,
                    //     color: CustomColor.whiteColor,
                    //   ),
                    //   onPressed: () async {
                    //     debugPrint(controller.selectedSchedule.chatLink);
                    //     if (!await launchUrl(
                    //         Uri.parse(controller.selectedSchedule.chatLink))) {
                    //       throw Exception(
                    //           'Could not launch ${controller.selectedSchedule.chatLink}');
                    //     }
                    //   },
                    //   title: Strings.joinChat
                    // ),
                  ],
                ),
              ),
            ),

            verticalSpace(Dimensions.paddingVerticalSize * .4),

            Row(
              mainAxisSize: mainMin,
              children: [

                TitleHeading3Widget(
                    text: Strings.startTime),
                TitleHeading3Widget(
                    text: ":"),

                Expanded(
                  child: TitleHeading4Widget(
                      textAlign: TextAlign.start,
                      padding: EdgeInsets.symmetric(
                          horizontal: Dimensions.paddingHorizontalSize * .2
                      ),
                      text: controller.selectedSchedule.startTime
                  ),
                ),
              ],
            ),

            verticalSpace(Dimensions.paddingVerticalSize * .4),

            Row(
              mainAxisSize: mainMin,
              children: [

                TitleHeading3Widget(
                    text: Strings.endTime),
                TitleHeading3Widget(
                    text: ":"),

                Expanded(
                  child: TitleHeading4Widget(
                      textAlign: TextAlign.start,
                      padding: EdgeInsets.symmetric(
                          horizontal: Dimensions.paddingHorizontalSize * .2
                      ),
                      text: controller.selectedSchedule.endTime
                  ),
                ),
              ],
            ),

            verticalSpace(Dimensions.paddingVerticalSize),
            PrimaryButton(
                icon: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Icon(
                    Icons.email_outlined,
                    size: Dimensions.iconSizeDefault,
                    color: CustomColor.whiteColor,
                  ),
                ),
                onPressed: () async {
                  debugPrint(controller.selectedSchedule.chatLink);
                  if (!await launchUrl(
                      Uri.parse(controller.selectedSchedule.chatLink))) {
                    throw Exception(
                        'Could not launch ${controller.selectedSchedule.chatLink}');
                  }
                },
                title: Strings.joinChat
            ),
          ],
        ));
  }

  Future<void> _launchUrl(String url) async {
    if (!await launchUrl(Uri.parse(url))) {
      throw Exception('Could not launch $url');
    }
  }
}
