# syntax=docker/dockerfile:1
# ============================================================
# Auto-Approver Worker – Multi-Stage Dockerfile mit Hash-Pinning
# ============================================================

# --- Build Stage ------------------------------------------------
FROM mcr.microsoft.com/dotnet/sdk:11.0-azurelinux4.0-aot@sha256:836cc3d31b5fa2f3b5f76db5b3d80935f5c902107b2405b9bd5e4a2d96084b47 AS build
WORKDIR /src

# Projektdateien kopieren und restore (Layer-Caching für schnellere Builds)
COPY ["Directory.Build.props", "./"]
COPY ["Directory.Packages.props", "./"]
COPY ["src/AutoApprover.Worker/AutoApprover.Worker.csproj", "src/AutoApprover.Worker/"]
COPY ["src/AutoApprover.Worker/packages.lock.json", "src/AutoApprover.Worker/"]
RUN dotnet restore "src/AutoApprover.Worker/AutoApprover.Worker.csproj"

# Quellcode kopieren und veröffentlichen
COPY . .
WORKDIR "/src/src/AutoApprover.Worker"
RUN dotnet publish "AutoApprover.Worker.csproj" -c Release -o /app/publish /p:UseAppHost=false

# --- Runtime Stage ----------------------------------------------
FROM mcr.microsoft.com/dotnet/aspnet:11.0-azurelinux3.0-distroless@sha256:b6dbf7ea30a494c53fdfc000e0435db1cf1d6f74245e67b9e28ae097f9ab99d9 AS runtime
WORKDIR /app

# Nicht-root User für Container-Sicherheit (BSI IT-Grundschutz / DORA)
USER nonroot

COPY --from=build /app/publish .
ENTRYPOINT ["dotnet", "AutoApprover.Worker.dll"]
