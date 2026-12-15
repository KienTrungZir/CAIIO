// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'CAIIO';

  @override
  String get appTagline => 'Nhận diện món ăn AI & Tính calo thông minh';

  @override
  String get navHome => 'Trang chủ';

  @override
  String get navScan => 'Quét AI';

  @override
  String get navSearch => 'Món ăn';

  @override
  String get navStats => 'Thống kê';

  @override
  String get navSettings => 'Cài đặt';

  @override
  String get todayCalories => 'Calo hôm nay';

  @override
  String caloriesRemaining(int count) {
    return 'Còn lại $count kcal';
  }

  @override
  String caloriesExceeded(int count) {
    return 'Vượt quá $count kcal';
  }

  @override
  String get consumed => 'Đã nạp';

  @override
  String get target => 'Mục tiêu';

  @override
  String get carbs => 'Tinh bột';

  @override
  String get protein => 'Đạm';

  @override
  String get fat => 'Chất béo';

  @override
  String get fiber => 'Chất xơ';

  @override
  String get todayMeals => 'Bữa ăn hôm nay';

  @override
  String get noMealsYet =>
      'Chưa có bữa ăn nào hôm nay. Hãy nhấn Quét AI hoặc Món ăn để thêm!';

  @override
  String get breakfast => 'Bữa sáng';

  @override
  String get lunch => 'Bữa trưa';

  @override
  String get dinner => 'Bữa tối';

  @override
  String get snack => 'Bữa phụ';

  @override
  String get liveScanTitle => 'CAIIO Quét Trực Tiếp';

  @override
  String get liveMode => 'Quay trực tiếp';

  @override
  String get photoMode => 'Chụp ảnh';

  @override
  String detectedFoods(int count) {
    return 'Món ăn nhận diện ($count)';
  }

  @override
  String get tapFoodForDetails =>
      'Chạm vào nhãn món ăn bất kỳ để xem thông tin dinh dưỡng chi tiết';

  @override
  String get analyzingFrame => 'Đang phân tích món ăn bằng AI...';

  @override
  String get cameraUnavailable =>
      'Thiết bị/máy ảo chưa có camera. Bạn có thể chạy Quét Live mô phỏng hoặc chọn ảnh từ thư viện.';

  @override
  String get runDemoScan => 'Chạy Quét Live mẫu';

  @override
  String get pickFromGallery => 'Chọn ảnh';

  @override
  String get capturePhoto => 'Chụp ảnh';

  @override
  String get stopLiveScan => 'Tạm dừng quét';

  @override
  String get startLiveScan => 'Bắt đầu quét live';

  @override
  String get foodDetailTitle => 'Chi tiết dinh dưỡng';

  @override
  String get servingSize => 'Khẩu phần';

  @override
  String servingsCount(String count) {
    return '$count khẩu phần';
  }

  @override
  String get addToMeal => 'Thêm vào bữa ăn';

  @override
  String addedToMeal(String food, String meal) {
    return 'Đã thêm $food vào $meal';
  }

  @override
  String get nutriScore => 'Điểm dinh dưỡng';

  @override
  String get ingredients => 'Thành phần chính';

  @override
  String get healthTip => 'Gợi ý dinh dưỡng';

  @override
  String get searchHint => 'Tìm phở, cơm tấm, bánh mì, salad...';

  @override
  String get allCategories => 'Tất cả';

  @override
  String get vietnameseFood => 'Món Việt';

  @override
  String get healthyFood => 'Lành mạnh';

  @override
  String get fastFood => 'Đồ ăn nhanh';

  @override
  String get drinks => 'Đồ uống';

  @override
  String get weeklyCalories => 'Lượng calo 7 ngày qua';

  @override
  String get macroBreakdown => 'Tỷ lệ dinh dưỡng hôm nay';

  @override
  String get averageDaily => 'Trung bình/ngày';

  @override
  String get streakDays => 'Chuỗi ngày chuẩn';

  @override
  String daysUnit(int count) {
    return '$count ngày';
  }

  @override
  String get settingsTitle => 'Cài đặt & Hồ sơ';

  @override
  String get appearance => 'Giao diện';

  @override
  String get darkMode => 'Chế độ tối';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get vietnamese => 'Tiếng Việt';

  @override
  String get english => 'English';

  @override
  String get bodyProfile => 'Hồ sơ cơ thể & Mục tiêu (BMR/TDEE)';

  @override
  String get editProfile => 'Chỉnh sửa hồ sơ';

  @override
  String get weightKg => 'Cân nặng (kg)';

  @override
  String get heightCm => 'Chiều cao (cm)';

  @override
  String get ageYears => 'Tuổi';

  @override
  String get gender => 'Giới tính';

  @override
  String get male => 'Nam';

  @override
  String get female => 'Nữ';

  @override
  String get goal => 'Mục tiêu';

  @override
  String get goalLose => 'Giảm cân';

  @override
  String get goalMaintain => 'Giữ cân';

  @override
  String get goalGain => 'Tăng cơ';

  @override
  String get saveProfile => 'Lưu & Tính lại mục tiêu';

  @override
  String dailyGoalUpdated(int kcal) {
    return 'Đã cập nhật mục tiêu ngày: $kcal kcal';
  }

  @override
  String get retry => 'Thử lại';

  @override
  String get errorGeneric => 'Đã có lỗi xảy ra. Vui lòng thử lại.';

  @override
  String get delete => 'Xóa';

  @override
  String confidence(int percent) {
    return 'Độ chính xác $percent%';
  }

  @override
  String get quickAdd => 'Thêm nhanh';

  @override
  String get clearAllMeals => 'Xóa nhật ký hôm nay';
}
