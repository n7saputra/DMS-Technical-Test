using Microsoft.AspNetCore.Builder;
using Microsoft.Extensions.DependencyInjection;

// var builder = WebApplication.CreateBuilder(args);

// // Tambahkan service controller
// builder.Services.AddControllers();

// var app = builder.Build();

// // Disable HTTPS redirect supaya tidak muncul warning
// // app.UseHttpsRedirection();

// app.MapControllers();

// app.Run();

var builder = WebApplication.CreateBuilder(args);

// Tambahkan service controller
builder.Services.AddControllers();

// Tambahkan CORS policy
builder.Services.AddCors(options =>
{
    options.AddDefaultPolicy(policy =>
    {
        policy.WithOrigins("http://localhost:62371") // URL Flutter Web
              .AllowAnyHeader()
              .AllowAnyMethod();
    });
});

var app = builder.Build();

// Gunakan CORS
app.UseCors();

app.MapControllers();

app.Run();

