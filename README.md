# Việt Du Ký

Ứng dụng Flutter khám phá điểm đến du lịch. Backend ASP.NET Core Web API lưu dữ liệu điểm đến vào SQLite.

## Yêu cầu

- Flutter SDK và Dart SDK tương thích với `pubspec.yaml`
- .NET 8 SDK
- Android Studio (nếu chạy Android Emulator) hoặc nền tảng Flutter tương ứng

Kiểm tra môi trường:

```powershell
flutter doctor -v
dotnet --version
```

## Chạy ứng dụng

Mở **hai terminal** tại thư mục gốc của dự án:

```powershell
cd D:\Downloads\Doan_full\Doan_full
```

### 1. Khởi động API

Trong terminal thứ nhất:

```powershell
dotnet run --project .\backend\VietDuKy.Api\VietDuKy.Api.csproj --urls http://0.0.0.0:5000
```

Kiểm tra API đang chạy bằng cách mở <http://localhost:5000/health>. Khi khởi
động lần đầu, API tạo file SQLite `backend\VietDuKy.Api\viet_du_ky.db`.

### 2. Khởi động Flutter

Trong terminal thứ hai:

```powershell
flutter pub get
flutter devices
```

Khởi động thiết bị mong muốn, sau đó chạy lệnh phù hợp:

**Android Emulator**

```powershell
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000
```

**Windows desktop**

```powershell
flutter run -d windows --dart-define=API_BASE_URL=http://localhost:5000
```

**Thiết bị thật**

Thay `<IP-may-tinh>` bằng địa chỉ IP LAN của máy đang chạy API:

```powershell
flutter run --dart-define=API_BASE_URL=http://<IP-may-tinh>:5000
```

Máy tính và điện thoại cần cùng mạng Wi-Fi; cho phép kết nối qua cổng `5000`
nếu Windows Firewall hỏi.

## Nền tảng chạy Flutter

Thư mục gốc cần có thư mục nền tảng tương ứng, ví dụ `android\` cho Android
hoặc `windows\` cho Windows desktop. Nếu chưa có, tạo nền tảng cần dùng từ
thư mục gốc:

```powershell
flutter create --platforms=android,windows .
```

Chỉ cần tạo một lần. Lệnh này sinh cấu hình nền tảng Flutter, không thay thế
file giao diện trong `lib\`.

## API điểm đến

| Method | Đường dẫn | Mô tả |
|---|---|---|
| `GET` | `/health` | Kiểm tra trạng thái API |
| `GET` | `/api/landmarks` | Lấy danh sách điểm đến |
| `GET` | `/api/landmarks/{id}` | Lấy điểm đến theo ID |
| `POST` | `/api/landmarks` | Tạo điểm đến |
| `PUT` | `/api/landmarks/{id}` | Cập nhật điểm đến |
| `DELETE` | `/api/landmarks/{id}` | Xóa điểm đến |

Tạo, cập nhật và xóa thành công sẽ được lưu vào SQLite. API hiện tập trung vào
điểm đến; các tính năng khác có thể chưa được kết nối backend.

## Chạy kiểm tra

Tại thư mục gốc:

```powershell
flutter analyze
flutter test
```

## Chế độ dữ liệu demo

Mặc định app gọi API đã cấu hình. Nếu chỉ muốn chạy giao diện với dữ liệu demo
trong bộ nhớ, bật chế độ này:

```powershell
flutter run --dart-define=USE_LOCAL_DEMO_DATA=true
```

Dữ liệu demo trong bộ nhớ không được lưu sau khi đóng ứng dụng. Không bật chế
độ này nếu muốn kiểm tra lưu dữ liệu SQLite qua API.
