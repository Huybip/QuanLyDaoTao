using Contract.Service;
using Microsoft.AspNetCore.Mvc;
using Model.Response;
using WebApi.Filters;

namespace WebApi.Controllers;

[ApiController]
[SecurityHeaders]
public class BaseController : ControllerBase
{
    protected readonly IServiceWrapper _serviceWrapper;

    public BaseController(IServiceWrapper serviceWrapper)
    {
        _serviceWrapper = serviceWrapper;
    }

    protected ContentResult OK()
    {
        return new ResponseBaseSuccess().ToContentResult();
    }

    protected ContentResult OK(object? data)
    {
        return new ResponseBaseSuccess(data).ToContentResult();
    }

    protected Task<ContentResult> OKAsync(object? data)
    {
        return new ResponseBaseSuccess(data).ToContentResultAsync();
    }

    protected ContentResult BadRequest(string message = "")
    {
        return new ResponseBaseErr(message).ToContentResult();
    }

    protected Task<ContentResult> BadRequestAsync(string message = "")
    {
        return new ResponseBaseErr(message).ToContentResultAsync();
    }
}
