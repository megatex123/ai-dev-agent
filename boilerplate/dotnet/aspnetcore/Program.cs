var builder = WebApplication.CreateBuilder(args);

var app = builder.Build();

var port = Environment.GetEnvironmentVariable("PORT") ?? "5050";
app.Urls.Add($"http://0.0.0.0:{port}");

app.MapGet("/", () => Results.Json(new { message = "OK" }));
app.MapGet("/health", () => Results.Json(new { status = "healthy" }));

app.Run();

public partial class Program { }
