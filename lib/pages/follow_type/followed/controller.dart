import 'package:vellapili/http/loading_state.dart';
import 'package:vellapili/http/user.dart';
import 'package:vellapili/models_new/follow/data.dart';
import 'package:vellapili/pages/follow_type/controller.dart';

class FollowedController extends FollowTypeController {
  @override
  Future<LoadingState<FollowData>> customGetData() =>
      UserHttp.followedUp(mid: mid, pn: page);
}
