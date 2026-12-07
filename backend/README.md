# Việt Du Ký API

The ASP.NET Core API stores landmarks in a SQLite database. The database is
created at `backend/VietDuKy.Api/viet_du_ky.db` when the service first starts;
create, update, and delete requests are committed to that database.
If the landmarks table is empty, the API inserts 12 Vietnamese destination
examples on startup. Seeding runs only for an empty table and leaves existing
records unchanged. Tour prices and operating details in this demo data should
be verified before real use.

Run the API from the repository root:

```powershell
dotnet run --project backend/VietDuKy.Api --urls http://0.0.0.0:5000
```

Endpoints:

- `GET /health`
- `GET /api/landmarks`
- `GET /api/landmarks/{id}`
- `POST /api/landmarks`
- `PUT /api/landmarks/{id}`
- `DELETE /api/landmarks/{id}`

Configure the Flutter API base URL at build/run time with
`--dart-define=API_BASE_URL=http://localhost:5000`. For an Android emulator,
use `http://10.0.2.2:5000`. For a physical device, use the development
computer's LAN address and keep the API bound to `0.0.0.0`.

The built-in in-memory demo data is opt-in only:
`--dart-define=USE_LOCAL_DEMO_DATA=true`. With the default settings, an unset
API URL produces a visible configuration error instead of pretending writes
were saved.

Development CORS allows local origins. In production, set
`Cors:AllowedOrigins` in configuration and run outside Development.
