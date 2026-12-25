using Model;
using System;
using System.Collections.Generic;
using System.Text;

namespace DAL.Interfaces
{
    public interface INguoiDungRepository
    {
        NguoiDungModel? LayTheoTenDangNhap(string tenDangNhap);
        NguoiDungModel? LayTheoEmail(string email);
        NguoiDungModel? LayTheoMa(Guid maNguoiDung);
        bool TaoMoi(NguoiDungModel model, string vaiTro = "USER");
    }
}
