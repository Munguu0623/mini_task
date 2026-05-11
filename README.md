# Mini Task Management App

Laravel + Sanctum REST API | Flutter Mobile App

---

## Шаардлага

| Хэрэгсэл | Хувилбар |
|----------|----------|
| PHP | 8.3+ |
| MySQL | 8.0+ |
| Composer | Latest |
| Flutter | 3.x+ |

---

## 1. Backend (Laravel)

```bash
cd backend
composer install
cp .env.example .env
php artisan key:generate
```

**.env** дотор DB тохируулах (default нь sqlite байгаа, mysql болгох):

```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=mini_task_app
DB_USERNAME=root
DB_PASSWORD=
```

```bash
# Database үүсгэх
mysql -u root -e "CREATE DATABASE mini_task_app;"

# Migration ажиллуулах
php artisan migrate

# Server асаах → http://localhost:8000
php artisan serve
```

---

## 2. Mobile (Flutter)

`mobile/task_app/lib/core/constants/api_constants.dart` дотор **baseUrl** тохируулах:

```dart
// Android emulator дээр
static const String baseUrl = 'http://10.0.2.2:8000/api/v1';

// Бодит утас (WiFi) — компьютерийн IP хаяг
static const String baseUrl = 'http://192.168.x.x:8000/api/v1';

// iOS simulator / Web
static const String baseUrl = 'http://localhost:8000/api/v1';
```

```bash
cd mobile/task_app
flutter pub get
flutter run
```

---

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/v1/register` | Бүртгэл |
| POST | `/api/v1/login` | Нэвтрэх |
| POST | `/api/v1/logout` | Гарах |
| GET | `/api/v1/tasks` | Task жагсаалт (pagination) |
| POST | `/api/v1/tasks` | Task үүсгэх |
| GET | `/api/v1/tasks/{id}` | Task харах |
| PUT | `/api/v1/tasks/{id}` | Task засах |
| DELETE | `/api/v1/tasks/{id}` | Task устгах |

---

## Swagger (API docs)

```bash
php artisan l5-swagger:generate
```

`http://localhost:8000/api/documentation` → Authorize → `Bearer <token>`
