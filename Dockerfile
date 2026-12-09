# ---------- Etapa base: restaurar dependencias ----------
FROM mcr.microsoft.com/dotnet/sdk:6.0 AS build
WORKDIR /src
COPY . .
RUN dotnet restore StudentWebApi.sln

# ---------- Etapa TEST: compilar y ejecutar pruebas ----------
FROM build AS test
RUN dotnet build StudentWebApi.sln -c Release --no-restore \
 && dotnet test StudentWebApi.sln -c Release --no-build

# ---------- Etapa BUILD: publicar la API ----------
FROM build AS publish
RUN dotnet publish StudentWebApi/StudentWebApi.csproj -c Release -o /app/publish --no-restore

# ---------- Imagen final (runtime) ----------
FROM mcr.microsoft.com/dotnet/aspnet:6.0 AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENV ASPNETCORE_URLS=http://+:80
EXPOSE 80
ENTRYPOINT ["dotnet", "StudentWebApi.dll"]
