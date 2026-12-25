using BLL.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Model;

namespace User.API.Controllers
{
    [Route("api/xac-thuc")]
    [ApiController]
    public class XacThucController : ControllerBase
    {
        private readonly IXacThucBusiness _xacThucBusiness;

        public XacThucController(IXacThucBusiness xacThucBusiness)
        {
            _xacThucBusiness = xacThucBusiness;
        }

        [HttpPost("dang-ky")]
        [AllowAnonymous]
        public IActionResult DangKy([FromBody] DangKyModel model)
        {
            try
            {
                var kq = _xacThucBusiness.DangKy(model);
                return Ok(kq);
            }
            catch (Exception ex)
            {
                return BadRequest(new { ThanhCong = false, ThongBao = ex.Message });
            }
        }

        [HttpPost("dang-nhap")]
        [AllowAnonymous]
        public IActionResult DangNhap([FromBody] DangNhapModel model)
        {
            try
            {
                var kq = _xacThucBusiness.DangNhap(model);
                return Ok(kq);
            }
            catch (Exception ex)
            {
                return BadRequest(new { ThanhCong = false, ThongBao = ex.Message });
            }
        }
    }
}