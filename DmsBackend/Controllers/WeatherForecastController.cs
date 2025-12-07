using Microsoft.AspNetCore.Mvc;
using System;
using System.Collections.Generic;

namespace DmsBackend.Controllers
{
    [ApiController]
    [Route("[controller]")]
    public class WeatherForecastController : ControllerBase
    {
        private static readonly WeatherForecast[] Forecasts = new WeatherForecast[]
        {
            new WeatherForecast { Date = DateTime.Today.AddDays(1), TemperatureC = 20, Summary = "Sunny" },
            new WeatherForecast { Date = DateTime.Today.AddDays(2), TemperatureC = 22, Summary = "Cloudy" },
            new WeatherForecast { Date = DateTime.Today.AddDays(3), TemperatureC = 18, Summary = "Rainy" },
            new WeatherForecast { Date = DateTime.Today.AddDays(4), TemperatureC = 25, Summary = "Warm" },
            new WeatherForecast { Date = DateTime.Today.AddDays(5), TemperatureC = 15, Summary = "Cool" }  // <-- perbaikan di sini
        };

        [HttpGet]
        public IEnumerable<WeatherForecast> Get() => Forecasts;
    }
}
