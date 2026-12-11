using System.Data;
using System.Security.Claims;
using GIUConnectWeb.Data;
using GIUConnectWeb.Features;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;

namespace GIUConnectWeb.Pages.Account;

public class LoginModel : PageModel
{
    private readonly Db _db;

    public LoginModel(Db db) => _db = db;

    [BindProperty] public string Email { get; set; } = "";
    [BindProperty] public string Password { get; set; } = "";
    [BindProperty(SupportsGet = true)] public string? ReturnUrl { get; set; }

    public string? Error { get; private set; }
    public string? Info { get; private set; }

    public IActionResult OnGet()
    {
        if (User.Identity?.IsAuthenticated == true)
            return RedirectToPage("/Index");
        Info = TempData["Info"] as string;
        return Page();
    }

    public async Task<IActionResult> OnPostAsync()
    {
        if (string.IsNullOrWhiteSpace(Email) || string.IsNullOrEmpty(Password))
        {
            Error = "Enter both your email and your password.";
            return Page();
        }

        var result = await _db.ProcAsync("GetLoginInfo", new[] { Db.P("email", Email.Trim()) });
        if (!result.Success)
        {
            Error = result.Error + " " + result.Hint;
            return Page();
        }

        var table = result.Tables.FirstOrDefault();
        if (table == null || table.Rows.Count == 0)
        {
            Error = "No account uses this email. Check the spelling. System Admins can register; everyone else gets an account from a System Admin.";
            return Page();
        }

        DataRow row = table.Rows[0];
        if (row["password_hash"] == DBNull.Value)
        {
            Error = "This account has no password yet. Ask a System Admin to set one (Accounts → Set a user's password).";
            return Page();
        }
        if (!PasswordHasher.Verify(Password, (string)row["password_hash"]))
        {
            Error = "The password is wrong. Check Caps Lock and try again.";
            return Page();
        }

        string status = (string)row["account_status"];
        if (status != "Active")
        {
            Error = $"Your account is {status}, so you cannot log in. Ask a System Admin to activate it.";
            return Page();
        }

        await SignInAsync(HttpContext,
            kind: (string)row["account_kind"],
            id: Convert.ToInt32(row["account_id"]),
            name: (string)row["full_name"],
            personType: (string)row["person_type"],
            isTopicProvider: row["is_topic_provider"] != DBNull.Value && (bool)row["is_topic_provider"],
            picture: row["profile_picture"] == DBNull.Value ? null : (string)row["profile_picture"]);

        if (!string.IsNullOrEmpty(ReturnUrl) && Url.IsLocalUrl(ReturnUrl))
            return LocalRedirect(ReturnUrl);
        return RedirectToPage("/Index");
    }

    public static async Task SignInAsync(HttpContext http, string kind, int id, string name, string personType,
                                         bool isTopicProvider, string? picture)
    {
        var claims = new List<Claim>
        {
            new(ClaimTypes.NameIdentifier, id.ToString()),
            new(ClaimTypes.Name, name),
            new("kind", kind),
            new("person_type", personType)
        };
        if (!string.IsNullOrEmpty(picture))
            claims.Add(new Claim("picture", picture));

        if (kind == "ADMIN")
        {
            claims.Add(new Claim(ClaimTypes.Role, Roles.Admin));
        }
        else
        {
            claims.Add(new Claim(ClaimTypes.Role, Roles.Person));
            string? role = personType switch
            {
                "STUDENT" => Roles.Student,
                "GIU_ACADEMIC" => Roles.Academic,
                "PARTNER_PROFESSOR" => Roles.Professor,
                "COMPANY_REP" => Roles.CompanyRep,
                _ => null
            };
            if (role != null)
                claims.Add(new Claim(ClaimTypes.Role, role));
            if (isTopicProvider)
                claims.Add(new Claim(ClaimTypes.Role, Roles.TopicProvider));
        }

        var identity = new ClaimsIdentity(claims, CookieAuthenticationDefaults.AuthenticationScheme);
        await http.SignInAsync(CookieAuthenticationDefaults.AuthenticationScheme, new ClaimsPrincipal(identity));
    }
}
