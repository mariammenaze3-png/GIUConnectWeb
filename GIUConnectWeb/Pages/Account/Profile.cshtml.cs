using System.Data;
using System.Security.Claims;
using GIUConnectWeb.Data;
using GIUConnectWeb.Features;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;

namespace GIUConnectWeb.Pages.Account;

public class ProfileModel : PageModel
{
    private static readonly string[] AllowedExtensions = { ".jpg", ".jpeg", ".png", ".gif", ".webp" };
    private const long MaxBytes = 2 * 1024 * 1024;

    private readonly Db _db;
    private readonly IWebHostEnvironment _env;

    public ProfileModel(Db db, IWebHostEnvironment env)
    {
        _db = db;
        _env = env;
    }

    public DataTable? Details { get; private set; }
    public string? Error { get; private set; }
    public string? Success { get; private set; }

    private string Kind => User.FindFirstValue("kind") ?? "PERSON";
    private int Id => FeatureCatalog.CurrentUserId(User);

    public async Task OnGetAsync() => await LoadDetailsAsync();

    public async Task<IActionResult> OnPostAsync(IFormFile? photo)
    {
        if (photo == null || photo.Length == 0)
            Error = "Choose an image file first.";
        else if (photo.Length > MaxBytes)
            Error = "The file is larger than 2 MB. Choose a smaller image.";
        else if (!AllowedExtensions.Contains(Path.GetExtension(photo.FileName).ToLowerInvariant()))
            Error = "Only JPG, PNG, GIF or WEBP images are allowed.";

        if (Error == null)
        {
            string folder = Path.Combine(_env.WebRootPath, "uploads");
            Directory.CreateDirectory(folder);
            string fileName = $"{Kind.ToLowerInvariant()}_{Id}_{DateTime.UtcNow:yyyyMMddHHmmss}{Path.GetExtension(photo!.FileName).ToLowerInvariant()}";
            using (var stream = System.IO.File.Create(Path.Combine(folder, fileName)))
                await photo.CopyToAsync(stream);

            string url = "/uploads/" + fileName;
            var result = await _db.ProcAsync("SetProfilePicture", new[]
            {
                Db.P("account_kind", Kind), Db.P("account_id", Id), Db.P("picture_path", url)
            });

            if (!result.Success)
            {
                Error = result.Error + " " + result.Hint;
            }
            else
            {

                var claims = User.Claims.Where(c => c.Type != "picture").ToList();
                claims.Add(new Claim("picture", url));
                var identity = new ClaimsIdentity(claims, CookieAuthenticationDefaults.AuthenticationScheme);
                await HttpContext.SignInAsync(CookieAuthenticationDefaults.AuthenticationScheme, new ClaimsPrincipal(identity));
                TempData["ProfileSuccess"] = "Your profile picture was updated.";
                return RedirectToPage();
            }
        }

        await LoadDetailsAsync();
        return Page();
    }

    private async Task LoadDetailsAsync()
    {
        Success ??= TempData["ProfileSuccess"] as string;
        if (Kind == "ADMIN")
        {
            Details = await _db.TableAsync(
                "SELECT full_name, email, phone, job_title, 'System Admin' AS role, created_at AS registered_on " +
                "FROM dbo.system_admin WHERE admin_id = @id", Db.P("id", Id));
        }
        else
        {
            Details = await _db.TableAsync("SELECT * FROM dbo.ViewPersonInfo(@id)", Db.P("id", Id));
        }
    }
}
