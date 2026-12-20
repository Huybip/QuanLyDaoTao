using Microsoft.AspNetCore.Mvc.Filters;

namespace WebApi.Filters;

/// <summary>
///     Gắn security headers cho response của API (áp dụng qua BaseController).
/// </summary>
public class SecurityHeadersAttribute : ActionFilterAttribute
{
    private const string ApiCsp = "default-src 'self'; object-src 'none'; frame-ancestors 'self'; base-uri 'self';";

    public override void OnResultExecuting(ResultExecutingContext context)
    {
        var headers = context.HttpContext.Response.Headers;

        // https://developer.mozilla.org/en-US/docs/Web/HTTP/Headers/X-Content-Type-Options
        headers.TryAdd("X-Content-Type-Options", "nosniff");

        // https://developer.mozilla.org/en-US/docs/Web/HTTP/Headers/X-Frame-Options
        headers.TryAdd("X-Frame-Options", "SAMEORIGIN");

        // https://developer.mozilla.org/en-US/docs/Web/HTTP/Headers/Content-Security-Policy
        headers.TryAdd("Content-Security-Policy", ApiCsp);

        // https://developer.mozilla.org/en-US/docs/Web/HTTP/Headers/Referrer-Policy
        headers.TryAdd("Referrer-Policy", "no-referrer");
    }
}
