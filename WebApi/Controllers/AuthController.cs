using System.Security.Claims;
using Contract.Service;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Model.Request;

namespace WebApi.Controllers;

[Route("api/auth")]
public class AuthController : BaseController
{
    public AuthController(IServiceWrapper serviceWrapper) : base(serviceWrapper)
    {
    }

    [AllowAnonymous]
    [HttpPost("dang-nhap")]
    public async Task<ContentResult> DangNhap(DangNhapRequest request)
    {
        var tk = await _serviceWrapper.Core.TaiKhoan.DangNhapAsync(request.ten_dang_nhap, request.mat_khau);
        if (tk == null) return BadRequest("Sai tên đăng nhập hoặc mật khẩu, hoặc tài khoản đang bị khóa.");

        var claims = new[]
        {
            new Claim(ClaimTypes.NameIdentifier, tk.id.ToString()), new Claim(ClaimTypes.Name, tk.ten_dang_nhap),
            new Claim(ClaimTypes.GivenName, tk.ho_ten), new Claim("pb", tk.phien_ban.ToString())
        };
        var vaiTro = tk.vai_tro?.Split(',') ?? Array.Empty<string>();
        await HttpContext.SignInAsync(new ClaimsPrincipal(new ClaimsIdentity(claims.Concat(vaiTro.Select(v => new Claim(ClaimTypes.Role, v))), CookieAuthenticationDefaults.AuthenticationScheme)));
        return OK(new { ho_ten = tk.ho_ten, vai_tro = vaiTro });
    }

    [HttpGet("toi")]
    public ContentResult Toi() => OK(new { ho_ten = User.FindFirstValue(ClaimTypes.GivenName), vai_tro = User.FindAll(ClaimTypes.Role).Select(c => c.Value) });

    [HttpPost("dang-xuat")]
    public async Task<ContentResult> DangXuat()
    {
        await HttpContext.SignOutAsync();
        return OK();
    }
}
