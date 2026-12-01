import 'package:vellapili/http/loading_state.dart';
import 'package:vellapili/http/member.dart';
import 'package:vellapili/models_new/member/coin_like_arc/data.dart';
import 'package:vellapili/models_new/member/coin_like_arc/item.dart';
import 'package:vellapili/pages/common/common_list_controller.dart';

class MemberCoinArcController
    extends CommonListController<CoinLikeArcData, CoinLikeArcItem> {
  final dynamic mid;
  MemberCoinArcController({this.mid});

  @override
  void onInit() {
    super.onInit();
    queryData();
  }

  @override
  List<CoinLikeArcItem>? getDataList(CoinLikeArcData response) {
    return response.item;
  }

  @override
  Future<LoadingState<CoinLikeArcData>> customGetData() =>
      MemberHttp.coinArc(mid: mid, page: page);
}
