import 'package:vellapili/http/loading_state.dart';
import 'package:vellapili/http/user.dart';
import 'package:vellapili/models_new/follow/data.dart';
import 'package:vellapili/pages/follow_type/controller.dart';

class FollowSameController extends FollowTypeController {
  @override
  Future<LoadingState<FollowData>> customGetData() =>
      UserHttp.sameFollowing(mid: mid, pn: page);
}
