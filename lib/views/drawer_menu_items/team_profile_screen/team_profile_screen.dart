import '../../../controller/drawer/team_controller/team_controller.dart';
import '../../../utils/basic_screen_imports.dart';
import '../../../utils/responsive_layout.dart';
import 'team_profile_screen_mobile.dart';

class TeamProfileScreen extends StatelessWidget {
  TeamProfileScreen({super.key});

  final controller = Get.find<TeamController>();

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobileScaffold: TeamProfileScreenMobile(controller: controller),
    );
  }
}