# LMS MindTech - Infra

Docker Compose, Nginx, Makefile và script sao lưu. Đặt cạnh hai repo `LMS-Mindtech-Backend` và `LMS-Mindtech-Frontend`.

## Phát triển

Cần Docker và Node.js 20.

| Lệnh | Việc |
|---|---|
| `make install` | Tạo file env, cài thư viện |
| `make up` / `make down` | Bật, tắt PostgreSQL (5433), Redis (6380), MinIO (9000) |
| `make migrate seed` | Tạo bảng và dữ liệu mẫu |
| `make dev` | API 4000, web 5173, landing 3000 |
| `make test` | Chạy toàn bộ test |

Windows không có `make`: chạy lệnh tương ứng trong [Makefile](Makefile).

MinIO không còn phát hành image, nên lần `make up` đầu tiên sẽ build từ mã nguồn và mất vài phút.

## Triển khai (VPS Dev hoặc Prod)

1. Sao chép `.env.production.example` thành `.env.production` và điền giá trị.
2. Đặt `fullchain.pem` và `privkey.pem` vào `SSL_DIR`.
3. `make prod-up`
4. Tạo Admin đầu tiên bằng script `create-admin` của Backend. Muốn có sẵn danh mục khóa học của MindTech thì chạy thêm script `import-catalog`.

Nginx nhận IP người dùng trực tiếp. Nếu đặt sau CDN, phải cấu hình `real_ip` theo dải IP của CDN, nếu không giới hạn đăng nhập sẽ tính theo IP của CDN. CDN cũng có thể giới hạn dung lượng tải lên.

## Sao lưu và phục hồi

- `make backup`: ghi vào `backups/<thời điểm>`, giữ 14 ngày. Nên chạy bằng cron hằng ngày và chép sang nơi khác ngoài VPS.
- `sh scripts/restore.sh backups/<thời điểm> --yes`: ghi đè dữ liệu hiện tại.

Trên môi trường dev, đặt `ENV_FILE=.env.development COMPOSE_FILE=docker-compose.dev.yml` trước lệnh.
