var builder = WebApplication.CreateBuilder(args);

// Add services to the container.
// Learn more about configuring OpenAPI at https://aka.ms/aspnet/openapi
builder.Services.AddOpenApi();
// Registers MVC controller support in the DI container (services phase, before Build()).
builder.Services.AddControllers();

var app = builder.Build();

// Configure the HTTP request pipeline.
if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
}

// Scans for classes with [ApiController]/[Route] and adds their routes to the pipeline
// (pipeline phase, after Build()). Without this, requests to /api/health return 404.
app.MapControllers();

app.Run();
