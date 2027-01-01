using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using Be.Exceptions;

namespace Be.Middlewares
{
    public class GlobalExceptionMiddleware
    {
        private readonly RequestDelegate _next;
        private readonly ILogger<GlobalExceptionMiddleware> _logger;

        public GlobalExceptionMiddleware(
            RequestDelegate next,
            ILogger<GlobalExceptionMiddleware> logger)
        {
            _next = next;
            _logger = logger;
        }

        public async Task InvokeAsync(HttpContext context)
        {
            try
            {
                await _next(context);
            }
            catch (Exception ex)
            {
                _logger.LogError(
                    ex,
                    "Lỗi API tại {Path}",
                    context.Request.Path
                );

                if (context.Response.HasStarted)
                    throw;

                context.Response.Clear();

                var (statusCode, errorCode, message) = ex switch
                {
                    ForecastInProgressException =>
                        (409, "FORECAST_IN_PROGRESS", ex.Message),

                    ArgumentException =>
                        (400, "INVALID_REQUEST", ex.Message),

                    KeyNotFoundException =>
                        (404, "PROVINCE_NOT_FOUND", ex.Message),

                    HttpRequestException =>
                        (503, "DEPENDENCY_UNAVAILABLE",
                         "Dịch vụ phụ thuộc hiện không khả dụng."),

                    _ =>
                        (500, "INTERNAL_SERVER_ERROR",
                         "Đã xảy ra lỗi hệ thống. Vui lòng thử lại sau.")
                };

                context.Response.StatusCode = statusCode;
                context.Response.ContentType = "application/json";

                await context.Response.WriteAsJsonAsync(new
                {
                    success = false,
                    errorCode,
                    message
                });
            }
        }
    }
}