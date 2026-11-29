# Đề tài 09 – Xây dựng máy chủ ảo cho doanh nghiệp

Triển khai web – CSDL trên máy ảo VirtualBox và đánh giá so với máy vật lý.

## 1. Thông tin nhóm

| Mục | Nội dung |
|---|---|
| Học phần | Nhập môn công nghệ nền tảng |
| Lớp | RIPT1304-20261-01 |
| Giảng viên hướng dẫn | Nguyễn Xuân Dũng |
| Nhóm đề tài | 09 |
| Repo mã nguồn | https://github.com/NamKhanh1811/nhomc |

## 2. Thành viên và phân công

| Vai trò | Họ tên | MSSV | Nhiệm vụ chính | Đóng góp |
|---|---|---|---|---|
| TV1 (nhóm trưởng) | Nguyễn Nam Khánh | B24DCCC160 | Ảo hóa, VM mẫu, clone, cấu hình mạng; thí nghiệm CPU/RAM/đĩa; snapshot, OVA; ghép báo cáo | 25% |
| TV2 | Nguyễn Đức Hiếu | B24DCCC118 | web-srv: Nginx, PHP-FPM, UFW, SSH nhảy; deploy-web.sh; Netdata | 25% |
| TV3 | Trương Phúc Lâm | B24DCCC172 | db-srv: MySQL, phân quyền theo IP; deploy-db.sh; sao lưu, khôi phục | 25% |
| TV4 | Trương Duy Mạnh | B24DCCC195 | Kiểm thử, đo hiệu năng, tranh chấp tài nguyên, ưu/nhược điểm, chi phí | 25% |

## 3. Phiên bản phần mềm

| Thành phần | Phiên bản |
|---|---|
| Hypervisor | Oracle VirtualBox 7.2 (máy đo chính 7.2.22) |
| Hệ điều hành khách | Ubuntu Server 24.04.5 LTS, nhân 6.8.0-151-generic |
| Web | Nginx 1.24.0, PHP-FPM 8.3 |
| Cơ sở dữ liệu | MySQL Server 8.0.46 |
| Công cụ đo | ApacheBench (ab), sysbench, fio, mpstat, Netdata |

## 4. Mô hình hệ thống

| Máy | Cấu hình chốt | enp0s3 | enp0s8 | enp0s9 |
|---|---|---|---|---|
| web-srv | 2 vCPU, 1024 MB, đĩa động, nf_conntrack_max 65536 | NAT | Host-only 192.168.56.10/24 | Internal `lan-noibo` 10.10.10.10/24 |
| db-srv | 2 vCPU, 2048 MB, đĩa dữ liệu cố định | NAT (đã ngắt cáp) | Internal `lan-noibo` 10.10.10.20/24 | – |
| Máy host | – | – | 192.168.56.1 | – |

- Máy host chỉ truy cập được web-srv (cổng 22, 80).
- db-srv chỉ nhận kết nối từ 10.10.10.10 (cổng 22, 3306) và không ra Internet.
- Tài khoản MySQL `webapp@10.10.10.10` chỉ có quyền SELECT, INSERT, UPDATE, DELETE trên CSDL `congty`.

## 5. Hướng dẫn dựng và chạy

### Yêu cầu

- Máy host bật VT-x/AMD-V, đã tắt Hyper-V; RAM từ 8 GB.
- VirtualBox 7.x, ISO Ubuntu Server 24.04 LTS, Git.

### Cách 1 – Nhập file OVA (nhanh nhất)

1. VirtualBox → **File → Import Appliance** → chọn `nhomc.ova` (file xuất ở thí nghiệm S11, khoảng 4,2 GB, không nộp kèm Drive).
2. Tạo mạng Host-only 192.168.56.1/24 nếu máy chưa có.
3. Bật db-srv trước, sau đó bật web-srv.
4. Mở trình duyệt: `http://192.168.56.10/nhanvien.php`.

### Cách 2 – Dựng lại từ đầu

1. Tạo VM `ubuntu-base`: 2 vCPU, 2048 MB, VDI 25 GB động, một card NAT. Cài Ubuntu Server 24.04 (LVM, OpenSSH, user `quantri`), tắt máy, chụp snapshot `base`.
2. Clone liên kết:
   ```
   VBoxManage clonevm ubuntu-base --snapshot base --options link --name web-srv --register
   VBoxManage clonevm ubuntu-base --snapshot base --options link --name db-srv --register
   ```
