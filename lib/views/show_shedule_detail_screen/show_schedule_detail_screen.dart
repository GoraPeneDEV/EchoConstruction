import '../../../utils/basic_screen_imports.dart';
import '../../../utils/responsive_layout.dart';
import '../../controller/show_schedule_controller/show_schedule_controller.dart';
import 'show_schedule_detail_screen_mobile.dart';

class ShowScheduleDetailScreen extends StatelessWidget {
  ShowScheduleDetailScreen({super.key});

  final controller = Get.find<ShowScheduleController>();

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobileScaffold: ShowScheduleDetailScreenMobile(controller: controller),
    );
  }
}