using System.Net;
using Microsoft.AspNetCore.Mvc;
using Newtonsoft.Json;

namespace Model.Response;

/// <summary>
///     Response chuẩn của mọi API: { status_code, is_success, message, data }. Serialize bằng Newtonsoft.
///     Phía FE khớp với interface IBaseResponse.
/// </summary>
public class ResponseBase<T>
{
    public const string JsonContentType = "application/json; charset=utf-8";

    public ResponseBase()
    {
    }

    public ResponseBase(HttpStatusCode status_code, T data, string message = "")
    {
        this.status_code = status_code;
        is_success = status_code == HttpStatusCode.OK;
        this.message = message;
        this.data = data;
    }

    public ResponseBase(HttpStatusCode status_code, string message = "")
    {
        this.status_code = status_code;
        is_success = status_code == HttpStatusCode.OK;
        this.message = message;
    }

    public ResponseBase(bool is_success, T data, string message = "")
    {
        status_code = is_success ? HttpStatusCode.OK : HttpStatusCode.BadRequest;
        this.is_success = is_success;
        this.message = message;
        this.data = data;
    }

    public ResponseBase(bool is_success, string message = "")
    {
        status_code = is_success ? HttpStatusCode.OK : HttpStatusCode.BadRequest;
        this.is_success = is_success;
        this.message = message;
    }

    public HttpStatusCode status_code { get; set; }
    public bool is_success { get; set; }
    public string message { get; set; } = string.Empty;
    public T? data { get; set; }

    public ContentResult ToContentResult()
    {
        return new ContentResult
        {
            StatusCode = (int)status_code,
            Content = JsonConvert.SerializeObject(this),
            ContentType = JsonContentType
        };
    }

    public Task<ContentResult> ToContentResultAsync()
    {
        return Task.FromResult(ToContentResult());
    }
}

public class ResponseBaseSuccess : ResponseBase<object>
{
    public ResponseBaseSuccess(object? data, string message = "")
    {
        status_code = HttpStatusCode.OK;
        is_success = true;
        this.message = message;
        this.data = data;
    }

    public ResponseBaseSuccess(string message = "")
    {
        status_code = HttpStatusCode.OK;
        is_success = true;
        this.message = message;
    }
}

public class ResponseBaseErr : ResponseBase<object>
{
    public ResponseBaseErr(string message = "", HttpStatusCode status_code = HttpStatusCode.BadRequest)
    {
        this.status_code = status_code;
        is_success = false;
        this.message = message;
    }
}
