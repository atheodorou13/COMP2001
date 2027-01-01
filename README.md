# COMP2001 ASSESSMENT 2: ProfileService

ProfileService is a Python REST API for the Country Trust Trail App
It supports creating, reading, updating and deleting user profiles
Profile responses include personal details, location, activity preferences and saved trails.

The service uses Flask, Connexion and Microsoft SQL Server
Database objects are implemented under the CW2 Schema
Authentication uses the university's existing Authentication API

## Docker image
aspaki13/profileservice:latest

## Requirements
* Docker installed and running
* Access to the university network or university VPN
* SQL server login authorised to access COMP2001_ATheodorou
* Internet access to contact the university Authenticator API

The database is hosted at dist-6-505.uopnet.plymouth.ac.uk
All database objects for this assessment use the CW2 schema.

## Database configuration
Create a file named `.env` inside the `Assessment2` folder:

```dotenv
DB_SERVER=dist-6-505.uopnet.plymouth.ac.uk
DB_NAME=COMP2001_ATheodorou
DB_DRIVER=ODBC Driver 17 for SQL Server
DB_USER=your_sql_username
DB_PASSWORD='your_sql_password'
```

Replace the username and password placeholders with SQL Server
credentials authorised to access this database.

The `.env` file is excluded from Git and the Docker image.
It is supplied separately when starting the container.

## Run the Docker image

Start Docker and connect to the university network or VPN.

Open PowerShell in the repository's root folder (`COMP2001`), then run:

```powershell
Set-Location .\Assessment2

docker pull aspaki13/profileservice:latest

$envFile = (Resolve-Path .\.env).Path

docker run --rm --name profileservice `
  -p 127.0.0.1:8000:8000 `
  --mount "type=bind,source=$envFile,target=/app/.env,readonly" `
  aspaki13/profileservice:latest
```

Wait until the terminal displays `Application startup complete`.

Open [Swagger UI](http://localhost:8000/api/ui/) to use the API.

Keep the terminal running while using the service.
Press Ctrl+C in that terminal to stop the container.

## Signing in through Swagger

1. Open [Swagger UI](http://localhost:8000/api/ui/).
2. Click **Authorize**.
3. In **Username**, enter the account's email address.
4. In **Password**, enter its password from the assessment brief.
5. Click **Authorize**, then **Close**.

Credentials are checked using the university Authenticator API.

### Coursework accounts

| Account | Email | Role in this implementation |
| --- | --- | --- |
| Grace Hopper | grace@plymouth.ac.uk | General User |
| Tim Berners-Lee | tim@plymouth.ac.uk | Administrator |
| Ada Lovelace | ada@plymouth.ac.uk | General User |

General users can access, update and delete their own profiles.
Administrators can also access, update and delete other users' profiles.

To test your login, expand **GET /profiles/me**, click
**Try it out**, then **Execute**.

A successful request returns **200** and your profile in JSON format.
