using Microsoft.AspNetCore.Authentication.Cookies;
using Contract.Repository;
using Contract.Repository.Base;
using Contract.Service;
using Contract.Service.Cache;
using Contract.Service.Core;
using Microsoft.AspNetCore.HttpOverrides;
using Model.Static;
using Repository;
using Repository.Base;
using Service;
using Service.Cache;
using Service.Core;
using WebApi.Middleware;

namespace WebApi;

public class Startup
{
    private const string SpaDistPath = "ClientApp/dist";

    /// <summary>CSP cho SPA same-origin (áp dụng ở Production).</summary>
    private const string ContentSecurityPolicy =
        "default-src 'self'; img-src 'self' data: blob:; media-src 'self' blob:; connect-src 'self'; " +
        "style-src 'self' 'unsafe-inline'; script-src 'self'; worker-src 'self' blob:; frame-ancestors 'self'";

    public Startup(IConfiguration configuration)
    {
        Configuration = configuration;
        AppSettings.Ini(configuration);
    }

    public IConfiguration Configuration { get; }

    public void ConfigureServices(IServiceCollection services)
    {
        services.AddControllers();
        services.AddHostedService<WebApi.Workers.GuiThongBaoWorker>();

        services.AddAuthentication(CookieAuthenticationDefaults.AuthenticationScheme).AddCookie(o =>
        {
            o.Cookie.HttpOnly = true;
            o.Cookie.SameSite = SameSiteMode.Strict;
            o.Cookie.SecurePolicy = CookieSecurePolicy.Always;
            o.ExpireTimeSpan = TimeSpan.FromHours(8);
            // Khóa, đổi quyền hoặc đặt lại mật khẩu làm phiên cũ mất hiệu lực ngay
            o.Events.OnValidatePrincipal = async c =>
            {
                if (c.HttpContext.Request.Path.StartsWithSegments("/api/system")) return;
                var sv = c.HttpContext.RequestServices.GetRequiredService<Contract.Service.IServiceWrapper>();
                if (int.TryParse(c.Principal?.FindFirst(System.Security.Claims.ClaimTypes.NameIdentifier)?.Value, out var id)
                    && int.TryParse(c.Principal?.FindFirst("pb")?.Value, out var pb)
                    && await sv.Core.TaiKhoan.PhienHopLeAsync(id, pb)) return;
                c.RejectPrincipal();
                await Microsoft.AspNetCore.Authentication.AuthenticationHttpContextExtensions.SignOutAsync(c.HttpContext);
            };
            o.Events.OnRedirectToLogin = c => { c.Response.StatusCode = 401; return Task.CompletedTask; };
            o.Events.OnRedirectToAccessDenied = c => { c.Response.StatusCode = 403; return Task.CompletedTask; };
        });
        services.AddAuthorization();

        services.Configure<ForwardedHeadersOptions>(options =>
        {
            options.ForwardedHeaders = ForwardedHeaders.XForwardedFor | ForwardedHeaders.XForwardedProto;

            // Cho phép proxy (Nginx)
            options.KnownNetworks.Clear();
            options.KnownProxies.Clear();
        });

        services.AddSpaStaticFiles(configuration => { configuration.RootPath = SpaDistPath; });

        services.AddCors(options =>
        {
            options.AddPolicy("ClientPermission", policy =>
            {
                policy.AllowAnyHeader()
                    .AllowAnyMethod()
                    .WithOrigins(AppSettings.CorsWithOrigins)
                    .AllowCredentials();
            });
        });

        services.AddMemoryCache();
        services.AddHttpContextAccessor();
        services.AddSingleton<IDbConnectionQuery, DbConnectionQuery>();
        // Đổi sang cache phân tán sau này: chỉ cần thay implementation của ICacheService ở đây.
        services.AddSingleton<ICacheService, MemoryCacheService>();
        services.AddSingleton<ICacheKeyService, CacheKeyService>();
        services.AddTransient<IRepositoryWrapper, RepositoryWrapper>();
        services.AddTransient<IServiceWrapper, ServiceWrapper>();
        services.AddSingleton<IExceptionService, ExceptionService>();
    }

    public void Configure(IApplicationBuilder app, IWebHostEnvironment env, IExceptionService exceptionService)
    {
        app.UseForwardedHeaders();
        app.ConfigureExceptionHandler(exceptionService);

        if (!env.IsDevelopment())
        {
            app.UseHsts();
            app.Use(async (context, next) =>
            {
                context.Response.OnStarting(() =>
                {
                    var headers = context.Response.Headers;
                    headers["Content-Security-Policy"] = ContentSecurityPolicy;
                    headers["X-Content-Type-Options"] = "nosniff";
                    headers["X-Frame-Options"] = "SAMEORIGIN";
                    headers["Referrer-Policy"] = "no-referrer";
                    headers["Permissions-Policy"] = "geolocation=(), microphone=(), camera=()";
                    headers.Remove("X-Powered-By");
                    return Task.CompletedTask;
                });
                await next();
            });
        }

        app.UseHttpsRedirection();
        app.UseSpaStaticFiles();
        app.UseRouting();
        app.UseCors("ClientPermission");
        app.UseAuthentication();
        app.UseAuthorization();
        app.UseEndpoints(endpoints => { endpoints.MapControllers().RequireAuthorization(); });

        // SPA fallback (index.html) cho mọi route không phải /api. Ở Development FE chạy bằng Vite (port 5173)
        // nên chỉ bật khi đã có bản build dist.
        var hasSpaBuild = File.Exists(Path.Combine(env.ContentRootPath, SpaDistPath, "index.html"));
        if (!env.IsDevelopment() || hasSpaBuild)
            app.MapWhen(context => !context.Request.Path.StartsWithSegments("/api"),
                spaApp => spaApp.UseSpa(spa => { spa.Options.SourcePath = "ClientApp"; }));
    }
}
