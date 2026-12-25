using BLL.Interfaces;
using DAL.Helper;
using DAL.Interfaces;
using Microsoft.Extensions.Configuration;
using Microsoft.IdentityModel.Tokens;
using Model;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;

namespace BLL
{
    public class XacThucBusiness : IXacThucBusiness
    {
        private readonly INguoiDungRepository _nguoiDungRepo;
        private readonly AppSettings _appSettings;

        public XacThucBusiness(INguoiDungRepository nguoiDungRepo, IConfiguration configuration)
        {
            _nguoiDungRepo = nguoiDungRepo;
            var section = configuration.GetSection("AppSettings");
            _appSettings = new AppSettings
            {
                Secret = section["Secret"] ?? throw new InvalidOperationException("Thiếu AppSettings:Secret"),
                Issuer = section["Issuer"] ?? "",
                Audience = section["Audience"] ?? ""
            };
        }

        // ==================== ĐĂNG KÝ ====================
        public KetQuaXacThucModel DangKy(DangKyModel model)
        {
            // Check trùng trong DB
            if (_nguoiDungRepo.LayTheoTenDangNhap(model.TenDangNhap) != null)
                throw new Exception("Tên đăng nhập đã tồn tại.");

            if (_nguoiDungRepo.LayTheoEmail(model.Email) != null)
                throw new Exception("Email đã tồn tại.");

            // Hash mật khẩu + insert
            var nguoiDung = new NguoiDungModel
            {
                MaNguoiDung = Guid.NewGuid(),
                TenDangNhap = model.TenDangNhap,
                Email = model.Email,
                MatKhauBam = BCrypt.Net.BCrypt.HashPassword(model.MatKhau),
                HoTen = model.HoTen,
                SoDienThoai = model.SoDienThoai,
                VaiTro = "USER"
            };

            _nguoiDungRepo.TaoMoi(nguoiDung, "USER");
            return TaoKetQuaXacThuc(nguoiDung);
        }

        // ==================== ĐĂNG NHẬP ====================
        public KetQuaXacThucModel DangNhap(DangNhapModel model)
        {
            var nguoiDung = _nguoiDungRepo.LayTheoTenDangNhap(model.TenDangNhap)
                ?? throw new Exception("Sai tên đăng nhập hoặc mật khẩu.");

            if (!nguoiDung.TrangThai)
                throw new Exception("Tài khoản đã bị khóa.");

            if (!BCrypt.Net.BCrypt.Verify(model.MatKhau, nguoiDung.MatKhauBam ?? ""))
                throw new Exception("Sai tên đăng nhập hoặc mật khẩu.");

            return TaoKetQuaXacThuc(nguoiDung);
        }

        // ==================== HELPERS ====================
        private KetQuaXacThucModel TaoKetQuaXacThuc(NguoiDungModel nguoiDung)
        {
            var token = TaoJwt(nguoiDung);
            return new KetQuaXacThucModel
            {
                TokenTruyCap = token,
                NguoiDung = new ThongTinNguoiDungModel
                {
                    MaNguoiDung = nguoiDung.MaNguoiDung,
                    TenDangNhap = nguoiDung.TenDangNhap,
                    Email = nguoiDung.Email,
                    HoTen = nguoiDung.HoTen,
                    AnhDaiDien = nguoiDung.AnhDaiDien,
                    VaiTro = nguoiDung.VaiTro
                }
            };
        }

        private string TaoJwt(NguoiDungModel nguoiDung)
        {
            var khoa = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_appSettings.Secret));
            var thongTinKy = new SigningCredentials(khoa, SecurityAlgorithms.HmacSha256);

            var claims = new List<Claim>
            {
                new(JwtRegisteredClaimNames.Sub, nguoiDung.MaNguoiDung.ToString()),
                new(JwtRegisteredClaimNames.UniqueName, nguoiDung.TenDangNhap),
                new(JwtRegisteredClaimNames.Email, nguoiDung.Email),
                new("maNguoiDung", nguoiDung.MaNguoiDung.ToString()),
                new("vaiTro", nguoiDung.VaiTro),
                new(ClaimTypes.Role, nguoiDung.VaiTro)
            };

            // Không truyền expires → token không thời hạn
            var token = new JwtSecurityToken(
                issuer: _appSettings.Issuer,
                audience: _appSettings.Audience,
                claims: claims,
                signingCredentials: thongTinKy);

            return new JwtSecurityTokenHandler().WriteToken(token);
        }
    }
}