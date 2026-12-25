using System;
using System.Collections.Generic;
using System.Text;

namespace Model
{
    public class NguoiDungModel
    {
        public Guid MaNguoiDung { get; set; }
        public string TenDangNhap { get; set; } = "";
        public string Email { get; set; } = "";
        public string? MatKhauBam { get; set; }
        public string? HoTen { get; set; }
        public string? SoDienThoai { get; set; }
        public string? AnhDaiDien { get; set; }
        public string VaiTro { get; set; } = "USER";
        public bool TrangThai { get; set; } = true;
        public DateTime NgayTao { get; set; }
        public bool DaXoa { get; set; }
    }
}