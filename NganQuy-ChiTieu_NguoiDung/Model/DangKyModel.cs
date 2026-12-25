using System.ComponentModel.DataAnnotations;

namespace Model
{
    public class DangKyModel
    {
        [Required(ErrorMessage = "Tên đăng nhập không được trống")]
        public string TenDangNhap { get; set; } = "";

        [Required(ErrorMessage = "Email không được trống")]
        [EmailAddress(ErrorMessage = "Email không hợp lệ")]
        public string Email { get; set; } = "";

        [Required(ErrorMessage = "Mật khẩu không được trống")]
        public string MatKhau { get; set; } = "";

        public string? HoTen { get; set; }
        public string? SoDienThoai { get; set; }
    }
}