using System.ComponentModel.DataAnnotations;

namespace Model
{
    public class DangNhapModel
    {
        [Required(ErrorMessage = "Tên đăng nhập không được trống")]
        public string TenDangNhap { get; set; } = "";

        [Required(ErrorMessage = "Mật khẩu không được trống")]
        public string MatKhau { get; set; } = "";
    }
}