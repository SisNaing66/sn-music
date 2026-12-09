import 'store.dart';

/// Code to native name. The order matches the columns in [_text].
const languages = {
  'my': 'မြန်မာ',
  'en': 'English',
  'th': 'ไทย',
  'zh': '中文',
  'ja': '日本語',
  'ko': '한국어',
  'hi': 'हिन्दी',
  'vi': 'Tiếng Việt',
  'id': 'Bahasa Indonesia',
  'es': 'Español',
};

String tr(String key, [Object? n]) {
  var column = languages.keys.toList().indexOf(store.language);
  if (column < 0) column = 1;
  final text = _text[key]?[column] ?? key;
  return n == null ? text : text.replaceAll('{n}', '$n');
}

const _text = <String, List<String>>{
  'home': ['ပင်မ', 'Home', 'หน้าแรก', '首页', 'ホーム', '홈', 'होम', 'Trang chủ', 'Beranda', 'Inicio'],
  'online': ['အွန်လိုင်း', 'Online', 'ออนไลน์', '在线', 'オンライン', '온라인', 'ऑनलाइन', 'Trực tuyến', 'Online', 'En línea'],
  'search': ['ရှာရန်', 'Search', 'ค้นหา', '搜索', '検索', '검색', 'खोजें', 'Tìm kiếm', 'Cari', 'Buscar'],
  'library': ['စာကြည့်တိုက်', 'Library', 'คลังเพลง', '音乐库', 'ライブラリ', '보관함', 'लाइब्रेरी', 'Thư viện', 'Koleksi', 'Biblioteca'],
  'settings': ['ဆက်တင်', 'Settings', 'การตั้งค่า', '设置', '設定', '설정', 'सेटिंग्स', 'Cài đặt', 'Setelan', 'Ajustes'],
  'morning': ['မင်္ဂလာနံနက်ခင်းပါ', 'Good morning', 'สวัสดีตอนเช้า', '早上好', 'おはようございます', '좋은 아침이에요', 'सुप्रभात', 'Chào buổi sáng', 'Selamat pagi', 'Buenos días'],
  'afternoon': ['မင်္ဂလာနေ့လယ်ခင်းပါ', 'Good afternoon', 'สวัสดีตอนบ่าย', '下午好', 'こんにちは', '좋은 오후예요', 'नमस्ते', 'Chào buổi chiều', 'Selamat siang', 'Buenas tardes'],
  'evening': ['မင်္ဂလာညနေခင်းပါ', 'Good evening', 'สวัสดีตอนเย็น', '晚上好', 'こんばんは', '좋은 저녁이에요', 'शुभ संध्या', 'Chào buổi tối', 'Selamat malam', 'Buenas noches'],
  'shuffleAll': ['အားလုံး ရောဖွင့်မယ်', 'Shuffle all', 'สุ่มเล่นทั้งหมด', '随机播放全部', 'すべてシャッフル', '전체 셔플', 'सभी शफ़ल करें', 'Phát ngẫu nhiên', 'Acak semua', 'Aleatorio'],
  'favorites': ['အကြိုက်', 'Favorites', 'รายการโปรด', '收藏', 'お気に入り', '즐겨찾기', 'पसंदीदा', 'Yêu thích', 'Favorit', 'Favoritos'],
  'count': ['{n} ပုဒ်', '{n} songs', '{n} เพลง', '{n} 首', '{n} 曲', '{n}곡', '{n} गाने', '{n} bài', '{n} lagu', '{n} canciones'],
  'phone': ['ဖုန်းထဲက', 'On phone', 'ในเครื่อง', '本机', '端末内', '휴대폰', 'फ़ोन में', 'Trong máy', 'Di ponsel', 'En el teléfono'],
  'recent': ['အသစ်ထည့်ထားတာ', 'Recently added', 'เพิ่มล่าสุด', '最近添加', '最近追加した曲', '최근 추가', 'हाल में जोड़े गए', 'Mới thêm', 'Baru ditambahkan', 'Añadido recientemente'],
  'trending': ['ခေတ်စားနေတာ', 'Trending', 'กำลังฮิต', '热门', '人気急上昇', '인기 급상승', 'ट्रेंडिंग', 'Thịnh hành', 'Sedang tren', 'Tendencias'],
  'radio': ['ရေဒီယို', 'Radio', 'วิทยุ', '电台', 'ラジオ', '라디오', 'रेडियो', 'Đài phát thanh', 'Radio', 'Radio'],
  'searchHint': ['သီချင်း ရှာရန်', 'Search songs', 'ค้นหาเพลง', '搜索歌曲', '曲を検索', '노래 검색', 'गाने खोजें', 'Tìm bài hát', 'Cari lagu', 'Buscar canciones'],
  'notFound': ['မတွေ့ပါ', 'Nothing found', 'ไม่พบ', '未找到', '見つかりません', '결과 없음', 'कुछ नहीं मिला', 'Không tìm thấy', 'Tidak ditemukan', 'Sin resultados'],
  'noSongs': ['သီချင်း မတွေ့ပါ', 'No songs yet', 'ยังไม่มีเพลง', '暂无歌曲', '曲がありません', '노래가 없어요', 'कोई गाना नहीं', 'Chưa có bài hát', 'Belum ada lagu', 'Aún no hay canciones'],
  'retry': ['ပြန်ကြိုးစားမယ်', 'Try again', 'ลองอีกครั้ง', '重试', '再試行', '다시 시도', 'फिर कोशिश करें', 'Thử lại', 'Coba lagi', 'Reintentar'],
  'noFav': ['အကြိုက်သီချင်း မရှိသေးပါ', 'No favorites yet', 'ยังไม่มีรายการโปรด', '暂无收藏', 'お気に入りはまだありません', '즐겨찾기가 없어요', 'अभी कोई पसंदीदा नहीं', 'Chưa có bài yêu thích', 'Belum ada favorit', 'Aún no hay favoritos'],
  'permission': ['သီချင်းဖတ်ခွင့် မရသေးပါ', 'Permission to read music is needed', 'ต้องอนุญาตให้อ่านเพลง', '需要读取音乐的权限', '音楽の読み取り許可が必要です', '음악 읽기 권한이 필요해요', 'संगीत पढ़ने की अनुमति चाहिए', 'Cần quyền đọc nhạc', 'Perlu izin membaca musik', 'Se necesita permiso para leer la música'],
  'netError': ['အင်တာနက် ချိတ်မရပါ', 'Cannot connect', 'เชื่อมต่อไม่ได้', '无法连接', '接続できません', '연결할 수 없어요', 'कनेक्ट नहीं हो सका', 'Không thể kết nối', 'Tidak dapat terhubung', 'No se puede conectar'],
  'select': ['ရွေးဖျက်', 'Select', 'เลือก', '选择', '選択', '선택', 'चुनें', 'Chọn', 'Pilih', 'Seleccionar'],
  'selected': ['{n} ပုဒ် ရွေးထား', '{n} selected', 'เลือก {n} เพลง', '已选 {n} 首', '{n} 曲を選択中', '{n}곡 선택됨', '{n} चुने गए', 'Đã chọn {n}', '{n} dipilih', '{n} seleccionadas'],
  'delete': ['ဖျက်မယ်', 'Delete', 'ลบ', '删除', '削除', '삭제', 'हटाएँ', 'Xóa', 'Hapus', 'Eliminar'],
  'cancel': ['မလုပ်တော့ပါ', 'Cancel', 'ยกเลิก', '取消', 'キャンセル', '취소', 'रद्द करें', 'Hủy', 'Batal', 'Cancelar'],
  'deleteAsk': ['{n} ပုဒ်ကို ဖုန်းထဲက အပြီးဖျက်မလား', 'Permanently delete {n} from this phone?', 'ลบ {n} เพลงออกจากเครื่องถาวรหรือไม่', '从手机中永久删除 {n} 首歌曲？', '{n} 曲を端末から完全に削除しますか？', '{n}곡을 휴대폰에서 완전히 삭제할까요?', '{n} गाने फ़ोन से हमेशा के लिए हटाएँ?', 'Xóa vĩnh viễn {n} bài khỏi máy?', 'Hapus permanen {n} lagu dari ponsel?', '¿Eliminar {n} del teléfono para siempre?'],
  'deleted': ['{n} ပုဒ် ဖျက်ပြီးပါပြီ', '{n} deleted', 'ลบแล้ว {n} เพลง', '已删除 {n} 首', '{n} 曲を削除しました', '{n}곡 삭제됨', '{n} हटाए गए', 'Đã xóa {n}', '{n} dihapus', '{n} eliminadas'],
  'notDeleted': ['မဖျက်ရသေးပါ', 'Not deleted', 'ยังไม่ได้ลบ', '未删除', '削除されませんでした', '삭제되지 않음', 'नहीं हटाया गया', 'Chưa xóa', 'Tidak dihapus', 'No se eliminó'],
  'addFav': ['အကြိုက်ထဲ ထည့်မယ်', 'Add to favorites', 'เพิ่มในรายการโปรด', '添加到收藏', 'お気に入りに追加', '즐겨찾기에 추가', 'पसंदीदा में जोड़ें', 'Thêm vào yêu thích', 'Tambah ke favorit', 'Añadir a favoritos'],
  'removeFav': ['အကြိုက်ထဲက ဖယ်မယ်', 'Remove from favorites', 'นำออกจากรายการโปรด', '取消收藏', 'お気に入りから削除', '즐겨찾기에서 삭제', 'पसंदीदा से हटाएँ', 'Bỏ yêu thích', 'Hapus dari favorit', 'Quitar de favoritos'],
  'language': ['ဘာသာစကား', 'Language', 'ภาษา', '语言', '言語', '언어', 'भाषा', 'Ngôn ngữ', 'Bahasa', 'Idioma'],
  'quality': ['အသံ အရည်အသွေး', 'Audio quality', 'คุณภาพเสียง', '音质', '音質', '음질', 'ऑडियो गुणवत्ता', 'Chất lượng âm thanh', 'Kualitas audio', 'Calidad de audio'],
  'low': ['နိမ့် (data သက်သာ)', 'Low (saves data)', 'ต่ำ (ประหยัดเน็ต)', '低（省流量）', '低（通信量節約）', '낮음 (데이터 절약)', 'कम (डेटा बचत)', 'Thấp (tiết kiệm dữ liệu)', 'Rendah (hemat data)', 'Baja (ahorra datos)'],
  'normal': ['ပုံမှန်', 'Normal', 'ปกติ', '标准', '標準', '보통', 'सामान्य', 'Bình thường', 'Normal', 'Normal'],
  'high': ['မြင့်', 'High', 'สูง', '高', '高', '높음', 'उच्च', 'Cao', 'Tinggi', 'Alta'],
  'youtube': ['YouTube မှာ ရှာမယ်', 'Search on YouTube', 'ค้นหาใน YouTube', '在 YouTube 上搜索', 'YouTube で検索', 'YouTube에서 검색', 'YouTube पर खोजें', 'Tìm trên YouTube', 'Cari di YouTube', 'Buscar en YouTube'],
  'qualityNote': ['ရေဒီယိုအတွက်သာ သက်ရောက်ပါတယ်။ တခြားသီချင်းတွေကို မူရင်းအတိုင်း ဖွင့်ပါတယ်။', 'Applies to radio only. Other songs play in their original quality.', 'ใช้กับวิทยุเท่านั้น เพลงอื่นเล่นตามคุณภาพต้นฉบับ', '仅适用于电台。其他歌曲按原始音质播放。', 'ラジオにのみ適用されます。他の曲は元の音質で再生されます。', '라디오에만 적용됩니다. 다른 곡은 원본 음질로 재생됩니다.', 'केवल रेडियो पर लागू। बाकी गाने मूल गुणवत्ता में चलते हैं।', 'Chỉ áp dụng cho đài. Bài khác phát theo chất lượng gốc.', 'Hanya untuk radio. Lagu lain diputar dengan kualitas asli.', 'Solo se aplica a la radio. Lo demás suena en su calidad original.'],
};
