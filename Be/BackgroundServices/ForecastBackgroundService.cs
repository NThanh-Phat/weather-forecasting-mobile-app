using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using Be.Data;
using Be.DTOs.Forecasts;
using Be.Services.Interfaces;
using Microsoft.EntityFrameworkCore;

namespace Be.BackgroundServices
{
    public class ForecastBackgroundService : BackgroundService
    {
        private readonly IServiceScopeFactory _scopeFactory;
        private readonly ILogger<ForecastBackgroundService> _logger;
        private static readonly TimeSpan UpdateInterval =
            TimeSpan.FromMinutes(60);

        public ForecastBackgroundService(
            IServiceScopeFactory scopeFactory,
            ILogger<ForecastBackgroundService> logger)
        {
            _scopeFactory = scopeFactory;
            _logger = logger;
        }

        protected override async Task ExecuteAsync(
            CancellationToken stoppingToken)
        {
            _logger.LogInformation(
                "ForecastBackgroundService đã khởi động.");

            while (!stoppingToken.IsCancellationRequested)
            {
                try
                {
                    // Chạy cập nhật ngay khi Backend khởi động
                    await RunForecastCycleAsync(stoppingToken);
                }
                catch (OperationCanceledException)
                    when (stoppingToken.IsCancellationRequested)
                {
                    break;
                }
                catch (Exception ex)
                {
                    _logger.LogError(
                        ex,
                        "Lỗi trong chu kỳ cập nhật dự báo.");
                }

                if (stoppingToken.IsCancellationRequested)
                    break;

                _logger.LogInformation(
                    "Chu kỳ cập nhật kết thúc. Tiếp tục sau 60 phút.");

                try
                {
                    await Task.Delay(
                        UpdateInterval,
                        stoppingToken);
                }
                catch (OperationCanceledException)
                    when (stoppingToken.IsCancellationRequested)
                {
                    break;
                }
            }

            _logger.LogInformation(
                "ForecastBackgroundService đã dừng.");
        }

        private async Task RunForecastCycleAsync(
            CancellationToken stoppingToken)
        {
            // 1. Lấy danh sách ProvinceId từ SQL Server
            List<int> provinceIds;

            await using (var scope = _scopeFactory.CreateAsyncScope())
            {
                var context = scope.ServiceProvider
                    .GetRequiredService<ApplicationDbContext>();

                provinceIds = await context.Provinces
                    .AsNoTracking()
                    .OrderBy(p => p.ProvinceId)
                    .Select(p => p.ProvinceId)
                    .ToListAsync(stoppingToken);
            }
            _logger.LogInformation(
                "Danh sách ProvinceId: {ProvinceIds}",
                string.Join(", ", provinceIds));
                
            _logger.LogInformation(
                "Bắt đầu cập nhật dự báo cho {Count} tỉnh/thành phố.",
                provinceIds.Count);

            // 2. Xử lý tuần tự từng tỉnh
            foreach (var provinceId in provinceIds)
            {
                stoppingToken.ThrowIfCancellationRequested();

                try
                {
                    // Tạo scope riêng cho từng tỉnh
                    await using var scope =
                        _scopeFactory.CreateAsyncScope();

                    var forecastService = scope.ServiceProvider
                        .GetRequiredService<IForecastService>();

                    await forecastService.CreateForecastAsync(
                        new CreateForecastRequest
                        {
                            ProvinceId = provinceId
                        });

                    _logger.LogInformation(
                        "Cập nhật dự báo thành công cho ProvinceId {ProvinceId}.",
                        provinceId);
                }
                catch (OperationCanceledException)
                    when (stoppingToken.IsCancellationRequested)
                {
                    throw;
                }
                catch (Exception ex)
                {
                    // Một tỉnh lỗi không làm dừng các tỉnh còn lại
                    _logger.LogError(
                        ex,
                        "Không thể cập nhật dự báo cho ProvinceId {ProvinceId}. Tiếp tục tỉnh tiếp theo.",
                        provinceId);
                }
            }

            _logger.LogInformation(
                "Hoàn tất chu kỳ cập nhật dự báo.");
        }
    }
}