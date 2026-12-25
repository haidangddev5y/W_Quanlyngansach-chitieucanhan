using System;
using System.Collections.Generic;
using System.Text;

namespace Model
{
    public class KetQuaXacThucModel
    {
        public string TokenTruyCap { get; set; } = "";
        public ThongTinNguoiDungModel NguoiDung { get; set; } = new();
    }

    public class ThongTinNguoiDungModel
    {
        public Guid MaNguoiDung { get; set; }
        public string TenDangNhap { get; set; } = "";
        public string Email { get; set; } = "";
        public string? HoTen { get; set; }
        public string? AnhDaiDien { get; set; }
        public string VaiTro { get; set; } = "";
    }
}