3. Gắn card mạng như bảng ở mục 4. Trong từng VM đổi hostname, tạo lại machine-id và khóa SSH, đặt IP tĩnh bằng `/etc/netplan/60-static.yaml`.
4. Clone repo vào cả hai VM (db-srv: chép qua web-srv bằng `scp -J`):
   ```
   git clone https://github.com/NamKhanh1811/nhomc.git
   ```
5. Trên db-srv:
   ```
   cd nhomc && sudo ./deploy-db.sh 10.10.10.10 10.10.10.20 '<mật khẩu webapp>'
   ```
6. Trên web-srv:
   ```
   cd nhomc && sudo ./deploy-web.sh 10.10.10.20 '<mật khẩu webapp>'
   ```
7. Tắt db-srv, bỏ tick **Cable Connected** ở card NAT của db-srv, bật lại.
8. Trên web-srv đặt giới hạn conntrack:
   ```
   echo 'net.netfilter.nf_conntrack_max=65536' | sudo tee /etc/sysctl.d/90-conntrack.conf
   sudo sysctl --system
   ```
9. Mở trình duyệt trên host: `http://192.168.56.10/nhanvien.php`.

Quản trị db-srv từ host: `ssh -J quantri@192.168.56.10 quantri@10.10.10.20`.

Mật khẩu không có trong repo và tài liệu. Mật khẩu tài khoản webapp được truyền vào lúc chạy script và lưu trong `/etc/nhomc/db.php` (quyền 640).

## 6. Vị trí minh chứng

| Thư mục | Nội dung |
|---|---|
| `01_Bao_cao` | Báo cáo chung của nhóm (sơ đồ, quy hoạch IP, phân quyền, phân công, kết quả S1–S14) |
| `02_Cau_hinh_Ma_nguon/ma_nguon` | 7 file trong repo: congty.sql, nginx-default.conf, index.html, nhanvien.php, deploy-db.sh, deploy-web.sh, .gitattributes |
| `02_Cau_hinh_Ma_nguon/cau_hinh` | Cấu hình thật lấy từ web-srv và db-srv: netplan, Nginx, MySQL bind-address, UFW, crontab, quyền MySQL, phiên bản |
| `02_Cau_hinh_Ma_nguon/cong_cu_do` | Tệp lệnh đo: do_ab.bat, chay_3lan.bat, chay_ram.bat |
| `02_Cau_hinh_Ma_nguon/huong_dan` | Huong_dan_dung_he_thong_Nhom09.docx: hướng dẫn dựng và chạy lại hệ thống từng bước |
| `03_Kiem_thu_Video` | Bảng 12 kiểm thử, ảnh và log theo mã S, dữ liệu đo gốc (`DuLieuDo`), video demo `Video_demo_Nhom09.mp4` |
| `04_Ca_nhan` | Mỗi thành viên một thư mục: báo cáo cá nhân và minh chứng riêng |
| `05_README` | File này |
| `06_File_in_bao_cao` | Bản PDF của báo cáo chung để in |

### Mã số liệu

| Mã | Nội dung | Mục trong báo cáo |
|---|---|---|
| S1 | Thời gian cài VM từ ISO: 20 phút | 3.1 |
| S2 | Thời gian clone liên kết: 0,092 s / 0,102 s | 3.1 |
| S3 | Thời gian chạy script: 35,5 s / 17,6 s | 3.4 |
| S4 | 12 kiểm thử kết nối, đạt 12/12 | 4.2 |
| S5 | CPU 1/2/4 vCPU | 4.3 |
| S6 | RAM 512/1024/2048 MB và conntrack | 4.4 |
| S7 | Đĩa động và cố định | 4.5 |
| S8 | Đĩa máy host so với VM | 4.6 |
| S9 | Đo VM lab-aio (CPU, bộ nhớ, web) | 4.7 |
| S10 | Khôi phục bằng snapshot và file sao lưu | 4.8 |
| S11 | Di chuyển bằng OVA | 4.9 |
| S12 | RAM, đĩa cấp so với thực dùng | 4.10 |
| S13 | Tranh chấp tài nguyên | 4.11 |
| S14 | Chi phí doanh nghiệp 3 năm | 4.13 |
