using Domain.Exceptions;
using System.Net;
using System.Text.Json;

namespace Api.Middleware;

public class ExceptionMiddleware(RequestDelegate next, ILogger<ExceptionMiddleware> logger)
{
    private readonly RequestDelegate _next = next;

	public async Task InvokeAsync(HttpContext context)
    {
        try
        {
            await _next(context);
        }
        catch (Exception ex)
        {
            await HandleExceptionAsync(context, ex);
        }
    }

    private async Task HandleExceptionAsync(HttpContext context, Exception exception)
    {
        var code = HttpStatusCode.InternalServerError;
        var message = "An unexpected error occurred.";

        switch (exception)
        {
            case InvalidTenantException:
				code = HttpStatusCode.Forbidden;
				message = exception.Message;
				break;
			case PlanLimitReachedException:
				code = HttpStatusCode.Forbidden;
				message = exception.Message;
				break;
			case InvalidClassException:
                code = HttpStatusCode.NotFound;
				message = exception.Message;
                break;
            case QuizNotActiveException:
                code = HttpStatusCode.BadRequest;
                message = exception.Message;
                break;
            case QuizAlreadySubmittedException:
                code = HttpStatusCode.Conflict;
                message = exception.Message;
                break;
            case AIServiceUnavailableException:
                code = HttpStatusCode.ServiceUnavailable;
                message = exception.Message;
                break;
        }

        logger.LogError(exception, "An exception occurred: {Message}", exception.Message);

        context.Response.ContentType = "application/json";
        context.Response.StatusCode = (int)code;

        var result = JsonSerializer.Serialize(new { error = message });
        await context.Response.WriteAsync(result);
    }
}
