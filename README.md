# Đồ án IS211.Q21 - Nhóm 13

Dự án này chứa các mã nguồn, script và dữ liệu cần thiết cho bài báo cáo môn học. Dưới đây là cấu trúc thư mục và giải thích chi tiết về chức năng của từng phần.

## Cấu trúc thư mục

*   **`data_export_CN*`**: Các thư mục này chứa file dữ liệu được export ra, dùng để **import dữ liệu** ban đầu vào cơ sở dữ liệu (các Chi nhánh).
*   **`script/`**: Thư mục này chứa các file kịch bản (script SQL) dùng để thực thi và minh họa cho các nội dung trong báo cáo, bao gồm:
    *   **Thiết kế phân tán**: Các kịch bản tạo lập và cấu hình cơ sở dữ liệu phân tán.
    *   **Phân quyền**: Script tạo tài khoản, cấp quyền (grant) và thu hồi quyền (revoke) cho các user/role khác nhau.
    *   **Truy vấn dữ liệu**: Các câu lệnh SELECT lấy dữ liệu theo yêu cầu nghiệp vụ.
    *   **Function**: Các hàm tự định nghĩa (User-defined Functions) phục vụ tính toán và xử lý dữ liệu.
    *   **Stored Procedure**: Các thủ tục lưu trữ để thực hiện các luồng công việc phức tạp.
    *   **Trigger**: Các trigger được định nghĩa để tự động hóa xử lý và đảm bảo toàn vẹn dữ liệu.
    *   **Các trường hợp mất tính nhất quán**: Script mô phỏng các vấn đề tương tranh (Concurrency) gây mất tính nhất quán dữ liệu (như Deadlock, Phantom Read, Lost Update, Non-repeatable) và cách khắc phục.
    *   **Tối ưu câu lệnh truy vấn & Index**: Các script đánh giá hiệu năng câu truy vấn trước và sau khi sử dụng Index, cùng các phương pháp tối ưu hóa khác.

## Hướng dẫn sử dụng

1.  Tiến hành tạo Database và Import dữ liệu từ các thư mục `data_export_CN...` tương ứng vào hệ quản trị CSDL.
2.  Mở thư mục `script/` và chạy các file `.sql` tương ứng theo từng phần mà bạn muốn kiểm tra hoặc thực thi theo nội dung báo cáo.
