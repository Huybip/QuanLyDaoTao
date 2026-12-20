using Common;
using Contract.Service;

namespace WebApi;

public class Program
{
    public static void Main(string[] args)
    {
        try
        {
            var host = CreateHostBuilder(args).Build();
            // Tạo tài khoản admin lần đầu; đã có thì SP bỏ qua
            var matKhau = Environment.GetEnvironmentVariable("ESSOFT_ADMIN_PASSWORD");
            if (!string.IsNullOrEmpty(matKhau))
            {
                using var scope = host.Services.CreateScope();
                scope.ServiceProvider.GetRequiredService<IServiceWrapper>().Core.TaiKhoan.TaoQuanTriAsync(matKhau)
                    .GetAwaiter().GetResult();
            }

            host.Run();
        }
        catch (Exception ex)
        {
            LogWriter.Writer(ex.Message, "Program", "");
            throw;
        }
    }

    public static IHostBuilder CreateHostBuilder(string[] args)
    {
        // CreateDefaultBuilder đã nạp appsettings.json, appsettings.{Environment}.json, biến môi trường và args.
        return Host.CreateDefaultBuilder(args)
            .ConfigureWebHostDefaults(webBuilder =>
            {
                webBuilder.ConfigureKestrel(serverOptions => { serverOptions.AddServerHeader = false; });
                webBuilder.UseStartup<Startup>();
            });
    }
}
