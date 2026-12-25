using DAL.Interfaces;
using Model;
using System;
using System.Collections.Generic;
using System.Data;
using System.Text;
using DAL;
using DAL.Interfaces;
using DAL.Helper.Interfaces;

namespace DAL
{
    public class NguoiDungRepository : INguoiDungRepository
    {
        private readonly IDatabaseHelper _db;
        public NguoiDungRepository(IDatabaseHelper db) => _db = db;

        public NguoiDungModel? LayTheoTenDangNhap(string tenDangNhap) =>
            _db.QueryFirstOrDefault<NguoiDungModel>(
                "sp_nguoi_dung_lay_theo_ten_dang_nhap",
                new { ten_dang_nhap = tenDangNhap },
                CommandType.StoredProcedure);

        public NguoiDungModel? LayTheoEmail(string email) =>
            _db.QueryFirstOrDefault<NguoiDungModel>(
                "sp_nguoi_dung_lay_theo_email",
                new { email = email },
                CommandType.StoredProcedure);

        public NguoiDungModel? LayTheoMa(Guid maNguoiDung) =>
            _db.QueryFirstOrDefault<NguoiDungModel>(
                "sp_nguoi_dung_lay_theo_ma",
                new { ma_nguoi_dung = maNguoiDung },
                CommandType.StoredProcedure);

        public bool TaoMoi(NguoiDungModel model, string vaiTro = "USER")
        {
            _db.Execute(
                "sp_nguoi_dung_tao_moi",
                new
                {
                    ma_nguoi_dung = model.MaNguoiDung,
                    ten_dang_nhap = model.TenDangNhap,
                    email = model.Email,
                    mat_khau_bam = model.MatKhauBam,
                    ho_ten = model.HoTen,
                    so_dien_thoai = model.SoDienThoai,
                    vai_tro = vaiTro
                },
                CommandType.StoredProcedure);
            return true;
        }
    }
}