# 🍜 FoodRoute - Hệ Thống Đặt Thức Ăn Tiện Đường Về & Đặt Bàn Thông Minh
### *(Smart Route-Based Food Discovery, Stopover Navigation & Pre-Order System)*

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![NodeJS](https://img.shields.io/badge/Node.js-18+-339933?logo=nodedotjs&logoColor=white)](https://nodejs.org)
[![Express](https://img.shields.io/badge/Express-4.x-000000?logo=express&logoColor=white)](https://expressjs.com)
[![TypeScript](https://img.shields.io/badge/TypeScript-5.x-3178C6?logo=typescript&logoColor=white)](https://www.typescriptlang.org)
[![React](https://img.shields.io/badge/React-18.x-61DAFB?logo=react&logoColor=black)](https://react.dev)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Supabase-4169E1?logo=postgresql&logoColor=white)](https://www.postgresql.org)
[![Firebase FCM](https://img.shields.io/badge/Firebase-Cloud_Messaging-FFCA28?logo=firebase&logoColor=black)](https://firebase.google.com)
[![Socket.io](https://img.shields.io/badge/Socket.io-Realtime-010101?logo=socketdotio&logoColor=white)](https://socket.io)
[![PayOS](https://img.shields.io/badge/PayOS-VietQR_Auto_Sync-0066FF)](https://payos.vn)
[![Docker](https://img.shields.io/badge/Docker-Render-2496ED?logo=docker&logoColor=white)](https://www.docker.com)

---

## 🌐 Môi Trường Triển Khai Thực Tế (Production)

- **Web Quản Trị & Cửa Hàng:** [https://admin.foodroute.id.vn/](https://admin.foodroute.id.vn/)
- **Backend RESTful API & Socket.io:** [https://api.foodroute.id.vn](https://api.foodroute.id.vn) (Render + Docker)
- **Cơ Sở Dữ Liệu:** PostgreSQL trên Supabase
- **Lưu Trữ Hình Ảnh:** Cloudinary
- **Phát Hành Ứng Dụng Android (APK):** GitHub Releases (tích hợp mã QR tải app trực tiếp trên Admin Dashboard)

---

## 📌 1. Giới Thiệu Đề Tài (Project Overview)

Trong bối cảnh đô thị hiện đại, nhu cầu mua đồ ăn nhanh gọn trên đường đi làm hoặc đi học về rất phổ biến. Tuy nhiên, các ứng dụng giao hàng truyền thống thường có phí giao hàng cao, thời gian chờ lâu và người dùng khó biết quán nào nằm thuận chiều di chuyển của mình.

**FoodRoute** giải quyết bài toán này với các chức năng trọng tâm:
1. **Tìm Kiếm Món Ăn & Cửa Hàng Dọc Lộ Trình ($A \rightarrow B$):** Người dùng nhập điểm đi $A$, điểm đến $B$ và từ khóa món ăn (hỗ trợ chuẩn hóa tiếng Việt có dấu / không dấu). Hệ thống tính tuyến đường và lọc các quán có món ăn còn hàng nằm trong hành lang lộ trình ($\le 800\text{m}$ ưu tiên tiện đường, mở rộng gợi ý $800\text{m} - 1500\text{m}$).
2. **Dẫn Đường Ghé Quán 2 Chặng ($A \rightarrow Q \rightarrow B$):**
   - Sử dụng **TomTom Routing API** (tích hợp dữ liệu giao thông & hướng dẫn tiếng Việt) kèm cơ chế tự động chuyển sang **OSRM** (*fallback*).
   - Phân màu rõ 2 chặng: **Chặng 1 (Cam)** từ $A \rightarrow Q$ và **Chặng 2 (Xanh lá)** từ $Q \rightarrow B$.
3. **Đặt Món Mang Đi Hẹn Giờ (Take-away Pre-Order):** Chọn món, áp dụng voucher/điểm thành viên và hẹn giờ ghé lấy (`thoiGianHenNhan`).
4. **Thanh Toán Trực Tuyến Tự Động (PayOS / VietQR) & Hoàn Tiền:** Tạo mã VietQR động kèm chữ ký `HMAC-SHA256`, tự động xác nhận qua PayOS Webhook; hỗ trợ hủy đơn, hoàn tiền kèm ảnh biên lai và xác nhận đối soát.
5. **Đặt Bàn Giữ Chỗ Trước (Table Reservation):** Kiểm tra giờ mở cửa của quán và chống trùng khung giờ trên cùng bàn.
6. **Nhắn Tin & Thông Báo Thời Gian Thực (Socket.io + FCM + Email Brevo):** Trao đổi trực tiếp giữa khách hàng và cửa hàng, đẩy thông báo FCM khi offline và gửi email tự động (cảm ơn nhận hàng, xác nhận hoàn tiền, OTP).

---

## 📸 2. Hình Ảnh Minh Họa Thực Tế Hệ Thống (Screenshots Gallery)

### 📱 Ứng Dụng Di Động Khách Hàng (Customer Mobile App - Flutter)

| 1. Khám Phá Tuyến Đường & Hành Lang Quán Ăn | 2. Dẫn Đường Ghé Quán 2 Chặng Phân Màu | 3. Hướng Dẫn Từng Khúc Cua (Turn-by-Turn) |
| :---: | :---: | :---: |
| <img src="docs/screenshots/01_route_corridor_discovery.png" width="260"/> | <img src="docs/screenshots/02_route_stopover_restaurants.png" width="260"/> | <img src="docs/screenshots/03_restaurant_detail_menu.png" width="260"/> |
| *Tính toán lộ trình bằng TomTom / OSRM, lọc quán dọc tuyến theo WGS 84* | *Chặng 1 (Cam): Điểm xuất phát ➔ Quán; Chặng 2 (Xanh lá): Quán ➔ Điểm đích* | *Chi tiết từng bước rẽ, ước tính thời gian di chuyển và tình trạng giao thông* |

| 4. Chi Tiết Đơn Hàng & Thẻ Dẫn Đường Ghé Lấy | 5. Modal Chúc Ngon Miệng & Hoàn Tất | 6. Giỏ Hàng & Hẹn Giờ Tự Đến Lấy |
| :---: | :---: | :---: |
| <img src="docs/screenshots/04_food_item_detail.png" width="260"/> | <img src="docs/screenshots/05_checkout_takeaway.png" width="260"/> | <img src="docs/screenshots/06_confirm_preorder.png" width="260"/> |
| *Xem chi tiết đơn hàng ghé lấy trên lộ trình, nút chỉ dẫn tới quán một chạm* | *Xác nhận đã nhận món, chúc quý khách ngon miệng và hoàn tất về lại GPS ban đầu* | *Lên lịch giờ hẹn nhận món (Pickup Time), phí giao hàng 0đ (tự ghé lấy)* |

| 7. Thanh Toán Quét Mã VietQR / PayOS | 8. Hộp Thoại Hủy Đơn An Toàn & Bảo Mật | 9. Trung Tâm Thông Báo Đa Ngôn Ngữ |
| :---: | :---: | :---: |
| <img src="docs/screenshots/07_vietqr_payment_modal.png" width="260"/> | <img src="docs/screenshots/08_cancel_payment_modal.png" width="260"/> | <img src="docs/screenshots/11_order_detail_tracking.png" width="260"/> |
| *Sinh mã VietQR động theo từng đơn hàng, tự động nhận diện thanh toán* | *Giao diện hiện đại, xác nhận hủy có lý do, kích hoạt hoàn tiền khi đã thanh toán* | *Push Notification trên thanh trạng thái, màn hình khóa và danh sách tin nhắn in-app* |

---

## 🌟 3. Tính Năng Nổi Bật (Key Features)

### 📍 1. Tìm Quán Ăn & Món Ăn Dọc Tuyến Đường (Lọc Không Gian 2 Giai Đoạn)
- Tích hợp định tuyến đường bộ **TomTom Routing API** và **OSRM** (*fallback*).
- Lưu trữ tọa độ cửa hàng `(lat, lng)` theo hệ quy chiếu chuẩn **WGS 84** trên **PostgreSQL**.
- Thực hiện lọc không gian **2 giai đoạn** trong `RestaurantService.getRestaurantsAlongRoute`:
  1. **Giai đoạn 1 (Bounding Box Pre-filtering):** Khoanh vùng hộp bao quanh lộ trình kèm phần đệm bán kính trực tiếp ở câu truy vấn PostgreSQL.
  2. **Giai đoạn 2 (Point-to-Polyline Projection):** Lấy mẫu tối đa ~300 điểm trên lộ trình và tính khoảng cách chiếu vuông góc từ tọa độ cửa hàng lên từng đoạn tuyến để xác định độ lệch tuyến (`distanceFromRouteMeters`), ưu tiên $\le 800\text{m}$ và gợi ý mở rộng $800\text{m} - 1500\text{m}$.

### 🧭 2. Điều Hướng Lộ Trình 2 Chặng & Tự Ghé Lấy
- Tính toán tuyến ghé quán $A \rightarrow Q \rightarrow B$ qua tham số `stopover` trong `DirectionsService`.
- Kiểm tra phạm vi tọa độ hợp lệ trong lãnh thổ Việt Nam (`_isInVietnam`) và hiển thị thẻ tiến trình ghé lấy món.

### 💳 3. Thanh Toán Tự Động (PayOS / VietQR) & Xử Lý Hoàn Tiền
- Khi đặt đơn trực tuyến, Backend ký yêu cầu bằng `HMAC-SHA256` gọi PayOS tạo Payment Link / mã VietQR động (hoặc tự động chuyển sang mã VietQR tĩnh dự phòng theo tài khoản ngân hàng cửa hàng).
- Xác thực **PayOS Webhook** (chống giả mạo chữ ký & kiểm tra khớp số tiền) và đồng bộ trạng thái tức thì qua **Socket.io**.
- Khi hủy đơn đã thanh toán, hệ thống tạo phiếu hoàn tiền (`hoantien`), cho phép cửa hàng tải lên ảnh biên lai chuyển khoản, tự động gửi **Email xác nhận hoàn tiền** (`REFUND_COMPLETED`) và cho phép khách hàng xác nhận đã nhận tiền; Quản trị viên có thể theo dõi & đối soát tại trang **Thanh Toán & Hoàn Tiền** (`/admin/payments`).

### 💬 4. Nhắn Tin Trực Tiếp & Thông Báo Đa Kênh (Socket.io + FCM + Email Brevo)
- Nhắn tin thời gian thực giữa Khách hàng và Cửa hàng (hỗ trợ đính kèm hình ảnh, thẻ đơn hàng/đặt bàn, chế độ chỉ đọc khi quán ngưng kinh doanh).
- Gửi thông báo đẩy qua **Firebase Cloud Messaging (FCM)** khi người nhận không trực tuyến.
- Gửi email tự động qua **Brevo API / Nodemailer** (OTP xác thực, email cảm ơn sau khi nhận hàng, email xác nhận hoàn tiền).

### 🌐 5. Đa Ngôn Ngữ (i18n) & Cổng Quản Trị Toàn Diện
- Mobile App hỗ trợ song ngữ **Tiếng Việt** và **Tiếng Anh**.
- Web Portal phân quyền rõ ràng cho **Admin** (`Dashboard` kèm QR tải APK từ GitHub Releases, `Người Dùng`, `Duyệt Đăng Ký Quán`, `Nhà Hàng`, `Đơn Hàng`, `Thanh Toán & Hoàn Tiền`, `Đánh Giá`, `Email & Thành Viên`, `Hỗ Trợ`, `Nhật Ký Hoạt Động`) và **Chủ Cửa Hàng** (`Quản Lý Đơn Hàng`, `Tin Nhắn`, `Thực Đơn`, `Đặt Bàn`, `Voucher`, `Doanh Thu`).

---

## 🏗️ 4. Kiến Trúc Hệ Thống (Architecture & Tech Stack)

Dự án được tổ chức theo cấu trúc **Monorepo** gồm 3 thành phần chính:

```
datthucan/
├── backend/                   # RESTful API Server, Socket.io, FCM & Email Engine
│   ├── database/              # Script SQL & dữ liệu cấu trúc CSDL
│   ├── src/
│   │   ├── config/            # Cấu hình PostgreSQL, TypeORM & JWT
│   │   ├── models/            # 43 TypeORM Entities (taikhoan, cuahang, donhang, hoantien, ...)
│   │   ├── services/          # Logic nghiệp vụ (Restaurant, Order, PayOS, Refund, Chat, FCM, Email)
│   │   ├── controllers/       # HTTP Request Handlers
│   │   ├── routes/            # Khai báo các tuyến /api/v1/*
│   │   └── middlewares/       # JWT Auth, RBAC Roles & Rate Limiter
│   ├── tests/                 # Unit test kiểm thử biên lộ trình (route-boundary.test.js)
│   ├── Dockerfile             # Đóng gói Container triển khai lên Render
│   └── package.json
├── web/                       # Web Portal Quản Trị & Cửa Hàng (React 18 + Vite + TypeScript)
│   ├── src/
│   │   ├── api/               # Fetch Client & Socket.io Client
│   │   ├── components/        # Sidebar, Header, Modals, QR APK Card
│   │   ├── pages/admin/       # Phân hệ Quản trị viên (/admin/*)
│   │   └── pages/restaurant/  # Phân hệ Chủ cửa hàng (/restaurant/*)
│   └── package.json
├── mobile/                    # Ứng Dụng Di Động Khách Hàng & Chủ Quán (Flutter)
│   ├── lib/
│   │   ├── l10n/              # Từ điển song ngữ Tiếng Việt & Tiếng Anh
│   │   ├── models/            # Data Models
│   │   ├── providers/         # State Management (MVVM + Provider)
│   │   ├── services/          # API Client, DirectionsService (TomTom/OSRM), SocketService, FCM
│   │   ├── screens/ & view/   # Giao diện Khách hàng & Chủ cửa hàng
│   │   └── widgets/           # UI Components dùng chung
│   └── pubspec.yaml
├── docs/screenshots/          # Ảnh minh họa giao diện hệ thống
└── docker-compose.yml         # Điều phối Container Docker
```

### 🛠️ Công Nghệ Sử Dụng

| Thành Phần | Công Nghệ / Thư Viện | Mục Đích Sử Dụng |
| :--- | :--- | :--- |
| **Backend** | Node.js, Express 4, TypeScript, TypeORM | RESTful API, xử lý nghiệp vụ & giao dịch CSDL (`synchronize: false`) |
| **Database** | PostgreSQL (Supabase) | Lưu trữ dữ liệu quan hệ & tọa độ cửa hàng chuẩn WGS 84 (`lat`, `lng`) |
| **Bản đồ & Định tuyến** | TomTom Routing API, OSRM, Flutter Map, OpenStreetMap | Định tuyến $A \rightarrow B$, ghé quán $A \rightarrow Q \rightarrow B$, lọc không gian 2 giai đoạn |
| **Thanh toán** | PayOS API, VietQR động, Webhook HMAC-SHA256 | Thanh toán trực tuyến tự động & đối soát giao dịch |
| **Giao tiếp Realtime** | Socket.io (`4.x` / `socket_io_client`) | Đồng bộ trạng thái đơn hàng, đặt bàn, hoàn tiền & nhắn tin trực tiếp |
| **Thông báo đẩy** | Firebase Admin SDK, Firebase Messaging (FCM) | Gửi thông báo đẩy tới thiết bị di động |
| **Email tự động** | Brevo API, Nodemailer (SMTP) | Gửi OTP, email cảm ơn nhận hàng và email xác nhận hoàn tiền |
| **Lưu trữ hình ảnh** | Cloudinary SDK | Lưu trữ ảnh món ăn, banner, avatar, CCCD và biên lai hoàn tiền |
| **Mobile App** | Flutter 3.x, Dart, Provider, `get_it`, Geolocator | Ứng dụng di động (MVVM) cho Khách hàng & Chủ cửa hàng |
| **Web Portal** | React 18, Vite, TypeScript | Giao diện Web Quản trị & Cửa hàng |

---

## 🛡️ 5. Nguyên Tắc An Toàn & Bảo Mật Dữ Liệu (Security & Privacy)

1. **Bảo vệ toàn vẹn CSDL:** Không dùng `synchronize: true` trên môi trường vận hành; bảo toàn dữ liệu lịch sử qua xóa mềm cửa hàng (`is_deleted`) và lưu snapshot giá món tại `chitietdonhang`.
2. **Phân quyền & Chống rò rỉ dữ liệu (BOLA / IDOR Prevention):**
   - Xác thực bắt buộc bằng JWT Bearer Token và kiểm tra vai trò qua middleware (`ADMIN`, `CUAN_HANG`, `KHACH_HANG`).
   - Áp dụng kiểm tra quyền sở hữu thống nhất cho cả REST API và sự kiện `room:join` của Socket.io; trả về HTTP `404` khi truy cập trái phép đơn hàng hoặc cuộc trò chuyện của người khác.
3. **Bảo mật Webhook & Giao dịch:** Kiểm tra chữ ký `HMAC-SHA256` theo thời gian hằng (`timingSafeEqual`), kiểm tra khớp số tiền (`paidAmount >= tongTien`) và thực thi trong transaction chống ghi trùng (*idempotency*).

---

## 🚀 6. Hướng Dẫn Cài Đặt & Khởi Chạy (Getting Started)

### 📋 Yêu Cầu Môi Trường (Prerequisites)
- **Node.js** >= 18.x
- **Flutter SDK** >= 3.x & Android Studio / Thiết bị Android
- **PostgreSQL** >= 15 (hoặc chuỗi kết nối PostgreSQL trên Supabase)
- **Docker & Docker Compose** (nếu chạy bằng container)

### 🔹 Khởi Chạy Thủ Công Từng Thành Phần

#### 1. Backend Server
```bash
cd backend
npm install

# Tạo file .env dựa trên backend/.env.example
# Cấu hình: PORT, DB_HOST, DB_PORT, DB_USERNAME, DB_PASSWORD, DB_DATABASE,
# JWT_SECRET, JWT_REFRESH_SECRET, PAYOS_*, PAYMENT_WEBHOOK_SECRET,
# CLOUDINARY_*, BREVO_API_KEY, FIREBASE_*, GOOGLE_CLIENT_ID

npm run dev        # Chạy môi trường phát triển (http://localhost:3000)
npm run build      # Biên dịch TypeScript sang thư mục dist/
```

**Chạy kiểm thử đơn vị ranh giới khoảng cách lộ trình (`G.2`):**
```bash
cd backend
npm run build
node tests/route-boundary.test.js
```

#### 2. Web Portal (Admin & Quản Lý Cửa Hàng)
```bash
cd web
npm install
# Tạo file .env dựa trên web/.env.example (VITE_API_URL=...)
npm run dev        # Truy cập tại http://localhost:5173
```

#### 3. Flutter Mobile App
```bash
cd mobile
flutter pub get
# Tạo file .env dựa trên mobile/.env.example
flutter devices
flutter run
```

---

## 📡 7. Danh Mục API Endpoints Trọng Tâm

| Phương Thức | Endpoint | Chức Năng | Xác Thực |
| :--- | :--- | :--- | :--- |
| `POST` | `/api/v1/auth/register` | Đăng ký tài khoản mới | Public |
| `POST` | `/api/v1/auth/login` | Đăng nhập hệ thống (Email / Tên đăng nhập + Mật khẩu) | Public |
| `POST` | `/api/v1/auth/google` | Đăng nhập bằng Google OAuth | Public |
| `GET` | `/api/v1/auth/me` | Lấy thông tin tài khoản hiện tại | JWT |
| `POST` | `/api/v1/restaurants/along-route` | Tìm kiếm cửa hàng & món ăn dọc theo lộ trình | Public |
| `GET` | `/api/v1/restaurants/:id/menu` | Lấy danh sách thực đơn của cửa hàng | Public |
| `POST` | `/api/v1/orders` | Khởi tạo đơn hàng hẹn giờ (kèm tạo QR PayOS nếu online) | JWT |
| `GET` | `/api/v1/orders/my-orders` | Danh sách đơn hàng của khách hàng | JWT |
| `GET` | `/api/v1/orders/:id` | Xem chi tiết đơn hàng (kiểm tra quyền sở hữu) | JWT |
| `PATCH` | `/api/v1/orders/:id/status` | Cập nhật trạng thái đơn hoặc hủy đơn (tạo hoàn tiền) | JWT |
| `GET` | `/api/v1/payments/status/:id` | Kiểm tra trạng thái thanh toán của đơn hàng | JWT |
| `POST` | `/api/v1/payments/webhook` | Tiếp nhận Webhook kết quả thanh toán từ PayOS | Chữ ký HMAC-SHA256 |
| `GET` | `/api/v1/refunds` | Danh sách yêu cầu hoàn tiền (Admin / Cửa hàng) | JWT |
| `PATCH` | `/api/v1/refunds/:id/status` | Cập nhật trạng thái & minh chứng hoàn tiền | JWT |
| `POST` | `/api/v1/reservations` | Tạo phiếu đặt bàn giữ chỗ trước | JWT |
| `GET` | `/api/v1/vouchers/my-vouchers` | Xem danh sách voucher đã lưu của khách hàng | JWT |
| `GET` | `/api/v1/chat/conversations` | Lấy danh sách cuộc trò chuyện | JWT |
| `GET` | `/api/v1/chat/conversations/:id/messages` | Lấy lịch sử tin nhắn của cuộc trò chuyện | JWT |
| `POST` | `/api/v1/chat/conversations/:id/messages` | Gửi tin nhắn (đồng thời phát qua Socket.io) | JWT |
| `GET` | `/api/v1/admin/dashboard` | Thống kê tổng quan hệ thống | JWT (Admin) |
| `GET` | `/api/v1/admin/payments` | Lịch sử giao dịch thanh toán toàn hệ thống | JWT (Admin) |

---

## 👨‍💻 8. Thông Tin Tác Giả & Đồ Án Tốt Nghiệp

- **Đề Tài:** Ứng Dụng Tối Ưu Lộ Trình Đặt Đồ Ăn & Mua Sắm Tiện Đường Về (Food Route)
- **Hệ Thống:** Khóa Luận Tốt Nghiệp Chuyên Ngành Hệ Thống Thông Tin (KLTN)
- **Tác Giả:** Trần Dũ Bảo & Dương Minh Quốc Bảo ([@TranDuBao](https://github.com/TranDuBao) [@DuongMinhQuocBao](https://github.com/Anh3DaoPhay))
- **Mã Nguồn Repository:** [https://github.com/TranDuBao/datthucan_trenduongve](https://github.com/TranDuBao/datthucan_trenduongve)

---
*Dự án được xây dựng với mục tiêu ứng dụng công nghệ đặt thức ăn trên đường về thông minh giúp khách hàng tiết kiệm thời gian khi tan làm hoặc tan học có thể ghé mua những thứ mình cần (Smart Food Route), giảm thiểu phát thải và tắc nghẽn giao thông thông qua việc tối ưu tuyến đường ghé lấy món ăn.*
