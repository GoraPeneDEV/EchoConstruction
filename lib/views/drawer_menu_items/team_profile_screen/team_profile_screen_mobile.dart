import 'package:adradio/backend/utils/custom_loading_api.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../backend/model/dashboard/team_model.dart';
import '../../../controller/drawer/team_controller/team_controller.dart';
import '../../../utils/basic_screen_imports.dart';

class TeamProfileScreenMobile extends StatelessWidget {
  const TeamProfileScreenMobile({super.key, required this.controller});
  final TeamController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PrimaryAppBar(
        Strings.profile,
        appbarSize: Dimensions.appBarHeight * .75,
        centerTitle: false,
      ),
      body: Obx(() => controller.isLoading
          ? const CustomLoadingAPI()
          : _bodyWidget(context)),
    );
  }

  Container _bodyWidget(BuildContext context) {
    Data data = controller.teamModel.data;
    String imagePath = "${data.baseUrl}/${data.imagePath}";
    return Container(
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.paddingHorizontalSize,
        ),
        child: ListView(
          children: [
            CircleAvatar(
              radius: MediaQuery.sizeOf(context).height * .15,
              backgroundColor: CustomColor.primaryLightColor,
              child: CircleAvatar(
                radius: MediaQuery.sizeOf(context).height * .145,
                backgroundImage:
                    NetworkImage('$imagePath/${controller.selectedTeam.image}'),
              ),
            ),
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
                          controller.selectedTeam.socialLinks.length, (i) {
                        return InkWell(
                          onTap: () {
                            _launchUrl(
                                controller.selectedTeam.socialLinks[i].link);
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
                                            '$imagePath/${controller.selectedTeam.socialLinks[i].image}'))),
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
                TitleHeading3Widget(
                    text: "${controller.selectedTeam.itemName} ~ "),
                TitleHeading4Widget(
                    text: controller.selectedTeam.itemDesignation,
                    color: Theme.of(context).primaryColor),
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
                    TitleHeading5Widget(text: controller.selectedTeam.itemAbout)
                  ],
                ),
              ),
            )
          ],
        ));
  }

  Future<void> _launchUrl(String url) async {
    if (!await launchUrl(Uri.parse(url))) {
      throw Exception('Could not launch $url');
    }
  }
}
