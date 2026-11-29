
using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using Be.DTOs.Forecasts;
using Be.Services.Interfaces;
using Be.Exceptions;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Logging;

namespace Be.Controllers
{
    [ApiController]
    [Route("api/forecasts")]
    public class ForecastsController : ControllerBase
    {
        private readonly IForecastService _forecastService;

        public ForecastsController(IForecastService forecastService)
        {
            _forecastService = forecastService;
        }

        // POST: api/forecasts
        // Tạo dự báo thời tiết mới cho một tỉnh/thành phố
        [HttpPost]
        public async Task<IActionResult> CreateForecast(
            [FromBody] CreateForecastRequest request)
        {
            var result = await _forecastService.CreateForecastAsync(request);

            return Ok(new
            {
                success = true,
                message = "Dự báo thời tiết thành công.",
                data = result
            });
        }

        // GET: api/forecasts/latest/{provinceId}
        // Lấy dự báo mới nhất của một tỉnh/thành phố
        [HttpGet("latest/{provinceId:int}")]
        public async Task<IActionResult> GetLatestForecast(int provinceId)
        {
            var result = await _forecastService.GetLatestForecastAsync(
                provinceId
            );

            if (result == null)
            {
                return NotFound(new
                {
                    success = false,
                    errorCode = "FORECAST_NOT_FOUND",
                    message = "Tỉnh/thành phố chưa có dữ liệu dự báo."
                });
            }

            return Ok(new
            {
                success = true,
                message = "Lấy dữ liệu dự báo mới nhất thành công.",
                data = result
            });
        }

        // GET: api/forecasts/latest?provinceIds=1&provinceIds=2
        // Lấy trạng thái và dự báo mới nhất của nhiều tỉnh/thành phố
        [HttpGet("latest")]
        public async Task<IActionResult> GetLatestForecasts(
            [FromQuery] List<int> provinceIds)
        {
            if (provinceIds == null || provinceIds.Count == 0)
            {
                return BadRequest(new
                {
                    success = false,
                    errorCode = "INVALID_REQUEST",
                    message = "Vui lòng cung cấp danh sách ProvinceId."
                });
            }

            var results = await _forecastService.GetLatestForecastsAsync(
                provinceIds
            );

            return Ok(new
            {
                success = true,
                message = "Lấy danh sách dự báo mới nhất thành công.",
                total = results.Count,
                data = results
            });
        }

        // GET: api/forecasts/history?provinceId=1&page=1&pageSize=10
        // Lấy lịch sử dự báo của một tỉnh/thành phố có phân trang
        [HttpGet("history")]
        public async Task<IActionResult> GetForecastHistory(
            [FromQuery] int provinceId,
            [FromQuery] int page = 1,
            [FromQuery] int pageSize = 10)
        {
            var result = await _forecastService.GetForecastHistoryAsync(
                provinceId,
                page,
                pageSize
            );

            return Ok(result);
        }

        // GET: api/forecasts/{id}
        // Lấy chi tiết một lần dự báo theo ForecastRunId
        [HttpGet("{id:int}")]
        public async Task<IActionResult> GetForecastRunDetail(int id)
        {
            var result = await _forecastService.GetForecastRunDetailAsync(id);

            if (result == null)
            {
                return NotFound(new
                {
                    success = false,
                    errorCode = "FORECAST_NOT_FOUND",
                    message = "Không tìm thấy lần dự báo."
                });
            }

            return Ok(result);
        }
    }
}
