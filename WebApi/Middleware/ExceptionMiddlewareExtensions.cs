using System.Net;
using System.Text;
using Contract.Service.Core;
using Microsoft.AspNetCore.Diagnostics;
using Model.Response;
using Model.Table;
using Newtonsoft.Json;

namespace WebApi.Middleware;

public static class ExceptionMiddlewareExtensions
{
    public static void ConfigureExceptionHandler(this IApplicationBuilder app, IExceptionService exceptionService)
    {
        app.UseExceptionHandler(appError =>
        {
            appError.Run(async context =>
            {
                context.Response.StatusCode = (int)HttpStatusCode.InternalServerError;
                context.Response.ContentType = ResponseBase<object>.JsonContentType;
                var contextFeature = context.Features.Get<IExceptionHandlerPathFeature>();
                if (contextFeature != null)
                {
                    try
                    {
                        await exceptionService.InsertAsync(new sys_exception
                        {
                            created_time = DateTime.Now,
                            exception_message = BuildFullExceptionMessage(contextFeature.Error),
                            url = contextFeature.Path,
                            user_name = context.User.Identity?.Name ?? ""
                        });
                    }
                    catch
                    {
                    }

                    await context.Response.WriteAsync(JsonConvert.SerializeObject(new
                    {
                        is_success = false,
                        status_code = context.Response.StatusCode,
                        message = "Có lỗi."
                    }));
                }
            });
        });
    }

    private static string BuildFullExceptionMessage(Exception? ex)
    {
        if (ex == null) return "";

        var sb = new StringBuilder();
        sb.AppendLine($"ExceptionType: {ex.GetType().FullName}");
        sb.AppendLine($"Message: {ex.Message}");
        if (ex.InnerException != null)
        {
            sb.AppendLine("InnerException:");
            sb.AppendLine(ex.InnerException.Message);
        }

        sb.AppendLine("StackTrace:");
        sb.AppendLine(ex.StackTrace);
        return sb.ToString();
    }
}
