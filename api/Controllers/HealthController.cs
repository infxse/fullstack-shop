namespace api.Controllers;

using Microsoft.AspNetCore.Mvc;

// [ApiController] turns on API conventions: automatic 400 responses for invalid input,
// binding the request body from JSON, and ProblemDetails for errors.
// ControllerBase (not Controller) because a JSON API needs no Razor view support.
[ApiController]
[Route("api/[controller]")] // [controller] = class name without "Controller" → "api/health"
public class HealthController : ControllerBase
{
    // GET /api/health
    [HttpGet]
    public IActionResult Get()
    {
        // Ok(...) = status 200. The object is serialized to JSON: {"status":"Healthy"}
        // This JSON is the contract: the Astro frontend reads exactly this shape.
        return Ok(new { status = "Healthy" });
    }
}
