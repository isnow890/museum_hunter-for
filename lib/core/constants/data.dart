import 'dart:io';
import '../services/remote_config/remote_config_service.dart';

// 로컬 개발용 IP 설정
const String androidLocalIp = '10.0.2.2:8031';
const String iosLocalIp = '127.0.0.1:8031';
const String webLocalIp = '127.0.0.1:8031';

// 로컬 개발 모드 플래그 (true로 설정하면 로컬 서버 사용)
const bool useLocalServer = false;

String get baseUrl {
  if (useLocalServer) {
    if (Platform.isAndroid) {
      return 'http://$androidLocalIp';
    } else if (Platform.isIOS) {
      return 'http://$iosLocalIp';
    } else {
      return 'http://$webLocalIp';
    }
  }
  return RemoteConfigService.instance.apiUrl;
}

const CANNOT_PROCESS_DATA_MESSAGE = '데이터를 처리하지 못했습니다.';
const CANNOT_GET_DATA_MESSAGE = '데이터를 가져오지 못했습니다.';
const ERROR_OCCURRED = '처리 도중 에러가 발생하였습니다.';
const CONNECTION_TIME_OUT = 30000;
const RECEIVE_TIME_OUT = 60000;

// 스켈레톤 로딩 애니메이션 설정
const Duration SKELETON_TRANSITION_DURATION = Duration(milliseconds: 1500);

const CANNOT_CONNECT_THE_SERVER = '현재 서버에 접속 할 수 없습니다.';
const NETWORK_CONNECTION_UNSTABLE = '네트워크 연결이 원활하지 않습니다.\n잠시 후 다시 시도해주세요.';
const NETWORK_CONNECTION_UNSTABLE_TITLE = '연결 오류';

const NAVER_BLOG_API_URL = 'https://openapi.naver.com/v1/search/blog.json';

const REQUEST_ADD_NEW_PLACE_URL =
    'https://docs.google.com/forms/d/e/1FAIpQLScbfbk8PS7mRreQcPuqMzQnJqymsDxKOSnU80mcvprzNtKxnQ/viewform?usp=dialog';

const REPORT_WRONG_PLACE_INFORMATION_URL =
    'https://docs.google.com/forms/d/e/1FAIpQLSeYFAb-jO9gqD0_ND5y4_Z-oDMUw-mBG_2ou1t3_ZYmr2CAyw/viewform?usp=pp_url';
const REPORT_WRONG_PLACE_INFORMATION_URL_PLACE_NO = 'entry.1806459166';
const REPORT_WRONG_PLACE_INFORMATION_URL_PLACE_NAME = 'entry.1290062398';
