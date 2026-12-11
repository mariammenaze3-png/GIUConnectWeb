# GIU Germany Connect

Academic Opportunities and Cooperation Portal — Databases course project (Milestone 3), Team 40,
German International University.

An ASP.NET Core (Razor Pages) web application on Microsoft SQL Server that connects GIU students,
academics, partner-university professors and company representatives: cooperation agreements,
professor visits, thesis topics, short programs, mobility programs, applications, interviews,
participations, joint research, notifications and dashboards.

## Run it

1. Open `GIUConnect_Database_Milestone3.sql` in Visual Studio (or SSMS), connect to
   `(localdb)\MSSQLLocalDB` and execute it. It creates the `GIUConnect` database with all tables,
   stored procedures, functions and sample data.
2. Open `GIUConnectWeb.sln` and press **F5**. The site starts at http://localhost:5080.

Requires the .NET 8 SDK (or newer) and SQL Server LocalDB.

## Demo accounts

| Role | Email | Password |
|---|---|---|
| System Admin | admin@giu-uni.de | Admin@123 |
| Student | omar.ali@student.giu-uni.de | Pass@123 |
| Student | nour.samir@student.giu-uni.de | Pass@123 |
| GIU Academic / Coordinator | mona.hassan@giu-uni.de | Pass@123 |
| Partner Professor | k.weber@uni-ulm.de | Pass@123 |
| Company Representative | sara.adel@acme.com | Pass@123 |

## Structure

| Path | Contents |
|---|---|
| `GIUConnect_Database_Milestone3.sql` | Full database: schema, Milestone 2 procedures/functions, Milestone 3 login procedures, sample data |
| `giu_connect_milestone3_sqlserver.sql` | Milestone 3 additions only (accounts, registration, login) |
| `giu_connect_milestone3_sample_data.sql` | Sample data only |
| `GIUConnectWeb/Features/` | One file per component (General, Components 1–5) |
| `GIUConnectWeb/Pages/` | Razor pages: login, register, profile, and the shared feature page |
| `GIUConnectWeb/Data/` | Database access and password hashing |

## Team 40

Gaser Waleed · Farida Mohamed · Abdallah Elhadidy · Sama Mohamed Ibrahim · Mariam Yasser

Built with help from Claude (Anthropic) for coding, debugging and testing.
