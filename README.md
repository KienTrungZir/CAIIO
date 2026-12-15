# CAIIO — AI Food Recognition & Calorie Tracker (Flutter)

Ứng dụng di động nhận diện món ăn thông minh bằng **Live Camera AI / Photo Scan (Google ML Kit & TFLite)**, ước lượng calo & dinh dưỡng (Carb, Protein, Fat, Fiber), tính điểm **Nutri-Score (A–E)** và theo dõi nhật ký ăn uống cá nhân hóa theo **BMR/TDEE**.

---

## Tính năng chính
1. **CAIIO Live Scan (Quay camera trực tiếp & Nhận diện nhiều món):**
   - Quét trực tiếp từ camera hoặc chọn ảnh từ thư viện.
   - Khoanh vùng & hiển thị nhãn **tên món ăn + lượng calo từng món + độ tin cậy (%)** ngay trên khung hình.
   - Chạm trực tiếp vào nhãn món ăn trên khung hình hoặc danh sách bên dưới để mở **Thông tin dinh dưỡng chi tiết**.
2. **Chi tiết dinh dưỡng & Khẩu phần thông minh:**
   - Thanh trượt chỉnh khẩu phần (`0.5x` – `3.0x`), tự động tính lại Calo, Carb, Protein, Fat, Chất xơ.
   - Chấm điểm sức khỏe **Nutri-Score (A–E)**, thành phần chính và gợi ý dinh dưỡng.
3. **Trang chủ (Dashboard) & Nhật ký bữa ăn:**
   - Vòng tròn tiến độ calo trong ngày, cảnh báo khi vượt mục tiêu, quản lý bữa Sáng / Trưa / Tối / Phụ.
4. **Tra cứu món ăn & Thêm nhanh:**
   - Tìm kiếm món Việt (Phở bò, Cơm tấm, Bánh mì, Gỏi cuốn, Bún chả...) & quốc tế, lọc theo danh mục.
5. **Thống kê & Lịch sử 7 ngày:**
   - Biểu đồ cột lượng calo 7 ngày qua, biểu đồ tròn tỷ lệ Macro, trung bình ngày và chuỗi ngày ăn chuẩn (Streak).
6. **Hồ sơ cơ thể (BMR/TDEE) & Cài đặt:**
   - Tính mục tiêu calo/macro theo cân nặng, chiều cao, tuổi, giới tính, mục tiêu (Giảm cân / Giữ cân / Tăng cơ).
   - **Đa ngôn ngữ (Tiếng Việt / Tiếng Anh)**, **Chế độ tối (Dark Mode)**, **Responsive cho Tablet** (`NavigationRail` + bố cục 2 cột).

---

## Kiến trúc dự án (Riverpod)
```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── theme/app_theme.dart
│   ├── utils/nutrition_calculator.dart
│   └── widgets/ (app_shell.dart, async_state_view.dart)
├── data/
│   ├── models/ (food_item.dart, meal_entry.dart, user_profile.dart)
│   ├── repositories/food_catalog.dart
│   └── services/ (food_ai_service.dart, local_storage_service.dart)
├── providers/
│   ├── settings_provider.dart
│   ├── meal_diary_provider.dart
│   └── food_scanner_provider.dart
├── features/
│   ├── dashboard/dashboard_screen.dart
│   ├── scanner/live_scan_screen.dart
│   ├── food_detail/food_detail_screen.dart
│   ├── search/food_search_screen.dart
│   ├── stats/stats_screen.dart
│   ├── profile/profile_screen.dart
│   └── settings/settings_screen.dart
└── l10n/ (app_vi.arb, app_en.arb)
```

---

## Phân công nhóm 5 thành viên & 6 nhánh Git (`main` + 5 nhánh thành viên)

| Thành viên | Nhánh Git | Phần phụ trách (Files) | Hướng phát triển / Update tiếp |
|---|---|---|---|
| **1. Kiên** | `feature/kien-computer-vision` | `lib/features/scanner/live_scan_screen.dart`, `lib/data/services/gemini_food_service.dart`, `lib/data/services/food_ai_service.dart`, `lib/providers/food_scanner_provider.dart`, `lib/core/config/gemini_config.dart`, `test/food_ai_service_test.dart` | Tối ưu prompt Gemini Vision, cải thiện bounding box trực tiếp, thêm quét mã vạch (Barcode) & lọc độ tin cậy AI. |
| **2. Quốc** | `feature/quoc-dashboard-diary` | `lib/features/dashboard/dashboard_screen.dart`, `lib/providers/meal_diary_provider.dart`, `lib/data/models/meal_entry.dart`, `lib/data/services/local_storage_service.dart` | Nhóm bữa ăn theo Sáng/Trưa/Tối/Phụ, chọn lịch xem lại ngày cũ, cảnh báo vượt calo, nâng cấp lưu trữ SQLite. |
| **3. Huy** | `feature/huy-food-catalog` | `lib/features/food_detail/food_detail_screen.dart`, `lib/features/search/food_search_screen.dart`, `lib/data/models/food_item.dart`, `lib/data/repositories/food_catalog.dart` | Mở rộng kho món Việt (30–50 món), thêm so sánh dinh dưỡng 2 món ăn, lọc theo calo/đạm, cho phép người dùng tự tạo món mới. |
| **4. Sang** | `feature/sang-stats-profile` | `lib/features/stats/stats_screen.dart`, `lib/features/profile/profile_screen.dart`, `lib/data/models/user_profile.dart`, `lib/core/utils/nutrition_calculator.dart`, `test/nutrition_calculator_test.dart` | Thống kê 30 ngày, theo dõi lịch sử cân nặng, chi tiết mức vận động BMR/TDEE, xuất báo cáo dinh dưỡng PDF. |
| **5. Hiếu** | `feature/hieu-ui-i18n-qa` | `lib/features/settings/settings_screen.dart`, `lib/core/theme/app_theme.dart`, `lib/core/widgets/app_shell.dart`, `lib/core/widgets/async_state_view.dart`, `lib/l10n/`, `lib/app.dart`, `test/widget_test.dart` | Hoàn thiện UI/UX Material 3, đa ngôn ngữ Việt/Anh, Dark Mode, Responsive Tablet, bổ sung Widget Test & đóng gói APK. |

### Quy trình làm việc Git cho nhóm
```bash
# 1. Clone repo và chuyển sang nhánh của mình (ví dụ: Quốc)
git clone https://github.com/KienTrungZir/CAIIO.git
cd CAIIO
git checkout feature/quoc-dashboard-diary

# 2. Chạy app kèm Gemini API Key
flutter pub get
flutter gen-l10n
flutter run --dart-define=GEMINI_API_KEY=<YOUR_GEMINI_API_KEY>

# 3. Commit và push lên nhánh riêng, sau đó tạo Pull Request vào main
git add .
git commit -m "feat(dashboard): mo ta tinh nang vua lam"
git push origin feature/quoc-dashboard-diary
```

---

## Hướng dẫn chạy & kiểm thử
```bash
flutter pub get
flutter gen-l10n
flutter test
flutter build apk --release
```
