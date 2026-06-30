# 1. Update the runtime base image
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS base
WORKDIR /app
EXPOSE 8080
ENV ASPNETCORE_URLS=http://+:8080

# 2. Update the SDK build image
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY ["DotNetWebApp.csproj", "."]
RUN dotnet restore "DotNetWebApp.csproj"
COPY . .
RUN dotnet build "DotNetWebApp.csproj" -c Release -o /app/build

FROM build AS publish
RUN dotnet publish "DotNetWebApp.csproj" -c Release -o /app/publish /p:UseAppHost=false

# Final lean runtime image stays targeting base (10.0)
FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "DotNetWebApp.dll"]
