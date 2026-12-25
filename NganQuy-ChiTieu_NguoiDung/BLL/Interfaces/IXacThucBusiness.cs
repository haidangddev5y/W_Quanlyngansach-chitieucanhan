using Model;
using System;
using System.Collections.Generic;
using System.Text;

namespace BLL.Interfaces
{
    public interface IXacThucBusiness
    {
        KetQuaXacThucModel DangKy(DangKyModel model);
        KetQuaXacThucModel DangNhap(DangNhapModel model);
    }
}

