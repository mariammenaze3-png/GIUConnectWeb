using GIUConnectWeb.Data;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;

namespace GIUConnectWeb.Pages.Account;

public class RegisterModel : PageModel
{
    private readonly Db _db;

    public RegisterModel(Db db) => _db = db;

    [BindProperty] public string FullName { get; set; } = "";
    [BindProperty] public string Email { get; set; } = "";
    [BindProperty] public string? Phone { get; set; }
    [BindProperty] public string? JobTitle { get; set; }
    [BindProperty] public string Password { get; set; } = "";
    [BindProperty] public string ConfirmPassword { get; set; } = "";

    public List<string> Errors { get; } = new();

    public void OnGet()
    {
    }

    public async Task<IActionResult> OnPostAsync()
    {
        if (string.IsNullOrWhiteSpace(FullName)) Errors.Add("Enter your full name.");
        if (string.IsNullOrWhiteSpace(Email) || !Email.Contains('@') || !Email.Contains('.')) Errors.Add("Enter a valid email address.");
        if ((Password ?? "").Length < 6) Errors.Add("The password must be at least 6 characters long.");
        if (Password != ConfirmPassword) Errors.Add("The two passwords are different. Type the same password twice.");
        if (Errors.Count > 0)
            return Page();

        var result = await _db.ProcAsync("RegisterSystemAdmin", new[]
        {
            Db.P("full_name", FullName.Trim()),
            Db.P("email", Email.Trim()),
            Db.P("phone", string.IsNullOrWhiteSpace(Phone) ? null : Phone.Trim()),
            Db.P("job_title", string.IsNullOrWhiteSpace(JobTitle) ? null : JobTitle.Trim()),
            Db.P("password_hash", PasswordHasher.Hash(Password!))
        });

        if (!result.Success)
        {
            Errors.Add(result.Error ?? "Unknown error.");
            if (!string.IsNullOrEmpty(result.Hint)) Errors.Add(result.Hint);
            return Page();
        }

        TempData["Info"] = "Your System Admin account was created. Log in with your email and password.";
        return RedirectToPage("/Account/Login");
    }
}
