# 👟 ShoeShop E-Commerce Platform

[![Spring Boot](https://img.shields.io/badge/Spring%20Boot-3.5.10-brightgreen)](https://spring.io/projects/spring-boot)
[![Java](https://img.shields.io/badge/Java-21-orange)](https://www.oracle.com/java/)
[![React](https://img.shields.io/badge/React-18.x-blue)](https://reactjs.org/)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

Hệ thống thương mại điện tử chuyên kinh doanh giày dép với kiến trúc Full-stack hiện đại, hỗ trợ thanh toán và quản lý kho.

---

## 🛠 Công nghệ sử dụng (Tech Stack)

### Backend
* **Core:** Java 21, Spring Boot 3.5.10.
* **Security:** Spring Security, JWT (Stateless), Google OAuth2.
* **Database:** MySQL 8.0.45 (Primary), Redis (Caching & Session).
* **API Documentation:** Swagger/OpenAPI UI.

### Frontend
* **Library:** ReactJS (Vite).
* **State Management:** Redux Toolkit / Context API.
* **Styling:** Tailwind CSS.

---

## 🏗 Kiến trúc hệ thống (Architecture)

Dự án áp dụng **Layered Architecture** để tách biệt mã nguồn:

```text
src/main/java/com/shoeshop
├── common/             # Các hằng số, tiện ích dùng chung (Utils)
├── config/             # Cấu hình Security, Redis, Swagger
├── controller/         # REST Controllers (Expose API)
├── dto/                # Request/Response Data Transfer Objects
│   ├── request/
│   └── response/
├── entity/             # JPA Entities (Database Tables)
├── exception/          # Global Exception Handler & Custom Exceptions
├── mapper/             # Chuyển đổi Entity <-> DTO (MapStruct/ModelMapper)
├── repository/         # Spring Data JPA Repositories
└── service/            # Business Logic
    ├── impl/           # Service Implementations
    └── Service Interface
```

## Cấu hình local

Backend mặc định kết nối MySQL tại `localhost:3306/shoeshop` và Redis tại
`localhost:6379`. Có thể đổi bằng `DB_URL`, `DB_USERNAME`, `REDIS_HOST` và
`REDIS_PORT`.

Cấp các biến môi trường sau qua terminal hoặc cấu hình chạy của IDE:

| Chức năng | Biến môi trường |
| --- | --- |
| MySQL | `DB_PASSWORD` |
| JWT | `JWT_BASE64_SECRET` (khóa riêng, mã hóa Base64, phù hợp HS512) |
| Google OAuth2 | `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET` |
| Email | `MAIL_USERNAME`, `MAIL_PASSWORD` |
| Cloudinary | `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET` |
| VNPay | `VNPAY_TMN_CODE`, `VNPAY_HASH_SECRET` |

Spring Boot không tự đọc file `.env`; cần cấp biến cho tiến trình Java.
Thông tin xác thực của môi trường triển khai trước đã được bỏ khỏi cấu hình.
